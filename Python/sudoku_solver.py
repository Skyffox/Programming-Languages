"""Solve a Sudoku of arbitrary (square) size.

A solved Sudoku has distinct numbers in every row, column and block, ranging
from 1 to the length of a row. The input file contains one row per line, with
the numbers separated by whitespace. A 0 represents an open spot.

Usage: python3 sudoku_solver.py grids/simple_4_grid.txt
"""

import math
import sys


def read_grid(path):
    """Read a Sudoku from a file and return it as a nested list of numbers.

    Raises a ValueError when the file does not contain a valid Sudoku grid.
    """
    with open(path, encoding="utf-8") as file:
        grid = [[int(element) for element in line.split()] for line in file if line.strip()]

    size = len(grid)
    if size == 0 or math.isqrt(size) ** 2 != size:
        raise ValueError(f"the number of rows ({size}) is not a square number")
    for number, row in enumerate(grid, start=1):
        if len(row) != size:
            raise ValueError(f"row {number} has {len(row)} numbers, expected {size}")
        if not all(0 <= num <= size for num in row):
            raise ValueError(f"row {number} has a number outside 0-{size}")
    return grid


def print_grid(grid):
    """Print the grid in the same layout as the input."""
    for row in grid:
        print(" ".join(f"{num:<2}" for num in row).rstrip())


def groups_of(used, row, col):
    """Return the used numbers of the row, column and block of a spot."""
    rows, cols, blocks = used
    block_size = math.isqrt(len(rows))
    block = row // block_size * block_size + col // block_size
    return rows[row], cols[col], blocks[block]


def find_used_numbers(grid):
    """Return the numbers used in each row, column and block as lists of sets.

    Returns None when a number occurs twice in the same row, column or block.
    """
    size = len(grid)
    used = [[set() for _ in range(size)] for _ in range(3)]

    for i, row in enumerate(grid):
        for j, num in enumerate(row):
            if num == 0:
                continue
            groups = groups_of(used, i, j)
            if any(num in group for group in groups):
                return None
            for group in groups:
                group.add(num)
    return used


def solve_sudoku(grid):
    """Fill in the open spots of the grid, return whether this is possible.

    This is a depth-first search which always continues with the open spot that
    has the fewest possible numbers. The search keeps its own stack, because
    recursion is not allowed in this assignment. Each item on the stack is a
    filled spot together with the numbers that still have to be tried there.
    """
    used = find_used_numbers(grid)
    if used is None:
        return False

    size = len(grid)
    numbers = set(range(1, size + 1))
    open_spots = {(i, j) for i in range(size) for j in range(size) if grid[i][j] == 0}

    def candidates(spot):
        return numbers.difference(*groups_of(used, *spot))

    stack = []
    while open_spots:
        # Go one level deeper, into the most constrained open spot.
        spot = min(open_spots, key=lambda spot: len(candidates(spot)))
        open_spots.remove(spot)
        stack.append((spot, sorted(candidates(spot), reverse=True)))

        # Backtrack to the last spot that still has a number left to try.
        while stack:
            (i, j), untried = stack[-1]
            if grid[i][j] != 0:
                # The previous number did not work out, so take it back.
                for group in groups_of(used, i, j):
                    group.remove(grid[i][j])
                grid[i][j] = 0
            if untried:
                grid[i][j] = untried.pop()
                for group in groups_of(used, i, j):
                    group.add(grid[i][j])
                break
            # No numbers left, so an earlier spot has to change.
            open_spots.add((i, j))
            stack.pop()
        else:
            return False
    return True


def main():
    """Read the Sudoku given on the command line, solve it and print it."""
    if len(sys.argv) != 2:
        sys.exit(f"Usage: {sys.argv[0]} <grid file>")

    try:
        grid = read_grid(sys.argv[1])
    except (OSError, ValueError) as error:
        sys.exit(f"Could not read the sudoku: {error}")

    print("This is the input sudoku:\n")
    print_grid(grid)

    solvable = solve_sudoku(grid)
    print("\nIs this sudoku solvable:", solvable)

    if solvable:
        print("This is the output sudoku:\n")
        print_grid(grid)


if __name__ == "__main__":
    main()
