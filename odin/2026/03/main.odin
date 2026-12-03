package main

import "../utils"
import "core:fmt"
import vmem "core:mem/virtual"
import "core:os"
import "core:slice"
import "core:strings"
import "core:sync"
import "core:thread"

main :: proc() {
	part2()
}

Pos :: struct {
	r: int,
	c: int,
}

Square :: struct {
	r1: int,
	r2: int,
	c1: int,
	c2: int,
}

buildSquare :: proc(r1, r2, c1, c2: int) -> Square {
	return Square{r1 = min(r1, r2), r2 = max(r1, r2), c1 = min(c1, c2), c2 = max(c1, c2)}
}

part1 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./03/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	mat := make([dynamic][]string, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		// fmt.println(line)
		append(&mat, strings.split(line, ""))
	}
	utils.print(mat[:])

	fmt.println()

	lookup := make(map[int][dynamic]Pos)
	for _, rowI in mat {
		for c, colI in mat[rowI] {
			if c == "#" {
				pos := Pos {
					r = rowI,
					c = colI,
				}
				if !(rowI in lookup) {
					lookup[rowI] = make([dynamic]Pos, arena_alloc)
				}
				append(&lookup[rowI], pos)
			}
		}
	}
	utils.print(lookup)

	squares := make(map[Square]bool)
	for row, posArr in lookup {
		l := len(posArr)
		for i := 0; i < l; i += 1 {
			for j := i + 1; j < l; j += 1 {
				p1 := posArr[i]
				p2 := posArr[j]
				// row search up and down
				rowSearchDiff := abs(p1.c - p2.c)
				curRow := p1.r
				belowRow := curRow + rowSearchDiff
				if belowRow in lookup {
					square, ok := getSquare(lookup[belowRow][:], curRow, belowRow, p1.c, p2.c)
					if ok {
						squares[square] = true
					}
				}
				aboveRow := curRow - rowSearchDiff
				if aboveRow in lookup {
					square, ok := getSquare(lookup[aboveRow][:], curRow, aboveRow, p1.c, p2.c)
					if ok {
						squares[square] = true
					}
				}


			}
		}
	}
	utils.print(squares)
	fmt.println("len: ", len(squares))

}

getSquare :: proc(posArr: []Pos, curRow, searchedRow, col1, col2: int) -> (Square, bool) {
	//contains c1 and c2
	pos1 := Pos{searchedRow, col1}
	pos2 := Pos{searchedRow, col2}
	if slice.contains(posArr, pos1) && slice.contains(posArr, pos2) {
		return buildSquare(curRow, searchedRow, col1, col2), true
	}

	return Square{}, false
}

part2 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./03/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	mat := make([dynamic][]string, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		// fmt.println(line)
		append(&mat, strings.split(line, ""))
	}
	utils.print(mat[:])

	fmt.println()

	points := make([dynamic]Pos, arena_alloc)
	for _, rowI in mat {
		for c, colI in mat[rowI] {
			if c == "#" {
				pos := Pos {
					r = rowI,
					c = colI,
				}
				append(&points, pos)
			}
		}
	}
	utils.print(points[:])
	fmt.println(len(points))

	runPara(points[:])

}

//4 sites (short sides) must be equal size and 2 (diagonal sides) also
isSquare :: proc(points: [4]Pos) -> bool {
	distances := [6]int{}

	index := 0
	for i := 0; i < 4; i += 1 {
		for j := i + 1; j < 4; j += 1 {
			p1 := points[i]
			p2 := points[j]
			dx := p1.r - p2.r
			dy := p1.c - p2.c
			dist := dx * dx + dy * dy
			distances[index] = dist
			index += 1
		}
	}
	// fmt.printfln("len: %d sites: %v", len(sites), sites)


	side := distances[0]
	diagonal := 0
	sides := 0
	diagonals := 0

	for d in distances {
		if d == 0 {
			return false
		}

		if d == side {
			sides += 1
		} else if diagonals == 0 {
			diagonal = d
			diagonals = 1
		} else if d == diagonal {
			diagonals += 1
		} else {
			return false
		}
	}

	return sides == 4 && diagonals == 2 && diagonal == 2 * side
}

RotatedSquare :: struct {
	r1: int,
	c1: int,
	r2: int,
	c2: int,
	r3: int,
	c3: int,
	r4: int,
	c4: int,
}

Worker_Context :: struct {
	points: []Pos,
	counts: []int,
}

square_task :: proc(task: thread.Task) {
	ctx := cast(^Worker_Context)task.data
	i := task.user_index

	l := len(ctx.points)
	local_count := 0

	for j := i + 1; j < l; j += 1 {
		for k := j + 1; k < l; k += 1 {
			for m := k + 1; m < l; m += 1 {
				p := [4]Pos{ctx.points[i], ctx.points[j], ctx.points[k], ctx.points[m]}

				if isSquare(p) {
					local_count += 1
				}
			}
		}
	}

	ctx.counts[i] = local_count
}

runPara :: proc(points: []Pos) {
	THREAD_COUNT :: 12

	l := len(points)

	counts := make([]int, l)
	defer delete(counts)

	work := Worker_Context {
		points = points,
		counts = counts,
	}

	pool: thread.Pool
	thread.pool_init(&pool, allocator = context.allocator, thread_count = THREAD_COUNT)
	defer thread.pool_destroy(&pool)

	// Submit one task for every i.
	for i in 0 ..< l {
		thread.pool_add_task(
			&pool,
			allocator = context.allocator,
			procedure = square_task,
			data = &work,
			user_index = i,
		)
	}

	// Start workers and wait for completion.
	thread.pool_start(&pool)
	thread.pool_finish(&pool)

	// Collect results.
	count := 0
	for c in counts {
		count += c
	}

	fmt.println("Total squares:", count)
}
