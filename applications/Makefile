
LIBS:=-lcudart
OMP:=-fopenmp -fopenmp-targets=nvptx64 -Xopenmp-target=nvptx64 --offload-arch=sm_90
OPTS:=-O3 -march=sapphirerapids -fuse-ld=lld
SETTINGS:=${INCLUDE} ${LIBS} ${OMP} ${OPTS}

benchmarks:
	clang++ ${SETTINGS} ./01MxM.cpp -o ./01MxM.out
	clang++ ${SETTINGS} ./02MxMDepLinear.cpp -o ./02MxMDepLinear.out

all: benchmarks

clean:
	rm *.out

.PHONY:benchmarks
