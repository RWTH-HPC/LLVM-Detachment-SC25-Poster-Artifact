#!/usr/local_rwth/bin/zsh

#SBATCH -p devel
#SBATCH -C Rocky9
#SBATCH -t 01:00:00
#SBATCH -c 96
#SBATCH -N 1
#SBATCH -n 1

ml purge

if [[ $R_OSDISTMAJVERS == "9" ]]
then
    ml GCC/13
    ml CUDA/12.6.3 binutils hwloc libxml2 ncurses GMP Z3 libffi elfutils Ninja Python
else
    ml GCC/11
    ml CUDA/12.6.3 binutils hwloc Z3 elfutils Ninja Python
fi

module use ~pj416018/.modules
module load clang/17-release

pip install pexpect

which clang++

export WORK=$HOME/software/
export LLVM_SOURCE_BASE=$WORK/llvm-project
export SOURCES=$LLVM_SOURCE_BASE/llvm

#rm -rf /dev/shm/$USER/build-llvm
mkdir -p /dev/shm/$USER/build-llvm
cd /dev/shm/$USER/build-llvm

if [[ ! -f "CMakeCache.txt" ]]; then
        cmake -G Ninja $SOURCES \
            -DCMAKE_BUILD_TYPE=Release \
            -DLLVM_ENABLE_PROJECTS='clang;clang-tools-extra;lldb;lld' \
            -DLLVM_ENABLE_RUNTIMES='compiler-rt;libcxx;libcxxabi;libunwind;openmp;offload' \
            -DCMAKE_INSTALL_PREFIX=$WORK/software/llvm \
            -DLLVM_INSTALL_UTILS=ON \
            -DCMAKE_CXX_COMPILER=$CXX \
            -DCMAKE_C_COMPILER=$CC \
            -DCLANG_DEFAULT_CXX_STDLIB='libc++' \
            -DLLVM_ENABLE_LIBCXX=on\
            -DCMAKE_CXX_FLAGS='-std=c++20' \
	    -DCMAKE_EXPORT_COMPILE_COMMANDS=1 \
	    -DLIBOMPTARGET_ENABLE_DEBUG=1 \
	    -DLIBOMPTARGET_ENABLE_UBSAN=OFF \
	    -DLIBOMPTARGET_CMAKE_BUILD_TYPE=RelWithDebInfo \
	    -DLIBOMP_CMAKE_BUILD_TYPE=RelWithDebInfo \
	    -DLIBOMPTARGET_PLUGINS_TO_BUILD='cuda;amdgpu'
fi

nice -n10 ninja -j$(nproc --all) install


