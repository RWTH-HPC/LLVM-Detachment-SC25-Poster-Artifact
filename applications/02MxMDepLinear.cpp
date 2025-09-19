#include <cstdlib>
#include <functional>
#include <iostream>
#include <string>
#include <omp.h>
#include <vector>
#include <cuda_runtime_api.h>

int main(int argc, char **argv) {
  if (argc < 5) {
    std::cerr << "Error parsing config" << std::endl
      << "Syntax: " << argv[0] << " dimension_1 dimension_2 dimension_3 num_chains len_chains" << std::endl;
    return EXIT_FAILURE;
  }

  int dimension_1 = std::stoi(argv[1]);
  int dimension_2 = std::stoi(argv[2]);
  int dimension_3 = std::stoi(argv[3]);
  int num_chains  = std::stoi(argv[4]);
  int len_chains  = std::stoi(argv[5]);

  bool pinned = false;

  if (char *pinned_var = std::getenv("PINNED")) {
    std::string pinned_str = pinned_var;
    std::vector<std::string> falsifications{{"n", "no", "false", "0", "", "N", "NO", "No", "False", "FALSE"}};

    pinned = true;
    for (std::string const &falsification : falsifications) {
      // pinned only stays true if pinned_str != falsification for all falsifications
      pinned = pinned && (pinned_str != falsification);
    }
  }

  std::function<void *(size_t)> allocator;
  std::function<void(void *)> deallocator;
  if (!pinned) {
    allocator = malloc;
    deallocator = free;
  } else {
    allocator = [](size_t size) {
      //return omp_alloc(size, llvm_omp_target_host_mem_alloc);
      void *address;
      cudaHostAlloc(&address, size, cudaHostAllocDefault);
      return address;
    };
    deallocator = [](void *address) {
      //omp_free(address, llvm_omp_target_host_mem_alloc);
      cudaFreeHost(address);
    };
  }

  int device = 0;
  double *A = (double *)allocator(sizeof(double) * dimension_1 * dimension_2);
  double *B = (double *)allocator(sizeof(double) * dimension_2 * dimension_3);
  double *C_total = (double *)allocator(sizeof(double) * dimension_1 * dimension_3 * num_chains);

  for (int i = 0; i < dimension_1 * dimension_2; i++) {
    A[i] = 1;
  }
  for (int i = 0; i < dimension_2 * dimension_3; i++) {
    B[i] = 1;
  }

  int num_devices = omp_get_num_devices();
  if (num_devices == 0){
    std::cerr << "No devices found" << std::endl;
    return EXIT_FAILURE;
  }

  double start = omp_get_wtime();

  for (int iter = 0; iter < len_chains; iter++) {
    for (int chain = 0; chain < num_chains; chain++) {
      double *C = C_total + dimension_1 * dimension_3 * chain;
      #pragma omp target teams distribute parallel for map(from:C[0:dimension_1*dimension_3]) map(to:A[0:dimension_1*dimension_2]) map(to:B[0:dimension_2*dimension_3]) device(device) collapse(2) depend(inout:C) nowait
      for (int i = 0; i < dimension_1; i++) {
        for (int j = 0; j < dimension_3; j++) {
          C[i * dimension_3 + j] = 0;
          for (int k = 0; k < dimension_2; k++) {
            C[i * dimension_3 + j] += A[i * dimension_2 + k] * B[k * dimension_3 + j];
          }
        }
      }
    }
  }

  #pragma omp taskwait

  double duration = omp_get_wtime() - start;

  double sum = dimension_2;
  for (int chain = 0; chain < num_chains; chain++) {
    double *C = C_total + dimension_1 * dimension_3 * chain;
    for (int i = 0; i < dimension_1; i++) {
      for (int j = 0; j < dimension_3; j++) {
        if (C[i*dimension_3+j] != sum) {
          std::cerr << "Chain " << chain << ": C[" << i << "," << j << "] != " << sum << std::endl;
          return EXIT_FAILURE;
        }
      }
    }
  }

  std::cout << duration << std::endl;

  deallocator(A);
  deallocator(B);
  deallocator(C_total);

  return EXIT_SUCCESS;
}
