MPICC=smpicc
CFLAGS=-g -O4

all: MultAv

%.o: %.c
	echo $@
	$(MPICC) -c -Wall -o $@ $< 

MultAv: MultAv.o
	$(MPICC) -o $@ $^ 

clean:
	rm -rf *.o MultAv
