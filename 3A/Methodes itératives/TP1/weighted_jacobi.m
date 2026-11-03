function um = weighted_jacobi(A,u0,f,omega,m)
    D = diag(diag(A));
    I_D = inv(D);
    I = eye(size(A));
    u_k = u0;
    for k = 1:m
        u_k = (I - omega*I_D*A)*u_k + omega*I_D*f;
    end
    um = u_k;
end