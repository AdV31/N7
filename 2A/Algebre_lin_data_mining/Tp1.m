A = [100; 200; 300; 400];
G = [1 1 1; 2 2 4; 3 4 5; 1 0 1];
b = [-151.66; 96.534; -253.27; -1202.7];
Chi = 2;

Pa = A*inv(A'*A)*A';
Q = G'*G - G'*Pa*G;
I_barre = inv(G'*(eye(size(G,1))-Pa)*G)*(G'*(eye(size(G,1))-Pa)*b);

sol = parcours(Q,I_barre,Chi);

function minimum = parcours(Q, I_barre, chi)

    R=chol(Q);
    n = length(I_barre);
    I = zeros(n,1);
    rou = round(I_barre);
    chi = (rou - I_barre)'*Q*(rou - I_barre);

    minimum=chi;

    [minimum, I_min] = recursion(n, n, I, I_barre, R, minimum, chi, I)
end


function [minimum, I_min] = recursion(j, n, I, I_barre, R, minimum, seuil, I_min)
    penalite = 0;
    for k = j+1:n
        penalite = penalite + R(j,k)*(I(k)-I_barre(k));
    end
    terme_racine = sqrt(max(0, seuil));
    gj = ceil(-terme_racine / R(j,j) + I_barre(j) - penalite / R(j,j));
    dj = floor(terme_racine / R(j,j) + I_barre(j) - penalite / R(j,j));
    
    for ij = gj:dj
        I(j) = ij;
        val_j = (R(j,j)*(I(j)-I_barre(j)) + penalite)^2;
        
        if j == 1
            phi = norm(R*(I-I_barre))^2;
            if phi < minimum
                minimum = phi;
                I_min = I;
            end
        else
            [minimum, I_min] = recursion(j-1, n, I, I_barre, R, minimum, seuil-val_j, I_min);
        end
    end
end