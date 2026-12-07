default: testing.c gemm_collection.c utils.c
	gcc \
		-fopenmp -foffload=nvptx-none -foffload="-O3" \
		-Wall -fcf-protection=none \
		gemm_collection.c utils.c testing.c -o testing \
		-no-pie -lcudart -lcublas -lm -lopenblas
	gcc \
        -fopenmp -foffload=nvptx-none -foffload="-O3" \
        -Wall -fcf-protection=none \
        gemm_collection.c utils.c gpu_vs_cpu.c -o gpu_vs_cpu \
        -no-pie -lcudart -lcublas -lm -lopenblas
	gcc \
        -fopenmp -foffload=nvptx-none -foffload="-O3" \
        -Wall -fcf-protection=none \
        gemm_collection.c utils.c gpu_with_cpu.c -o gpu_with_cpu \
        -no-pie -lcudart -lcublas -lm -lopenblas
	rm -f *.o

debug:
	($(MAKE) clean default CDEFS=-DDBG)


clean: 
	rm -f *.o testing gpu_vs_cpu gpu_with_cpu

cleanall: 
	rm -f *.o *.csv *.png testing gpu_vs_cpu gpu_with_cpu
