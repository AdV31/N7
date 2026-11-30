load("./Data 2026/Roget.mat");
G=graph(A);

tic

Dist = zeros(size(A));
I=find(A);

Dist(I) = 1;
i = 1;
A_boucle = A;
while ~isempty(find(~Dist,1))
    i = i+1;
    A_boucle = A_boucle*A;
    I = find(A_boucle);
    Dist(I(find(Dist(I)==0)))= i;
end

Dist = Dist - diag(diag(Dist));

temps = toc

tic

Dist_vrai = distances(G);

temps = toc

length(find(Dist~=Dist_vrai))
