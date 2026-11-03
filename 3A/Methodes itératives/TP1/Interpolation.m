function I2hh = Interpolation(N)

    I2hh = zeros(N-1, N/2-1);

    for j = 1:N/2-1
        i = 2*j - 1;
        I2hh(i:i+2, j) = [0.5 1 0.5]';
    end

end