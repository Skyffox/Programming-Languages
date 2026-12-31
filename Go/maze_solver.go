/*
 * In this file we implement a maze solver in Go. In the context of this
 * program a maze is a rectangular field of square boxes. These boxes have four
 * sides which can be open or blocked by a wall. A solution to the maze is a
 * path of connected boxes from the start (upper left of the field) to the exit
 * of the maze. The exit of the maze is on an edge on the southeast side of the
 * field. An edge is where an open side leads to somewhere outside of the
 * rectangular field.
 *
 * Example use:
 * go run maze_solver.go maze_no_walls.txt | python3 print_maze.py 20
 *
 * Bonus: The solution is not guaranteed to be the shortest path. This can be
 * easily seen with maze_no_walls.txt: the shortest path is a straight line, but
 * the program often finds a longer one. It returns the first route that reaches
 * an exit, and which goroutine is the first depends on the scheduler.
 *
 * To find the shortest path, the program could explore the maze in rounds. In
 * each round all the routes are extended by one box, with a goroutine for each
 * route, and the next round only starts when all these goroutines are
 * finished. Then all routes have the same length, so the first exit that is
 * found is the nearest.
 */

package main

import (
	"bufio"
	"errors"
	"fmt"
	"os"
	"sync"
)

const (
	southWall byte = 1 << iota // The first flag.
	eastWall                   // The second flag.
	onRoute                    // The third flag.
)

// Maze contains the flags of each box. The flags are stored in the ASCII
// digits of the input file, since the last four bits of '0' are all zero.
type Maze [][]byte

// Position is the location of a box in the maze.
type Position struct {
	Row, Col int
}

// readMaze reads a maze from a file and checks whether it is a rectangle that
// consists of the digits 0 to 3.
func readMaze(path string) (Maze, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer f.Close()

	var maze Maze
	s := bufio.NewScanner(f)
	for s.Scan() {
		row := []byte(s.Text())
		if len(row) == 0 || len(maze) > 0 && len(row) != len(maze[0]) {
			return nil, fmt.Errorf("%s: line %d has an incorrect length",
				path, len(maze)+1)
		}
		for _, box := range row {
			if box < '0' || box > '3' {
				return nil, fmt.Errorf("%s: line %d contains %q",
					path, len(maze)+1, box)
			}
		}
		maze = append(maze, row)
	}
	if err := s.Err(); err != nil {
		return nil, err
	}
	if len(maze) == 0 {
		return nil, errors.New(path + ": the maze is empty")
	}
	return maze, nil
}

// openSouth returns true when there is no wall south of the position.
func (maze Maze) openSouth(pos Position) bool {
	return maze[pos.Row][pos.Col]&southWall == 0
}

// openEast returns true when there is no wall east of the position.
func (maze Maze) openEast(pos Position) bool {
	return maze[pos.Row][pos.Col]&eastWall == 0
}

// isExit returns true when an open side leads to outside of the maze.
func (maze Maze) isExit(pos Position) bool {
	return pos.Row == len(maze)-1 && maze.openSouth(pos) ||
		pos.Col == len(maze[0])-1 && maze.openEast(pos)
}

// neighbours returns the boxes that can be reached from a position, which may
// not be an exit. The north and west edge of the maze are always walls.
func (maze Maze) neighbours(pos Position) (next []Position) {
	north := Position{pos.Row - 1, pos.Col}
	south := Position{pos.Row + 1, pos.Col}
	east := Position{pos.Row, pos.Col + 1}
	west := Position{pos.Row, pos.Col - 1}

	if pos.Row > 0 && maze.openSouth(north) {
		next = append(next, north)
	}
	if maze.openSouth(pos) {
		next = append(next, south)
	}
	if maze.openEast(pos) {
		next = append(next, east)
	}
	if pos.Col > 0 && maze.openEast(west) {
		next = append(next, west)
	}
	return next
}

// solve returns a route from the start to an exit of the maze, or nil when
// there is none. Every box is explored by its own goroutine, which sends the
// routes to the neighbouring boxes back over a channel. The first route that
// reaches an exit is the solution. After that no new goroutines are started
// and the function returns when all the running goroutines are finished.
//
// I took a lot of inspiration from slide 43 and 46 when to start a new
// goroutine and when to terminate goroutines.
func solve(maze Maze) (solution []Position) {
	// Limit each box to a single visit with a sync.Once for each box.
	visited := make([][]sync.Once, len(maze))
	for i, row := range maze {
		visited[i] = make([]sync.Once, len(row))
	}

	routes := make(chan []Position)
	done := make(chan struct{})

	explore := func(route []Position) {
		for _, next := range maze.neighbours(route[len(route)-1]) {
			// Create a new route, since routes may not share their memory.
			newRoute := make([]Position, len(route), len(route)+1)
			copy(newRoute, route)
			routes <- append(newRoute, next)
		}
		done <- struct{}{}
	}

	// Check a new route and explore it further when that is needed.
	running := 0
	visit := func(route []Position) {
		pos := route[len(route)-1]
		if solution != nil {
			return
		}
		if maze.isExit(pos) {
			solution = route
			return
		}
		visited[pos.Row][pos.Col].Do(func() {
			running++
			go explore(route)
		})
	}

	visit([]Position{{0, 0}})
	for running > 0 {
		select {
		case route := <-routes:
			visit(route)
		case <-done:
			running--
		}
	}
	return solution
}

// main prints the maze with the solution marked in it.
func main() {
	if len(os.Args) != 2 {
		fmt.Fprintln(os.Stderr, "Usage: go run maze_solver.go <maze file>")
		os.Exit(1)
	}

	maze, err := readMaze(os.Args[1])
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	for _, pos := range solve(maze) {
		maze[pos.Row][pos.Col] |= onRoute
	}
	for _, line := range maze {
		fmt.Println(string(line))
	}
}
