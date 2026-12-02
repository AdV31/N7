load("./Data 2026/Roget.mat");

G = graph(A);
G_plot = plot(G);
deg = sum(A,2);

[deg_sort, I] = sort(deg,"descend");

highlight(G_plot,I(1:3), "NodeColor", "black");

leaves = I(deg_sort == 1);

edges_leaves = [];
for i = 1:length(leaves)
    edges_leaves = [edges_leaves, outedges(G,leaves(i))];
end

highlight(G_plot, "Edges", edges_leaves, "EdgeColor", "red", "LineWidth", 2);

A_triangle = diag(A^3);

[triangle_sort, I_triangle] = sort(A_triangle);


highlight(G_plot,I_triangle(1:3), "NodeColor", "green");
