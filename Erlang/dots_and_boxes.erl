% This program has been implemented to play the Dots and Boxes game. The game
% is played as follows. Players take turns to draw either a horizontal or
% vertical line between two dots in the grid, which is the playing field. The
% players must try to complete a room in the grid since this will earn them
% points. The game ends when no line can be drawn anymore between two dots.
%
% Two or more bots compete against each other on a M by N grid. A bot completes
% a room when possible and draws a random line otherwise. Two rules of the game
% have not been implemented: the points are not counted and a player does not
% get another turn after completing a room.
%
% A grid is a tuple {Width, Height, Walls}. A wall is represented by the two
% cells it separates, for example {{4, 3}, {5, 3}} is the wall between the
% cells (4, 3) and (5, 3). Cell (0, 0) is in the top left corner. For the walls
% on the edge one of the two cells lies outside of the grid.
%
% Use dots_and_boxes:start(). to start the game.


-module(dots_and_boxes).
-export([get_wall/3, new_grid/2, has_wall/4, add_wall/4, print_grid/1,
        get_cell_walls/2, get_all_walls/2, get_open_spots/1,
        choose_random_wall/1, build_random_wall/1, get_open_cell_walls/3,
        get_completable_walls/1, get_completable_wall/1, build_wall/1,
        player/1, start/0]).


% Get the position of the wall on the given side of a cell. The top or left
% cell always comes first, so both cells next to a wall give the same position.
get_wall(X, Y, Dir) ->
    case Dir of
        north -> {{X, Y - 1}, {X, Y}};
        south -> {{X, Y}, {X, Y + 1}};
        east -> {{X, Y}, {X + 1, Y}};
        west -> {{X - 1, Y}, {X, Y}}
    end.


% Create a new grid of size Width x Height.
new_grid(Width, Height) ->
    {Width, Height, []}.


% Checks whether a wall has already been built.
has_wall(X, Y, Dir, {_, _, List}) ->
    lists:member(get_wall(X, Y, Dir), List).


% Adds a new wall to the list of walls, unless the wall has already been built.
add_wall(X, Y, Dir, Grid) ->
    case has_wall(X, Y, Dir, Grid) of
        true -> Grid;
        false -> put_wall(get_wall(X, Y, Dir), Grid)
    end.


% Put a wall, given by its position, at the end of the list of walls.
put_wall(Wall, {Width, Height, List}) ->
    {Width, Height, List ++ [Wall]}.


% Print the current board row by row. For each row this first prints the walls
% above the cells and then the walls on the left of the cells. The extra row
% and column at the end are needed for the south and east edge of the grid.
print_grid(Grid) ->
    io:fwrite("~nGame board:~n~n"),
    {_, Height, _} = Grid,
    lists:foreach(fun(Row) ->
        print_hlines(Row, Grid),
        print_vlines(Row, Grid)
    end,
    lists:seq(0, Height)).


% Print the dots and the walls on the north side of the cells in a row.
print_hlines(Row, Grid) ->
    {Width, _, _} = Grid,
    lists:foreach(fun(Col) ->
        case has_wall(Col, Row, north, Grid) of
            true -> io:format("+--");
            false -> io:format("+  ")
        end
    end,
    lists:seq(0, Width)),
    io:format("~n").


% Print the walls on the west side of the cells in a row.
print_vlines(Row, Grid) ->
    {Width, _, _} = Grid,
    lists:foreach(fun(Col) ->
        case has_wall(Col, Row, west, Grid) of
            true -> io:format("|  ");
            false -> io:format("   ")
        end
    end,
    lists:seq(0, Width)),
    io:format("~n").


% Return the positions of the four walls around a cell.
get_cell_walls(X, Y) ->
    lists:map(fun(Dir) ->
        get_wall(X, Y, Dir)
    end,
    [north, east, south, west]).


% Return all the walls of the grid. Neighbouring cells share a wall, so usort
% is used to remove the duplicates.
get_all_walls(W, H) ->
    lists:usort([Wall || X <- lists:seq(0, W - 1),
                         Y <- lists:seq(0, H - 1),
                         Wall <- get_cell_walls(X, Y)]).


