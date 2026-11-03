function A = getMatrixA(N)
    h = 1/N;
    V = ones(N-1, 1);
    A = (1/h^2)*(2*diag(V,0) - diag(V(1:N-2),1) - diag(V(1:N-2),-1));
end