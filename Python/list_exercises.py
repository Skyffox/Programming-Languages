"""A couple of exercises for learning Python and pythonic Python."""

from collections.abc import Iterable


def check_list(lst):
    """Return whether the list contains exactly the integers 1 to n."""
    return sorted(lst) == list(range(1, len(lst) + 1))


def gen_list(lst):
    """Yield each number from 1 to the maximum of the list that is missing."""
    present = set(lst)
    for num in range(1, max(lst, default=0)):
        if num not in present:
            yield num


def read_file(path):
    """Read a file with rows of integers and return them as a nested list."""
    with open(path, encoding="utf-8") as file:
        return [[int(element) for element in line.split()] for line in file]


def print_rows(lst):
    """Print each row of a nested list on its own line."""
    for row in lst:
        print(*row)


def sum_nested_it(lst):
    """Return the sum of an arbitrarily nested list, without recursion."""
    total = 0
    stack = [lst]
    while stack:
        item = stack.pop()
        if isinstance(item, Iterable):
            stack.extend(item)
        else:
            total += item
    return total


if __name__ == "__main__":
    print_rows(read_file("grids/simple_4_grid.txt"))
