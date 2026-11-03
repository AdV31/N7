import getMatrixA.*;
import weighted_jacobi.*;
import Restriction.*;
import Interpolation.*;

% N = 4;

% A = getMatrixA(N);

% rhsf = 2*ones(N-1, 1);

% sol_ref = A \ rhsf;

% clear all;
% N = 64;
% h = 1/N;
% A = getMatrixA(N);
% omega = 2/3;
% rhsf = zeros(N-1,1);

% j = 1:N-1;
% k = 24;

% % kieme vecteur propre
% u0 = sin(j/N*pi*k);

% m = 10;
% um = weighted_jacobi(A,u0',rhsf,omega,m);

% x=h:h:1-h;
% plot(x,u0,x, um);
% legend('u0','um');
% title('Damping effect of weighted Jacobi method')

I = Interpolation(8)
R = Restriction(8)