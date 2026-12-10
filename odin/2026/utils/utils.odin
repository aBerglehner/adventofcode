package my_utils

import "core:fmt"
import "core:slice"

Pos :: struct {
	r: int,
	c: int,
}

//right,down,left,up
Dirs := [4]Pos{Pos{0, 1}, Pos{1, 0}, Pos{0, -1}, Pos{-1, 0}}

//x before y
Vector2 :: struct {
	x: int, //horizontal
	y: int, //vertical
}


//$T/Some_Type	Polymorphic parameter constrained by a type pattern. $E is the type
@(private)
printMat :: proc(mat: $T/[][]$E, name := "matrix") {
	fmt.printfln("%v: ", name)
	for row in mat {
		fmt.println(row)
	}
	fmt.println()
}

@(private)
printList :: proc(list: []$E, name := "list") {
	fmt.printfln("%v: ", name)
	for row in list {
		fmt.println(row)
	}
	fmt.println()
}

@(private)
printMap :: proc(lookup: $T/map[$E]$F, name := "map") {
	fmt.printfln("%v: ", name)
	for key, value in lookup {
		fmt.printfln("key: %v value: %v", key, value)
	}
	fmt.println()
}

print :: proc {
	printMat,
	printList,
	printMap,
}

//4 sites (short sides) must be equal size and 2 (diagonal sides) also
isSquare :: proc(points: [4]Pos) -> bool {
	sites := make([dynamic]int, 0, 6)
	defer delete(sites)

	for i := 0; i < 4; i += 1 {
		for j := i + 1; j < 4; j += 1 {
			p1 := points[i]
			p2 := points[j]
			dx := p1.r - p2.r
			dy := p1.c - p2.c
			dist := dx * dx + dy * dy
			append(&sites, dist)
		}
	}
	slice.sort(sites[:])
	return sites[0] == sites[3] && sites[4] == sites[len(sites) - 1]
}

parseIntToString :: proc(n: int) -> string {
	return fmt.tprintf("%d", n)
}
