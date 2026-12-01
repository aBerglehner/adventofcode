package main

import "../utils"
import "core:fmt"
import vmem "core:mem/virtual"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

main :: proc() {
	part2()
}

Node :: struct {
	freq: int,
	num:  int,
}

part1 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./01/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	nums := make([dynamic]Node, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		fmt.println(line)
		n, _ := strconv.parse_int(line)
		index := findIndex(nums[:], n)
		if index == -1 {
			append(&nums, Node{1, n})
		} else {
			cur := nums[index]
			nums[index] = Node{cur.freq + 1, cur.num}
		}
	}
	slice.sort_by(nums[:], proc(a, b: Node) -> bool {
		return a.freq > b.freq
	})
	fmt.println(nums)

	res := 1
	for v in nums[:3] {
		res *= v.num
	}
	fmt.println("res: ", res)

}

findIndex :: proc(nums: []Node, searchedNum: int) -> int {
	for v, i in nums {
		if v.num == searchedNum {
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

	path := "./01/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	nums := make([dynamic]Node, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		fmt.println(line)
		n, _ := strconv.parse_int(line)
		index := findIndex(nums[:], n)
		if index == -1 {
			append(&nums, Node{1, n})
		} else {
			cur := nums[index]
			nums[index] = Node{cur.freq + 1, cur.num}
		}
	}
	slice.sort_by(nums[:], proc(a, b: Node) -> bool {
		return a.freq < b.freq
	})
	fmt.println(nums[:5])

	res := 1
	for v in nums[:3] {
		res *= v.num
	}
	fmt.println("res: ", res)

}
// 78325782073 -> too high
