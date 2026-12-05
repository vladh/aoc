package main

import "core:fmt"
import "core:os"
import "core:strings"

FIELD_SIZE :: 150;

get_elem :: proc(field: [FIELD_SIZE][FIELD_SIZE]bool, x: int, y: int) -> bool {
    return x >= 0 && x < FIELD_SIZE && y >= 0 && y < FIELD_SIZE && field[x][y];
}

main :: proc() {
    field: [FIELD_SIZE][FIELD_SIZE]bool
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
            max_offset := n_rows - 1
            for offset in 1..=max_offset {
                max_rotation := n_rows - 1
                for rotation in 0..=max_rotation {
                    x1 := x0 + offset           ; y1 := y0          + rotation
                    x2 := x0          - rotation; y2 := y0 + offset
                    x3 := x0 + offset - rotation; y3 := y0 + offset + rotation
                    square_found :=
                        get_elem(field, x1, y1) &&
                        get_elem(field, x2, y2) &&
                        get_elem(field, x3, y3)
                    // if (false) {
                    //     fmt.printfln("x %d\ty %d\to %d\tr %d\t= %t", x0, y0, offset, rotation, square_found);
                    //     fmt.printf("%2d,%2d,%t\t", x0, y0, get_elem(field, x0, y0));
                    //     fmt.printf("%2d,%2d,%t\t", x1, y1, get_elem(field, x1, y1));
                    //     fmt.printf("%2d,%2d,%t\t", x2, y2, get_elem(field, x2, y2));
                    //     fmt.printf("%2d,%2d,%t\t", x3, y3, get_elem(field, x3, y3));
                    //     fmt.println();
                    //     fmt.println();
                    // }
                    if (square_found) {
                        n_squares += 1;
                    }
                }
            }
        }
    }

    fmt.println(n_squares)
}
