A = [0,1,0,0,0,1,0,0,0,0;1,0,1,0,0,0,1,0,0,0;0,1,0,1,0,0,0,1,0,0;0,0,1,0,1,0,0,0,1,0;0,0,0,1,0,1,0,0,0,1;1,0,0,0,1,0,0,1,1,0;0,1,0,0,0,0,0,0,1,1;0,0,1,0,0,1,0,0,0,1;0,0,0,1,0,1,1,0,0,0;0,0,0,0,1,0,1,1,0,0];

p1_max=9;

for p1 = 1:p1_max
    % Compute the number of closed walks of length p1 in the Peterson graph represented by adjacency matrix A
    A_p1 = A^p1;
    nb_closed_walks = trace(A_p1);
    
    % Display the result
    fprintf('Number of closed walks of length %d: %d\n', p1, nb_closed_walks);
end

% Results :
% >> Q4
% Number of closed walks of length 1: 0
% Number of closed walks of length 2: 30
% Number of closed walks of length 3: 0
% Number of closed walks of length 4: 170
% Number of closed walks of length 5: 100
% Number of closed walks of length 6: 1236
% Number of closed walks of length 7: 1540
% Number of closed walks of length 8: 10002
% Number of closed walks of length 9: 17712