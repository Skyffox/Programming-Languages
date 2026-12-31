/*
 * In this file we are searching for the shortest path between two vertices.
 * We do this by determining the cost of a certain path. The path with the
 * lowest cost is the shortest path.
 */

% The edges that form our graph: edge(From, To, Cost).
edge(1,2,5).
edge(2,1,3).
edge(2,3,4).
edge(2,4,3).
edge(2,5,5).
edge(3,1,9).
edge(3,2,2).
edge(5,1,3).
edge(5,4,2).

% path(From, To, Path) is true when Path is a list of edges that leads from
% From to To. Prolog finds all the paths one by one. The path is built in
% reversed order by path/4, because it is easier to add an element to the front
% of a list.
path(From, To, Path) :-
    path(From, To, [], Q),
    reverse(Q, Path).

% path(From, To, Visited, Path) does the search. Visited contains the edges
% that have been used so far, the last one first. This clause is for the last
% step: there is a direct edge to the destination.
path(From, To, Path, [edge(From, To, Cost)|Path]) :-
    edge(From, To, Cost).

% Otherwise travel to another vertex first and continue from there. This may
% not be the destination, that is what the clause above is for. An edge may not
% be used twice, otherwise the search could go around in circles forever.
path(From, To, Visited, Path) :-
    edge(From, Next, Cost),
    Next \== To,
    \+ member(edge(From, Next, Cost), Visited),
    path(Next, To, [edge(From, Next, Cost)|Visited], Path).

% Calculates the cost of a path, by adding up the costs of each edge.
cost([], 0).
cost([H|T], Cost) :-
    H = edge(_, _, Y),
    cost(T, X),
    Cost is X + Y.

% Finds the path with the lowest cost. findall/3 collects all the possible
% paths as (Cost, Path) pairs. Sorting these puts the cheapest path in front.
shortestPath(From, To, Path) :-
    Goal = path(From, To, PathTemp),
    findall((Cost, PathTemp), (Goal, cost(PathTemp, Cost)), List),
    sort(List, [H|_]),
    H = (_, Path).
