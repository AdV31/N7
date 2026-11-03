#include <stdio.h>
#include <stdlib.h>
#include <mpi.h>

int main( int argc, char *argv[] ) {

  int value;
  int my_rank, size;
  int previous, next;
  MPI_Status status;

  MPI_Init (NULL, NULL);

  // Get number of processes
  MPI_Comm_rank (MPI_COMM_WORLD, &my_rank);
  MPI_Comm_size (MPI_COMM_WORLD, &size);

  // determine my neighbors according to my rank

  value = 1;
  

  // The nodes, starting with node 0, transmit the value to each other,
  // each time multiplying it by 2.
  // At the end of the transmission, node 0 receives the value 2^(size-1)
  //
  // Instruction: before each send and after each receive, each node displays
  //   - its rank
  //   - the type communication (send, recv)
  //   - the value

  if (my_rank == 0) {
    value = 1;
    MPI_Send(&value, 1, MPI_INT, my_rank+1, 0, MPI_COMM_WORLD);
    MPI_Recv(&value, 1, MPI_INT, size-1, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
    printf("%d\n", value);
    printf("%d\n", my_rank);
  } else {

    MPI_Recv(&value, 1, MPI_INT, my_rank-1, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
    value = value * 2;
    MPI_Send(&value, 1, MPI_INT, (my_rank+1)%size, 0, MPI_COMM_WORLD);
    printf("%d\n", value);
    printf("%d\n", my_rank);

  }

  

  printf("The End\n");

  MPI_Finalize();

  return EXIT_SUCCESS;

}
