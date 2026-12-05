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
    y := 0
    for line in strings.split_lines_iterator(&str_data) {
        for ch, x in line {
            if (ch == '#') {
                field[x][y] = true
            }
        }
        y += 1
    }
    n_rows = y

    n_squares: int

    for y0 in 0..<n_rows {
        for x0 in 0..<n_rows {
            if (!field[x0][y0]) {
                continue;
            }
            max_offset := min(n_rows - y0, n_rows - x0) - 1
            for offset in 1..=max_offset {
                if (
                    field[x0         ][y0         ] &&
                    field[x0 + offset][y0         ] &&
                    field[x0         ][y0 + offset] &&
                    field[x0 + offset][y0 + offset]
                ) {
                    fmt.printfln("%d, %d (+ %d)", x0, y0, offset);
                    n_squares += 1;
                }
            }
        }
    }

    fmt.println(n_squares)
}
