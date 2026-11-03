function ump1 = weighted_jacobi(A, u0, f, omega, m)

D = diag(diag(A));
Id = speye(size(A,1));
invD = inv(D);
um = u0;

for i =1:m
    um = (Id-omega*invD*A)*um + omega*(invD*f);
end

ump1 = um;
