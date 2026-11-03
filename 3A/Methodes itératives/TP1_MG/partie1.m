clear all;

N = 64;
h = 1/N;
A = getMatrixA(N);
rhsf(1:N-1,1) = 0;

omega = 2/3;
%omega = 1;

j = 1:N-1;
k = 48;

% kieme vecteur propre
u0 = sin(j/N*k*pi);

% Apply m iterations of weighted Jacobi
m = 10;
ump1 = weighted_jacobi(A, u0', rhsf, omega, m);

x=h:h:1-h;
plot(x, u0, x, ump1);
legend('um','ump1');
title('Damping effect of weighted Jacobi method')
