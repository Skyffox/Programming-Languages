"""Draw a maze that is read from standard input.

Usage: python3 print_maze.py [width] < maze_no_walls.txt
"""

import sys

# Each box in the maze is a digit: 1 is a wall on the south side, 2 is a wall
# on the east side and 4 means that the box is on the route. These are added
# up. The first bit is the index in SOUTH, the other two bits are the index in
# EAST.
SOUTH = ("  +", "--+")
EAST = ("   ", "  |", "OO ", "OO|")


def main():
    """Print the maze, the width is needed to draw the top wall."""
    width = int(sys.argv[1]) if len(sys.argv) == 2 else 16

    print("+" + "--+" * width)
    for line in sys.stdin:
        cells = [int(char) for char in line.strip()]
        print("|", *[EAST[cell >> 1 & 3] for cell in cells], sep="")
        print("+", *[SOUTH[cell & 1] for cell in cells], sep="")


if __name__ == "__main__":
    main()
