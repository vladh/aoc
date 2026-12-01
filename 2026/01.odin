package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Container :: struct {
    label: int,
    freq: int,
}

compare_containers :: proc(a, b: Container) -> bool {
    return a.freq < b.freq
}

main :: proc() {
    data, err := os.read_entire_file("data/01", context.allocator)
    assert(err == nil)
    defer delete(data, context.allocator)

    freq_map := make(map[string]int)
    defer delete(freq_map)

    str_data := string(data)
    for line in strings.split_lines_iterator(&str_data) {
        freq_map[line] += 1
    }

    containers: [dynamic]Container
    for str_label, freq in freq_map {
        label, ok := strconv.parse_int(str_label, 10)
        assert(ok)
        append(&containers, Container {
            label = label,
            freq = freq,
        })
    }

    slice.sort_by(containers[:], compare_containers)

    for container in containers {
        fmt.printfln("label %d\tfreq %d", container.label, container.freq)
    }

    part1_result :=
        containers[len(containers) - 1].label *
        containers[len(containers) - 2].label *
        containers[len(containers) - 3].label

    part2_result :=
        containers[0].label *
        containers[1].label *
        containers[2].label

    fmt.printfln("Part 1\t%d", part1_result)
    fmt.printfln("Part 2\t%d", part2_result)
}
