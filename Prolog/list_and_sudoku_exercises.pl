/*
 * Here are a few exercises to help someone understand Prolog.
 */

% append(X, Y, Z) is true when Z is the list X followed by the list Y. This is
% an exercise, it replaces the append/3 that is built into Prolog.
append([],X,X).
append([X|Y],Z,[X|W]) :-
    append(Y,Z,W).

% palindroom(List) is true when the list is a palindrome. An empty list and a
% list with one element always are. For other lists the last element has to be
% equal to the first element H and the part in between (Result) has to be a
% palindrome. The append splits the tail T into Result and that last element.
palindroom([]).
palindroom([_]).
palindroom([H|T]) :-
    append(Result, [H], T),
    palindroom(Result).

% sudoku4(Puzzle, Solution) solves a 4x4 sudoku. The puzzle is a list of rows,
% in which an open spot is an unbound variable (_). A sudoku is solved when
% every row, column and block passes the check. The variables are named after
% their row and column, so BC is the spot in the second row and the third
% column.
sudoku4(Puzzle, Solution) :-
    Solution = Puzzle,

    Puzzle = [[AA, AB, AC, AD],
              [BA, BB, BC, BD],
              [CA, CB, CC, CD],
              [DA, DB, DC, DD]],

    Row1 = [AA, AB, AC, AD],
    Row2 = [BA, BB, BC, BD],
    Row3 = [CA, CB, CC, CD],
    Row4 = [DA, DB, DC, DD],

    Col1 = [AA, BA, CA, DA],
    Col2 = [AB, BB, CB, DB],
    Col3 = [AC, BC, CC, DC],
    Col4 = [AD, BD, CD, DD],

    Block1 = [AA, AB, BA, BB],
    Block2 = [AC, AD, BC, BD],
    Block3 = [CA, CB, DA, DB],
    Block4 = [CC, CD, DC, DD],

    check(Row1), check(Row2), check(Row3), check(Row4),
    check(Col1), check(Col2), check(Col3), check(Col4),
    check(Block1), check(Block2), check(Block3), check(Block4).

% check(Row) is true when the four elements are the numbers 1 to 4 in any
% order. Prolog fills in the open spots to make this true.
check(Row) :-
    member(1, Row),
    member(2, Row),
    member(3, Row),
    member(4, Row).
