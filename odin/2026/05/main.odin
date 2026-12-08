package main

import "../utils"
import "core:fmt"
import "core:mem"
import vmem "core:mem/virtual"
import "core:os"
import "core:slice"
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

	path := "./05/input"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	ins := make([dynamic]string, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		// fmt.println(line)
		strs := strings.split(line, " ")
		// fmt.println(strs)
		for s in strs {
			ss, _ := strings.remove_all(s, "[")
			ss, _ = strings.remove_all(ss, "]")
			append(&ins, ss)
		}
	}
	utils.print(ins[:])
	fmt.println()
	//0 is start
	// fmt.println("oct 123: ", parseIns(123, "oct"))
	// fmt.println("oct 173: ", parseIns(173, "oct"))
	// fmt.println("bksp 26: ", parseIns(26, "bksp"))
	// fmt.println("-> 101 1->8: ", parseIns(101, "1->8"))
	// fmt.println("-> 101 2->8: ", parseIns(101, "2->8"))
	// fmt.println("0 3: ", parseIns(0, "3"))
	// fmt.println("0 *11: ", parseIns(0, "*11"))
	// fmt.println("123 *11: ", parseIns(123, "*11"))
	// fmt.println("118 /7: ", parseIns(118, "/7"))
	// fmt.println("16 /7: ", parseIns(16, "/7"))

	l := len(ins)
	res := make([dynamic]int, arena_alloc)
	for i := 0; i < l; i += 1 {
		insI := ins[i]
		resI := parseIns(0, insI)
		for j := 0; j < l; j += 1 {
			insJ := ins[j]
			resJ := parseIns(resI, insJ)

			//only 3
			for k := 0; k < l; k += 1 {
				insK := ins[k]
				resK := parseIns(resJ, insK)
				if !slice.contains(res[:], resK) {
					append(&res, resK)
				}

			}
		}
	}

	//14945 -> too low
	sum := 0
	for v in res {
		sum += v
	}
	fmt.println("sum: ", sum)

}

parseIns :: proc(res: int, ins: string) -> int {
	newRes := 0
	switch {
	//oct -> parse form dezimal to octal
	case ins == "oct":
		return decimalToOctal(res)
	//bksp -> >> shift ones (trim right most) -> or better /10
	case ins == "bksp":
		return res / 10
	//includes -> than every left char should be replaced with the one to the right -> res= 101  1->8 801
	case strings.contains(ins, "->"):
		s := utils.parseIntToString(res)
		rep := strings.split(ins, "->")

		ss, _ := strings.replace_all(s, rep[0], rep[1])
		n, _ := strconv.parse_int(ss)
		return n
	//starts with * -> res */ n
	case strings.starts_with(ins, "*"):
		n, _ := strconv.parse_int(ins[1:])
		return res * n
	//starts with / -> res /= n
	case strings.starts_with(ins, "/"):
		n, _ := strconv.parse_int(ins[1:])
		return res / n
	//else just append to number -> res = res * 10 + n
	case:
		n, _ := strconv.parse_int(ins)
		return res * 10 + n
	}
}

decimalToOctal :: proc(n: int) -> int {
	result := 0
	multiplier := 1
	nn := n

	for nn > 0 {
		result += (nn % 8) * multiplier
		nn = nn / 8
		multiplier *= 10
	}

	return result
}

part2 :: proc() {
	arena: vmem.Arena
	arena_err := vmem.arena_init_growing(&arena)
	ensure(arena_err == nil)
	arena_alloc := vmem.arena_allocator(&arena)
	defer vmem.arena_destroy(&arena)

	path := "./05/test"
	data, err := os.read_entire_file(path, arena_alloc)
	if err != nil {
		fmt.println("err reading file")
		return
	}

	ins := make([dynamic]string, arena_alloc)
	for line in strings.split(string(data), "\n") {
		if line == "" {
			continue
		}
		// fmt.println(line)
		strs := strings.split(line, " ")
		// fmt.println(strs)
		for s in strs {
			ss, _ := strings.remove_all(s, "[")
			ss, _ = strings.remove_all(ss, "]")
			append(&ins, ss)
		}
	}
	utils.print(ins[:])
	fmt.println()
	//0 is start
	// fmt.println("oct 123: ", parseIns(123, "oct"))
	// fmt.println("oct 173: ", parseIns(173, "oct"))
	// fmt.println("bksp 26: ", parseIns(26, "bksp"))
	// fmt.println("-> 101 1->8: ", parseIns(101, "1->8"))
	// fmt.println("-> 101 2->8: ", parseIns(101, "2->8"))
	// fmt.println("0 3: ", parseIns(0, "3"))
	// fmt.println("0 *11: ", parseIns(0, "*11"))
	// fmt.println("123 *11: ", parseIns(123, "*11"))
	// fmt.println("118 /7: ", parseIns(118, "/7"))
	// fmt.println("16 /7: ", parseIns(16, "/7"))

	generateCombinations(ins[:], arena_alloc)

}

generate :: proc(ins: []string, current: ^[dynamic]string, max_depth: int, res: ^[dynamic]int) {
	if len(current) > 0 {

		curRes := 0
		for v in current {
			curRes += parseInsP2(curRes, v)
		}
		if !slice.contains(res[:], curRes) {
			append(res, curRes)
		}

	}

	if len(current) == max_depth {
		return
	}

	for button in ins {
		append(current, button)
		generate(ins, current, max_depth, res)
		pop(current)
	}
}

generateCombinations :: proc(ins: []string, arena_alloc: mem.Allocator) {
	current := make([dynamic]string)
	res := make([dynamic]int, arena_alloc)
	defer delete(current)

	generate(ins, &current, len(ins), &res)
	sum := 0
	for v in res {
		sum += v
	}
	//12471226
	//35332647
	fmt.println("sum: ", sum)
	fmt.println("done")
}

parseInsP2 :: proc(res: int, ins: string) -> int {
	newRes := 0
	switch {
	//oct -> parse form dezimal to octal
	case ins == "oct":
		newRes = decimalToOctal(res)
	//bksp -> >> shift ones (trim right most) -> or better /10
	case ins == "bksp":
		newRes = res / 10
	//includes -> than every left char should be replaced with the one to the right -> res= 101  1->8 801
	case strings.contains(ins, "->"):
		s := utils.parseIntToString(res)
		rep := strings.split(ins, "->")

		ss, _ := strings.replace_all(s, rep[0], rep[1])
		n, _ := strconv.parse_int(ss)
		newRes = n
	//starts with * -> res */ n
	case strings.starts_with(ins, "*"):
		n, _ := strconv.parse_int(ins[1:])
		newRes = res * n
	//starts with / -> res /= n
	case strings.starts_with(ins, "/"):
		n, _ := strconv.parse_int(ins[1:])
		newRes = res / n
	//else just append to number -> res = res * 10 + n
	case:
		n, _ := strconv.parse_int(ins)
		newRes = res * 10 + n
	}
	if newRes > 9999 {
		return res
	}
	return newRes
}
