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
            max_offset := n_rows - 1
            for offset in 1..=max_offset {
                max_rotation := n_rows - 1
                for rotation in 0..=max_rotation {
                    x0 := row                    ; y0 := col
                    x1 := row + offset           ; y1 := col          + rotation
                    x2 := row          - rotation; y2 := col + offset
                    x3 := row + offset - rotation; y3 := col + offset + rotation
                    square_found :=
                        get_elem(field, x0, y0) &&
                        get_elem(field, x1, y1) &&
                        get_elem(field, x2, y2) &&
                        get_elem(field, x3, y3)
                    // if (false) {
                    //     fmt.printfln("x %d\ty %d\to %d\tr %d\t= %t", row, col, offset, rotation, square_found);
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
