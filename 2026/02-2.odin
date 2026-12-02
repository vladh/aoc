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

    counts := make(map[rune]int)

    barrier := 0

    for ch in strings.trim_space(string(data)) {
        if (counts[ch] > 0 || ch == 'r') {
            pos += 6;
        }
        counts[ch] += 1;
    }

    for candidate in "vbgyo" {
        if (counts[candidate] > 0) {
            pos += 5 - barrier;
            barrier = 0
        } else {
            barrier += 1;
        }
    }

    fmt.printfln("%d", pos);
}
