#+feature dynamic-literals
package main

import "../utils"
import "core:fmt"
import vmem "core:mem/virtual"
import "core:os"
import "core:slice"
import "core:strings"

main :: proc() {
	part2()
}

part1 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./02/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	instructions: string
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		// fmt.println(line)
		instructions = line
	}
	fmt.println(instructions)

	pattern := [?]rune{'r', 'o', 'y', 'g', 'b', 'v'}
	patL := len(pattern)
	patI := 0

	traveled := 0
	for r, i in instructions {
		nextI := findIndex(pattern[:], r)
		if nextI > patI {
			traveled += nextI - patI
		} else {
			traveled += patL - patI + nextI
		}
		patI = nextI
	}
	fmt.println("traveled: ", traveled)

}

findIndex :: proc(pattern: []rune, searched: rune) -> int {
	for r, i in pattern {
		if r == searched {
			return i
		}
	}
	return -1
}

part2 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./02/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	ins := make([dynamic]rune, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		// fmt.println(line)
		for s in strings.split(line, "") {
			append(&ins, rune(s[0]))
		}
	}
	fmt.println("ins before: ", ins)
	prio := map[rune]int {
		'o' = 5,
		'y' = 4,
		'g' = 3,
		'b' = 2,
		'v' = 1,
		'r' = 0,
	}

	slice.sort_by_with_data(ins[:], proc(a, b: rune, data: rawptr) -> bool {
			prio := (^map[rune]int)(data)^
			return prio[a] < prio[b]
		}, &prio)


	fmt.println("ins after: ", ins)

	pattern := [?]rune{'r', 'o', 'y', 'g', 'b', 'v'}
	patL := len(pattern)
	patI := 0

	traveled := 0
	for r, i in ins {
		nextI := findIndex(pattern[:], r)
		if nextI > patI {
			traveled += nextI - patI
		} else {
			traveled += patL - patI + nextI
		}
		patI = nextI
	}
	fmt.println("traveled: ", traveled)

}
