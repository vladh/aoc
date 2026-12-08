package main

import "core:fmt"
import "core:mem"
import "core:os"
import "core:strings"

main :: proc() {
    data, err := os.read_entire_file("data/04", context.allocator)
    assert(err == nil)
    defer delete(data, context.allocator)

    constraints := make([dynamic]rune, 20, 20)
    defer delete(constraints)

    pattern_len_sum := 0

    str_data := string(data)
    for line in strings.split_lines_iterator(&str_data) {
        for pattern_len in 1..=len(line) {
            mem.zero_slice(constraints[:])
            is_possible := true
            for char, string_idx in line {
                pattern_idx := string_idx % pattern_len
                if char != '?' {
                    if (constraints[pattern_idx] != 0 && constraints[pattern_idx] != char) {
                        is_possible = false
                        break
                    }
                    constraints[pattern_idx] = char
                }
            }
            if (is_possible) {
                fmt.printfln("%2d\t%10s\t%s", pattern_len, line, constraints)
                pattern_len_sum += pattern_len
                break
            }
        }
    }

    fmt.println(pattern_len_sum)
}
