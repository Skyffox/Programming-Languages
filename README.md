# Programmeertalen

Solutions to the assignments of the course *Programmeertalen* (Programming
Languages, BSc Informatica, University of Amsterdam, 2018).

The project consists of five separate assignments, each in a different
language:

| Folder    | Assignment                                                                                                       |
|-----------|------------------------------------------------------------------------------------------------------------------|
| `Erlang`  | *Rooms* (Dots and Boxes), played by computer players that each run in their own process.                          |
| `Go`      | A concurrent maze solver that explores the maze with goroutines.                                                  |
| `Haskell` | A *Mastermind* solver and a set of small puzzles about folds.                                                     |
| `Prolog`  | A travel planner: finding (shortest) paths in a graph and in a train timetable.                                   |
| `Python`  | A Sudoku solver for grids of any square size (4x4, 9x9, 16x16), without recursion.                                |

## Requirements

You only need the tools for the languages you want to run.

| Language | Needed                           |
|----------|----------------------------------|
| Erlang   | Erlang/OTP 21 or newer           |
| Go       | Go                               |
| Haskell  | GHC                              |
| Prolog   | SWI-Prolog 7 or newer            |
| Python   | Python 3.8 or newer              |

The Python programs only use the standard library.


## How to run

Run the commands from the folder of the assignment, for example after
`cd Python`.

### Erlang

Start `erl` and enter:

```erlang
c(dots_and_boxes).
dots_and_boxes:start().
```

The game asks for the number of players and the size of the grid. It prints the
board after every turn, but it does not keep score.

### Go

```bash
go run maze_solver.go maze_long_route.txt | python3 print_maze.py 40
```

The argument of `print_maze.py` is the width of the maze: 20 for
`maze_no_walls.txt` and 40 for the others. The boxes on the route are marked with `OO`.

### Haskell

```bash
runghc MastermindAverage.hs   # Average number of tries of the solver (slow)
ghci FoldPuzzles.hs           # Try the puzzles, e.g. isPalindrome "abba"
```

`MastermindAverage.hs` tries all 1296 codes, which takes a few minutes with
`runghc`. A compiled program is faster: `ghc -O MastermindAverage.hs`, followed
by `./MastermindAverage`.

### Prolog

```bash
swipl shortest_path.pl
```

```prolog
?- shortestPath(3, 5, Path).
```

`example_queries.pl` lists example queries for each file. Copy them to the prompt, the
file itself is not meant to be loaded.

### Python

```bash
python3 sudoku_solver.py grids/hard_9_grid.txt
python3 list_exercises.py
```

In a grid file, every line is a row and a 0 is an open spot.

## Project layout

```text
.
├── README.md
├── .pylintrc                             Pylint rules
├── Erlang/
│   └── dots_and_boxes.erl                The game Rooms (Dots and Boxes)
├── Go/
│   ├── maze_solver.go                    Maze solver
│   ├── print_maze.py                     Draws a maze
│   ├── maze_no_walls.txt                 20x20, without walls
│   ├── maze_long_route.txt               40x20, shortest route is 399 boxes
│   ├── maze_short_route.txt              40x20, shortest route is 42 boxes
│   └── maze_no_exit.txt                  40x20, the exit cannot be reached
├── Haskell/
│   ├── Mastermind.hs                     Mastermind solver
│   ├── MastermindAverage.hs              Prints the solver's average tries
│   ├── FoldPuzzles.hs                    Exercises about folds
│   └── BasicFunctions.hs                 Basic functions from the lecture
├── Prolog/
│   ├── list_and_sudoku_exercises.pl      List exercises, 4x4 Sudoku solver
│   ├── find_paths.pl                     Finding paths in a graph
│   ├── shortest_path.pl                  Shortest path in a graph
│   ├── timetable_route.pl                Shortest route in a timetable
│   ├── timetable_route_with_changes.pl   Timetable with changing trains
│   └── example_queries.pl                Example queries for these files
└── Python/
    ├── sudoku_solver.py                  Sudoku solver
    ├── list_exercises.py                 Exercises with lists
    └── grids/                            Example Sudokus
```
