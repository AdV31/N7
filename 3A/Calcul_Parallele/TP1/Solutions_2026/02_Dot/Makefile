MPICC=smpicc
CFLAGS=-g -O4

all: dotp

%.o: %.c
	echo $@
	$(MPICC) -c -Wall -o $@ $<

dotp: dotp.o
	$(MPICC) -o $@ $^  -lm

clean:
	rm -rf *.o dotp
