load("../TP1/Data 2026/Roget.mat");

% a) Calculate the degree of each node in the graph and sort them to extract the three nodes with the lowest degree and the three nodes with the highest degree.

deg = sum(A,2);
[deg_sort, I] = sort(deg,"descend");

if deg_sort(3) ~= deg_sort(4)
    highest_degree_nodes = I(1:3);
else
    highest_degree_nodes = I(1:4);
    i = 4;
    while deg_sort(i) == deg_sort(i+1)
        highest_degree_nodes = [highest_degree_nodes; I(i+1)];
        i = i + 1;
    end
end

if deg_sort(end-2) ~= deg_sort(end-3)
    lowest_degree_nodes = I(end-2:end);
else
    lowest_degree_nodes = I(end-3:end);
    i = length(deg_sort) - 3;
    while deg_sort(i) == deg_sort(i-1)
        lowest_degree_nodes = [lowest_degree_nodes; I(i-1)];
        i = i - 1;
    end
end

fprintf('Nodes with the lowest degree: %s\n', mat2str(lowest_degree_nodes));
fprintf('Nodes with the highest degree: %s\n', mat2str(highest_degree_nodes));

% Results :
% Nodes with the lowest degree: [962;970;972;993;954;948;944;911;898;897;891;836;791;588;564;546;493;428;427;413;411;403;402;399;384;382;375;361;358;354;349;341;335;323;283;252;249;206;162;121;114;109;103;101;92;90;21]
% Nodes with the highest degree: [541;449;652]

% b) Show a histogram of the degree distribution of the graph.

histogram(deg);
xlabel('Degree');
ylabel('Frequency');
title('Degree Distribution of the graph Roget');

% c) Calculate the radius and diameter of the graph as well as the average path length.

distances_matrix = distances(graph(A));
radius = min(max(distances_matrix));
diameter = max(max(distances_matrix));
average_path_length = mean(distances_matrix(:));

fprintf('Radius of the graph: %d\n', radius);
fprintf('Diameter of the graph: %d\n', diameter);
fprintf('Average path length of the graph: %.2f\n', average_path_length);

% Results :
% Radius of the graph: 6
% Diameter of the graph: 10
% Average path length of the graph: 4.07


% d) Identify the nodes in the shortest path from ui to vi for i = 1,2,3.

for i = 1:3
    ui = highest_degree_nodes(i);
    vi = lowest_degree_nodes(i);
    [path, path_length] = shortestpath(graph(A), ui, vi);
    fprintf('Shortest path from node %d to node %d: %s (Length: %d)\n', ui, vi, mat2str(path), path_length);
end

% Results :
% Shortest path from node 541 to node 962: [541 446 470 961 962] (Length: 4)
% Shortest path from node 449 to node 970: [449 455 465 852 973 971 970] (Length: 6)
% Shortest path from node 652 to node 972: [652 612 973 972] (Length: 3)