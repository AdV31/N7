MPICC=smpicc
CFLAGS=-g -O4

all: ring

%.o: %.c
	echo $@
	$(MPICC) -c -Wall -o $@ $<

ring: ring.o
	$(MPICC) -o $@ $^ 

clean:
	rm -f ring ring.o