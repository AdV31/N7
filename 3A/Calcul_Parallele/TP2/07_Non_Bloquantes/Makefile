MPICC=smpicc
CFLAGS=-g -O4

all: ring2

clean:
	rm -rf *.o ring2

%.o: %.c
	echo $@
	$(MPICC) -c -Wall -o $@ $< $(CFLAGS) $(INCLUDES)

ring2: ring2.o
	$(MPICC) -Dhave_mpi -o $@ $^ 
