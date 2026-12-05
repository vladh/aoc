package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
    field: [256][256]bool
    n_rows: int

    data, err := os.read_entire_file("data/03", context.allocator)
    assert(err == nil)
    defer delete(data, context.allocator)

    str_data := string(data)
    row := 0
    for line in strings.split_lines_iterator(&str_data) {
        for ch, col in line {
            if (ch == '#') {
                field[col][row] = true
            }
        }
        row += 1
    }
    n_rows = row

    n_squares: int

    for row in 0..<n_rows {
        for col in 0..<n_rows {
            max_offset := min(n_rows - row, n_rows - col) - 1
            for offset in 1..=max_offset {
                if (
                    field[row         ][col         ] &&
                    field[row + offset][col         ] &&
                    field[row         ][col + offset] &&
                    field[row + offset][col + offset]
                ) {
                    fmt.printfln("%d, %d (+ %d)", row, col, offset);
                    n_squares += 1;
                }
            }
        }
    }

    fmt.println(n_squares)
}
