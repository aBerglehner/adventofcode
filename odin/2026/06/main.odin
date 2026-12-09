package main

import "../utils"
import "core:container/queue"
import "core:fmt"
import vmem "core:mem/virtual"
import "core:os"
import "core:strconv"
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

	path := "./06/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	adj := make(map[int][dynamic]int, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		fmt.println(line)
		points := strings.split(line, "-")

		point, _ := strconv.parse_int(points[0])
		if !(point in adj) {
			adj[point] = make([dynamic]int, arena_alloc)
		}
		connections := strings.split(points[1], ",")
		for v in connections {
			c, _ := strconv.parse_int(v)
			if !(c in adj) {
				adj[c] = make([dynamic]int, arena_alloc)
			}

			append(&adj[point], c)
			append(&adj[c], point)
		}
	}

	utils.print(adj)

	pointByMaxDistance := make(map[int]int, arena_alloc)
	point := -1
	minDistance := 9999999999999999
	for key in adj {
		distance := findMaxDistance(adj, key)
		if distance < minDistance {
			minDistance = distance
			point = key
		}
		pointByMaxDistance[key] = distance
	}
	// utils.print(pointByMaxDistance)
	fmt.printfln("point: %d distance: %d", point, minDistance)
	fmt.println("done")


}

Node :: struct {
	p:     int,
	steps: int,
}

findMaxDistance :: proc(adj: map[int][dynamic]int, point: int) -> int {
	q: queue.Queue(Node)
	queue.init(&q)
	defer queue.destroy(&q)

	seen := make(map[int]bool)
	seen[point] = true
	defer delete(seen)
	queue.enqueue(&q, Node{point, 0})

	max := 0
	for queue.len(q) > 0 {
		cur := queue.dequeue(&q)
		if cur.steps > max {
			max = cur.steps
		}

		for neighbour in adj[cur.p] {
			if neighbour in seen {
				continue
			}
			seen[neighbour] = true
			newNode := Node {
				p     = neighbour,
				steps = (cur.steps + 1),
			}
			queue.enqueue(&q, newNode)

		}
	}
	return max
}

part2 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./06/test"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	adj := make(map[int][dynamic]int, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		fmt.println(line)
		points := strings.split(line, "-")

		point, _ := strconv.parse_int(points[0])
		if !(point in adj) {
			adj[point] = make([dynamic]int, arena_alloc)
		}
		connections := strings.split(points[1], ",")
		for v in connections {
			c, _ := strconv.parse_int(v)
			if !(c in adj) {
				adj[c] = make([dynamic]int, arena_alloc)
			}

			append(&adj[point], c)
			append(&adj[c], point)
		}
	}

	utils.print(adj)

	pointByMaxDistance := make(map[int]int, arena_alloc)
	point := -1
	minDistance := 9999999999999999
	for key in adj {
		distance := findMaxDistance(adj, key)
		if distance < minDistance {
			minDistance = distance
			point = key
		}
		pointByMaxDistance[key] = distance
	}
	// utils.print(pointByMaxDistance)
	fmt.printfln("point: %d distance: %d", point, minDistance)
	fmt.println("done")


}
