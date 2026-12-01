package my_utils

import "core:fmt"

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
printMat :: proc(mat: $T/[][]$E) {
	fmt.println("matrix: ")
	for row in mat {
		fmt.println(row)
	}
	fmt.println()
}
