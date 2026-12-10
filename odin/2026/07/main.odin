package main

import "../utils"
import "core:fmt"
import vmem "core:mem/virtual"
import "core:os"
import "core:strconv"
import "core:strings"

main :: proc() {
	part2()
}

Vec2 :: struct {
	x: int,
	y: int,
}

Points :: struct {
	a: string,
	b: string,
}

From :: struct {
	point: string,
	x:     int,
	y:     int,
}

part1 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./07/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	//is at -> corrdinates
	lookupAt := make(map[string]Vec2, arena_alloc)
	//between -> F and C
	lookupBetween := make(map[string]Points, arena_alloc)
	//from -> from A
	lookupFrom := make(map[string]From, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		if strings.contains(line, "is at") {
			// fmt.println("is at: ", line)
			strs := strings.split(line, " is at ")
			point := strs[0]
			vecs := strings.split(strs[1], ",")
			x, _ := strconv.parse_int(vecs[0])
			y, _ := strconv.parse_int(vecs[1])
			lookupAt[point] = Vec2 {
				x = x,
				y = y,
			}

		} else if strings.contains(line, "between") {
			// fmt.println("between: ", line)
			strs := strings.split(line, " is between ")
			point := strs[0]
			points := strings.split(strs[1], " and ")
			lookupBetween[point] = Points {
				a = points[0],
				b = points[1],
			}

		} else if strings.contains(line, "from") {
			// fmt.println("from: ", line)
			strs := strings.split(line, " is ")
			point := strs[0]
			cordinateAndPoint := strings.split(strs[1], " from ")
			cordinates := strings.split(cordinateAndPoint[0], ",")
			x, _ := strconv.parse_int(cordinates[0])
			y, _ := strconv.parse_int(cordinates[1])
			otherPoint := cordinateAndPoint[1]
			lookupFrom[point] = From {
				point = otherPoint,
				x     = x,
				y     = y,
			}


		} else {
			fmt.println("!!not found: ", line)
		}

	}
	fmt.println()
	// utils.print(lookupAt, "lookupAt")
	// utils.print(lookupBetween, "lookupBetween")
	// utils.print(lookupFrom, "lookupFrom")

	//go through between and from until they are empty
	//we will check if point is in lookupAt and if put it into it and than delete it from between or from
	for i in 1 ..= 100_000 {

		if "SHOVEL" in lookupAt {
			fmt.println("res: ", lookupAt["SHOVEL"])
			fmt.println("broke at run: ", i)
			break
		}

		for key, value in lookupFrom {
			if value.point in lookupAt {
				startPoint := lookupAt[value.point]
				xx := startPoint.x + value.x
				yy := startPoint.y + value.y
				newVec := Vec2 {
					x = xx,
					y = yy,
				}
				lookupAt[key] = newVec
				delete_key(&lookupFrom, key)
			}
		}

		for key, v in lookupBetween {
			if v.a in lookupAt && v.b in lookupAt {
				a := lookupAt[v.a]
				b := lookupAt[v.b]
				xx := (a.x + b.x) / 2
				yy := (a.y + b.y) / 2
				newVec := Vec2 {
					x = xx,
					y = yy,
				}
				lookupAt[key] = newVec

				delete_key(&lookupBetween, key)
			}
		}

	}

	fmt.println()
	fmt.println("after")
	// utils.print(lookupAt, "lookupAt")
	// utils.print(lookupBetween, "lookupBetween")
	// utils.print(lookupFrom, "lookupFrom")
	fmt.printfln(
		"lookupAt: %d lookupBetween: %d lookupFrom: %d",
		len(lookupAt),
		len(lookupBetween),
		len(lookupFrom),
	)


}

part2 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./07/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	//is at -> corrdinates
	lookupAt := make(map[string]Vec2, arena_alloc)
	//between -> F and C
	lookupBetween := make(map[string]Points, arena_alloc)
	//from -> from A
	lookupFrom := make(map[string]From, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		if strings.contains(line, "is at") {
			// fmt.println("is at: ", line)
			strs := strings.split(line, " is at ")
			point := strs[0]
			vecs := strings.split(strs[1], ",")
			x, _ := strconv.parse_int(vecs[0])
			y, _ := strconv.parse_int(vecs[1])
			lookupAt[point] = Vec2 {
				x = x,
				y = y,
			}

		} else if strings.contains(line, "between") {
			// fmt.println("between: ", line)
			strs := strings.split(line, " is between ")
			point := strs[0]
			points := strings.split(strs[1], " and ")
			lookupBetween[point] = Points {
				a = points[0],
				b = points[1],
			}

		} else if strings.contains(line, "from") {
			// fmt.println("from: ", line)
			strs := strings.split(line, " is ")
			point := strs[0]
			cordinateAndPoint := strings.split(strs[1], " from ")
			cordinates := strings.split(cordinateAndPoint[0], ",")
			x, _ := strconv.parse_int(cordinates[0])
			y, _ := strconv.parse_int(cordinates[1])
			otherPoint := cordinateAndPoint[1]
			lookupFrom[point] = From {
				point = otherPoint,
				x     = x,
				y     = y,
			}


		} else {
			fmt.println("!!not found: ", line)
		}

	}
	fmt.println()
	utils.print(lookupAt, "lookupAt")
	utils.print(lookupBetween, "lookupBetween")
	utils.print(lookupFrom, "lookupFrom")

	//go through between and from until they are empty
	//we will check if point is in lookupAt and if put it into it and than delete it from between or from
	for i in 1 ..= 100_000 {

		if "X" in lookupAt {
			fmt.println("res: ", lookupAt["X"])
			fmt.println("broke at run: ", i)
			break
		}

		for key, value in lookupFrom {
			if value.point in lookupAt {
				startPoint := lookupAt[value.point]
				xx := startPoint.x + value.x
				yy := startPoint.y + value.y
				newVec := Vec2 {
					x = xx,
					y = yy,
				}
				lookupAt[key] = newVec
				delete_key(&lookupFrom, key)
			}
		}

		for key, v in lookupBetween {
			if v.a in lookupAt && v.b in lookupAt {
				a := lookupAt[v.a]
				b := lookupAt[v.b]
				xx := (a.x + b.x) / 2
				yy := (a.y + b.y) / 2
				newVec := Vec2 {
					x = xx,
					y = yy,
				}
				lookupAt[key] = newVec

				delete_key(&lookupBetween, key)
			}
		}

	}

	fmt.println()
	fmt.println("after")
	utils.print(lookupAt, "lookupAt")
	utils.print(lookupBetween, "lookupBetween")
	utils.print(lookupFrom, "lookupFrom")
	fmt.printfln(
		"lookupAt: %d lookupBetween: %d lookupFrom: %d",
		len(lookupAt),
		len(lookupBetween),
		len(lookupFrom),
	)


}