% Return all the walls that have yet to be built.
get_open_spots(Grid) ->
    {Width, Height, List} = Grid,
    get_all_walls(Width, Height) -- List.


% Takes a random element from a list.
choose_random(List) ->
    lists:nth(rand:uniform(length(List)), List).


% Choose a random wall from the walls that have yet to be built.
choose_random_wall(Grid) ->
    choose_random(get_open_spots(Grid)).


% Build a random wall and add it to the grid.
build_random_wall(Grid) ->
    put_wall(choose_random_wall(Grid), Grid).


% Return the walls around a single cell that have yet to be built.
get_open_cell_walls(X, Y, Grid) ->
    {_, _, List} = Grid,
    get_cell_walls(X, Y) -- List.


% Return the walls that complete a room. These are the walls of the cells that
% have exactly one open wall: the pattern [Wall] skips all the other cells.
get_completable_walls(Grid) ->
    {Width, Height, _} = Grid,
    [Wall || X <- lists:seq(0, Width - 1),
             Y <- lists:seq(0, Height - 1),
             [Wall] <- [get_open_cell_walls(X, Y, Grid)]].


% Choose a random wall from the walls that complete a room.
get_completable_wall(Grid) ->
    choose_random(get_completable_walls(Grid)).


% Build a wall to complete a room when possible, otherwise build a random wall.
build_wall(Grid) ->
    case get_completable_walls(Grid) of
        [] -> build_random_wall(Grid);
        _ -> put_wall(get_completable_wall(Grid), Grid)
    end.


% Code from the lecture to rotate players, moves the first player to the end.
rotate([H|T]) ->
    T ++ [H].


% Ask the user for a number, until a positive number has been given.
read_number(Prompt) ->
    case string:to_integer(string:trim(io:get_line(Prompt))) of
        {Number, []} when is_integer(Number), Number > 0 ->
            Number;
        _ ->
            io:fwrite("Please enter a positive number.~n"),
            read_number(Prompt)
    end.


% Initialize the amount of players to play the game and set the size of the
% grid. Then I spawn all the players and send the grid and players to the first
% player to start the game.
start() ->
    NumPlayers = read_number("Enter the number of players to play Rooms: "),
    Width = read_number("Enter the width of the grid: "),
    Height = read_number("Enter the height of the grid: "),
    Grid = new_grid(Width, Height),
    Players = [spawn(?MODULE, player, [X]) || X <- lists:seq(1, NumPlayers)],
    io:fwrite("~nWelcome to the game Rooms!"),
    io:format("~nGrid size: ~w x ~w", [Width, Height]),
    io:format("~nAmount of players in this game: ~w ~n", [NumPlayers]),
    hd(Players) ! {Grid, rotate(Players)}.


% The process of a single player, most of this code was given as a tip in the
% lecture. The player waits for its turn, builds a wall and sends the new grid
% to the next player. The player who builds the last wall stops all the
% players.
player(PlayerID) ->
    receive
        {Grid, Players} ->
            {Width, Height, List} = Grid,
            case length(List) == length(get_all_walls(Width, Height)) - 1 of
                true ->
                    io:fwrite("~n"),
                    print_grid(Grid),
                    FinalMove = build_wall(Grid),
                    io:fwrite("~nPlayer ~w finishes the final turn.~n",
                        [PlayerID]),
                    print_grid(FinalMove),
                    % The game is over, send a stopping signal to each player.
                    lists:foreach(fun(P) -> P ! stop end, Players);
                false ->
                    io:fwrite("~n"),
                    print_grid(Grid),
                    Move = build_wall(Grid),
                    io:format("~nPlayer ~w finished their turn.", [PlayerID]),
                    hd(Players) ! {Move, rotate(Players)},
                    player(PlayerID)
            end;
        stop ->
            io:fwrite("The game is over.~n")
    end.
