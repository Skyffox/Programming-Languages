/*
 * In this file we extend timetable_route.pl to also work with changes between
 * stations such that we can catch a train that departs later than we arrive at
 * the same station.
 */

% Defines the operators "at" and ":", to write a time and place as:
% "Amsterdam Centraal" at 11:08
:- op(100, xfx, at).
:- op(50, xfx, :).

% The timetable. Each route is a single train with the stations it stops at.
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

route([
    "Amsterdam Science Park" at 11:10,
    "Amsterdam Centraal" at 11:20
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

% It is also possible to wait at the station for a train that departs later.
% The waiting time is added to the path as wait(Station, Minutes).
path(From at H1:M1, To, Visited, Path) :-
    route(Stations),
    member(From at H2:M2, Stations),
    before(H1:M1, H2:M2),
    wait(From at H1:M1, From at H2:M2, Minutes),
    path(From at H2:M2, To, [wait(From, Minutes)|Visited], Path).

% Calculates the cost of a path, by adding up the costs of each travel.
cost([], 0).
cost([H|T], Cost) :-
    H = travel(_, _, Y),
    cost(T, X),
    Cost is X + Y.

% The waiting time is also a part of the cost.
cost([wait(_, Minutes)|T], TotalCost) :-
    cost(T, Cost),
    TotalCost is Cost + Minutes.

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

% Calculates the waiting time between the arrival of a train and the departure
% of another train at the same station.
wait(Station at H1:M1, Station at H2:M2, Minutes) :-
    travel(_, Station at H1:M1, _),
    travel(Station at H2:M2, _, _),
    diffTime(H1:M1, H2:M2, Minutes).

% before is true when the first time is earlier than the second time.
before(H1:M1, H2:M2) :-
    60 * H1 + M1 < 60 * H2 + M2.
