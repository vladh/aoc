#+feature dynamic-literals

package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
    data, err := os.read_entire_file("data/02", context.allocator)
    assert(err == nil)
    defer delete(data, context.allocator)

    pos := 0

    dist := map[rune]int{
        'r' = 0,
        'o' = 1,
        'y' = 2,
        'g' = 3,
        'b' = 4,
        'v' = 5,
    }

    for ch in strings.trim_space(string(data)) {
        diff := ((6 - (pos % 6)) + dist[ch]) % 6
        if (diff == 0) { diff = 6 }
        pos += diff;
    }

    fmt.printfln("%d", pos);
}
