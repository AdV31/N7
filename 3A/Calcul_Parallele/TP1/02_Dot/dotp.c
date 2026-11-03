#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <mpi.h>

// perform the dot product between the two vectors x and y of size n
double dot(double x[], double y[], int n);

int main( int argc, char *argv[] ) {

  int my_rank, size;

  MPI_Init (NULL, NULL);

  MPI_Comm_rank (MPI_COMM_WORLD, &my_rank);
  MPI_Comm_size (MPI_COMM_WORLD, &size);

  int data_size;
  double *x, *y;
  double local_dot, global_dot1, global_dot2, reference;

  if(my_rank == 0){
    data_size = size*5;
    x = (double *) malloc(data_size*sizeof(double));
    y = (double *) malloc(data_size*sizeof(double));
   
    // fill the two vectors with values 0, 1, 2, ..., data_size-1 (easy + known reference value for the dot product)
    for(int i = 0; i < data_size; i++) {
      x[i] = (double) i;
      y[i] = (double) i;
      //printf("[MPI process %d] value[%d]: %f\n", my_rank, i, x[i]);
    }
  }

  // Communication of the size of the data to all nodes
  MPI_Bcast(&data_size, 1, MPI_INT, 0, MPI_COMM_WORLD);

  // compute the reference value for the dot product
  // sum of the squares of the first n integers: 0^2 + 1^2 + 2^2 + ... + (n-1)^2 = (n-1)*n*(2*(n-1)+1)/6
  reference = (double) ((data_size - 1)*(data_size)*(2*(data_size - 1)+1)/6);

  // Each node allocates its local data
  int local_data_size = data_size/size;
  double *local_x = malloc(local_data_size*sizeof(double));
  double *local_y = malloc(local_data_size*sizeof(double));

  // Communication of the data to all nodes
  MPI_Scatter(x, local_data_size, MPI_DOUBLE, local_x, local_data_size, MPI_DOUBLE, 0, MPI_COMM_WORLD);
  MPI_Scatter(y, local_data_size, MPI_DOUBLE, local_y, local_data_size, MPI_DOUBLE, 0, MPI_COMM_WORLD);

  // Each node computes its local dot product
  local_dot  = dot(local_x, local_y, local_data_size);

  printf("[MPI process %d] my local dot product: %f\n", my_rank, local_dot);

  /* Two-step operation */

  global_dot1 = 0.0;

  // Step 1
  // Use a collective communication to compute the global dot product in such a way that the node 0 gets this value
  MPI_Reduce(&local_dot, &global_dot1, 1, MPI_DOUBLE, MPI_SUM, 0, MPI_COMM_WORLD);

  // Node 0 displays the global value and the reference (sum of first integer ^ 2)
  if(my_rank == 0) {
    printf("[MPI process %d] *Two-step collective operation* global dot product: %f == %f\n", my_rank, global_dot1, reference);
  }

  // Step 2
  // Use a collective communication to broadcast the global value on each node
  MPI_Bcast(&global_dot1, 1, MPI_DOUBLE, 0, MPI_COMM_WORLD);

  // A node i (i different from 0) displays the global value
  printf("Je suis le processus %d et j'ai comme valeur %f\n", my_rank, global_dot1);
  
  /* One-step operation */

  global_dot2 = 0;

  // Step 3
  // Now use one single collective communication to perfom both step 1 and 2
  MPI_Allreduce(&local_dot, &global_dot2, 1, MPI_DOUBLE, MPI_SUM, MPI_COMM_WORLD);

  // Another node displays the global value
  printf("Je suis le processus %d et j'ai comme valeur %f\n", my_rank, global_dot2);

  MPI_Finalize();

  return EXIT_SUCCESS;

}

double dot(double x[], double y[], int n){
  double res = 0.0;

  for(int i = 0; i < n; i++) {
    res += x[i]*y[i];
  }

  return res;
}
