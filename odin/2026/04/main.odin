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

	path := "./04/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	patterns := make([dynamic][]string, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		append(&patterns, strings.split(line, ""))
		// fmt.println(line)
	}
	utils.print(patterns[:])
	//available colors
	colors := [?]string{"r", "o", "y", "g", "b", "v"}

	res := 0
	for v in patterns {
		markers := slice.count(v, "?")
		leftOvers := len(v) - markers
		if markers == 0 {
			res += shortestSequence(v)
		} else if leftOvers == 0 || leftOvers == 1 { 	//idea: if 0 or 1 colors return 1
			res += 1
			fmt.println("early exit: ", 1)
			continue
		} else {
			fmt.println("we need to do this: ", v)
			r := permutation(v)
			res += r
			fmt.println("res: ", r)
		}
		fmt.println()
	}
	fmt.println("res: ", res)

}

uniqueColors :: proc(colorsByIndex: map[int]string) -> int {
	lookup := make(map[string]bool)
	defer delete(lookup)
	for _, value in colorsByIndex {
		lookup[value] = true
	}
	return len(lookup)
}

permutation :: proc(strs: []string) -> int {
	//only the colors that exist already
	colorsByIndex := make(map[int]string)
	defer delete(colorsByIndex)
	for v, i in strs {
		if v != "?" {
			colorsByIndex[i] = v
		}
	}
	fmt.println(colorsByIndex)
	lenColors := len(colorsByIndex)
	if lenColors == 1 {
		return 1
	}

	minPatternLength := uniqueColors(colorsByIndex)

	for patternLength in minPatternLength ..= len(strs) {
		if allMatch(patternLength, colorsByIndex) {
			return patternLength
		}
	}

	return 0
}

// 0 1 2 3 4 5 6 7
// o ? ? v ? ? ? y
// o v y v o
//
// 3
//
// o
//     0%5 -> 0
//
// v
//     1%5 -> 1
//
// v
//     3%5 -> 3
//
// y
//     7%5 -> 2
//
//
// 4
//
// v
//     5%4 -> 1
//
// b
//     2%4 -> 2
//
// g
//     3%4 -> 3
//
allMatch :: proc(patternLength: int, colorsByIndex: map[int]string) -> bool {
	//also colorsByIndex
	lookup := make(map[int]string)
	defer delete(lookup)

	//all must be not in the map
	//if than it must be the same string
	for index, color in colorsByIndex {
		res := index % patternLength
		foundColor := lookup[res]
		if foundColor != "" {
			if color != foundColor {
				return false
			}
		} else {
			lookup[res] = color
		}
	}

	return true
}

//find shortest sequence -> "rgbrgbrgbr" -> sequence "rgb" -> return 3
shortestSequence :: proc(strs: []string) -> int {
	l := len(strs)

	outer: for patternLen := 1; patternLen < l; patternLen += 1 {
		pattern := strs[:patternLen]

		for i := 0; i < l; i += 1 {
			if strs[i] != pattern[i % patternLen] {
				continue outer
			}
		}

		fmt.println("pattern: ", pattern)
		return patternLen
	}

	return l
}

part2 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./04/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	patterns := make([dynamic]string, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		append(&patterns, ..strings.split(line, ""))
		// fmt.println(line)
	}
	// utils.print(patterns[:])

	res := 0
	r := permutation(patterns[:])
	res += r
	fmt.println("res: ", res)

}
