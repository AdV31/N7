function Ih2h = Restriction(N)

    Ih2h = zeros(N/2-1, N-1);

    for i = 1:N/2-1
        j = 2*i -1;
        Ih2h(i, j:j+2)= [1 2 1]/4;
    end
end