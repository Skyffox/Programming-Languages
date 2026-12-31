/*
 * Instead of working with the graph we now work with a route. Which means we
 * now have stations, arrival and departure times. From these times we can
 * calculate the travel time and from that we can determine the actual
 * shortest path between two stations.
 */

% Defines the operators "at" and ":", to write a time and place as:
% "Amsterdam Centraal" at 11:08
:- op(100, xfx, at).
:- op(50, xfx, :).

% The timetable. Each route is a single train with the stations it stops at.
route([
    "Amsterdam Centraal" at 11:08,
    "Amsterdam Amstel" at 11:15,
    "Utrecht Centraal" at 11:38,
    "'s-Hertogenbosch" at 12:08,
    "Eindhoven" at 12:32,
    "Weert" at 12:49,
    "Roermond" at 13:02,
    "Sittard" at 13:21,
    "Maastricht" at 13:35
]).

route([
    "Amsterdam Centraal" at 11:38,
    "Amsterdam Amstel" at 11:45,
    "Utrecht Centraal" at 12:08,
    "'s-Hertogenbosch" at 12:38,
    "Eindhoven" at 13:02,
    "Weert" at 13:19,
    "Roermond" at 13:32,
    "Sittard" at 13:51,
    "Maastricht" at 14:05
]).

% path(From, To, Path) is true when Path is a list of travels that leads from
% From to To. Prolog finds all the paths one by one. The path is built in
% reversed order by path/4, because it is easier to add an element to the front
% of a list.
path(From, To, Path) :-
    path(From, To, [], Q),
    reverse(Q, Path).

% path(From, To, Visited, Path) does the search. Visited contains the travels
% that have been used so far, the last one first. This clause is for the last
% step: there is a direct travel to the destination.
path(From, To, Path, [travel(From, To, Cost)|Path]) :-
    travel(From, To, Cost).

% Otherwise travel to another station first and continue from there. This may
% not be the destination, that is what the clause above is for. A travel may
% not be used twice, otherwise the search could go around in circles forever.
path(From, To, Visited, Path) :-
    travel(From, Next, Cost),
    Next \== To,
    \+ member(travel(From, Next, Cost), Visited),
    path(Next, To, [travel(From, Next, Cost)|Visited], Path).

% Calculates the cost of a path, by adding up the costs of each travel.
cost([], 0).
cost([H|T], Cost) :-
    H = travel(_, _, Y),
    cost(T, X),
    Cost is X + Y.

% Finds the path with the lowest cost. findall/3 collects all the possible
% paths as (Cost, Path) pairs. Sorting these puts the cheapest path in front.
shortestPath(From, To, Path) :-
    Goal = path(From, To, PathTemp),
    findall((Cost, PathTemp), (Goal, cost(PathTemp, Cost)), List),
    sort(List, [H|_]),
    H = (_, Path).

% diffTime is the number of minutes from the first to the second time.
diffTime(H1:M1, H2:M2, Minutes) :-
    Minutes is 60 * (H2 - H1) + (M2 - M1).

% travel(From, To, Cost) is true when a train goes from From to the next
% station To, without stops in between. The cost is the travel time in minutes.
travel(From at H1:M1, To at H2:M2, Cost) :-
    route(Station),
    nextto(From at H1:M1, To at H2:M2, Station),
    diffTime(H1:M1, H2:M2, Cost).
