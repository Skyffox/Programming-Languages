/*
 * Some queries which answer the questions in the Prolog assignment. Load the
 * matching file (for example: swipl find_paths.pl) and copy a query to the
 * prompt. This file itself is not meant to be loaded.
 */

% Queries for list_and_sudoku_exercises.pl
?- append([A], [B], [A,B]).
?- append([A], [B], [B,A]).
?- palindroom([A, B, B, A]).
?- palindroom([A, B, B]).
?- sudoku4([[3,_,4,_],[_,1,_,3],[2,3,_,_],[1,_,_,2]], Solution).


% Opdracht 1 (find_paths.pl): paden zoeken
% Welke paden zijn er van 1 naar 3, van 3 naar 5 en van 5 naar 4?
?- path(1, 3, Path).
?- path(3, 5, Path).
?- path(5, 4, Path).


% Opdracht 2 (shortest_path.pl): het kortste pad vinden
% Wat zijn de kosten van ieder pad van 5 naar 4 om deze te bewandelen?
?- path(5, 4, Path).
?- cost([edge(5, 4, 2)], Cost).
?- cost([edge(5, 1, 3), edge(1, 2, 5), edge(2, 4, 3)], Cost).
?- cost([edge(5, 1, 3), edge(1, 2, 5), edge(2, 5, 5), edge(5, 4, 2)], Cost).

% Wat zijn de kortste paden van 1 naar 3, van 3 naar 5 en van 5 naar 4?
?- shortestPath(1, 3, Path).
?- shortestPath(3, 5, Path).
?- shortestPath(5, 4, Path).


% Opdracht 3 (timetable_route.pl): reistijden integreren
% Hoeveel minuten kost het om van Amsterdam Amstel naar Sittard te reizen?
?- shortestPath("Amsterdam Amstel" at Start, "Sittard" at End, Path).
?- cost([travel("Amsterdam Amstel"at 11:15, "Utrecht Centraal"at 11:38, 23),
         travel("Utrecht Centraal"at 11:38, "'s-Hertogenbosch"at 12:8, 30),
         travel("'s-Hertogenbosch"at 12:8, "Eindhoven"at 12:32, 24),
         travel("Eindhoven"at 12:32, "Weert"at 12:49, 17),
         travel("Weert"at 12:49, "Roermond"at 13:2, 13),
         travel("Roermond"at 13:2, "Sittard"at 13:21, 19)], Cost).

% Tussen ’s-Hertogenbosch en Eindhoven zijn er werkzaamheden. Er worden bussen
% ingezet tussen deze twee stations. De bus vertrekt vijf minuten na de
% aankomsttijd, en de rit duurt zo’n dertig minuten. Hoeveel minuten kost het
% om van Amsterdam Centraal naar Maastricht te gaan? Dit is met de hand
% uitgerekend: vertrek om 11:08, aankomst in 's-Hertogenbosch om 12:08, met de
% bus van 12:13 tot 12:43 naar Eindhoven en daar verder met de trein van 13:02,
% die om 14:05 aankomt. Dat is samen 177 minuten.


% Opdracht 4 (timetable_route_with_changes.pl): overstappen
% Wat is het reisplan van Amsterdam Science Park naar ’s-Hertogenbosch, hoeveel
% minuten kost het en hoevaak moeten we overstappen?
?- shortestPath("Amsterdam Science Park" at 11:10,
                "'s-Hertogenbosch" at _, Schedule).
