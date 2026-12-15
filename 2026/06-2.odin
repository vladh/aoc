package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

MAX_N_NODES :: 2048;

make_dists :: proc(
    dists: ^[MAX_N_NODES]int,
    node: int,
    current_dist: int,
    adj_lists: [MAX_N_NODES][4]int,
    adj_counts: [MAX_N_NODES]int
) {
    for idx in 0..<adj_counts[node] {
        neighbor := adj_lists[node][idx]
        if dists[neighbor] == 0 || current_dist + 1 < dists[neighbor] {
            dists[neighbor] = current_dist + 1
            make_dists(dists, neighbor, current_dist + 1, adj_lists, adj_counts)
        }
    }
}

main :: proc() {
    data, err := os.read_entire_file("data/06", context.allocator)
    assert(err == nil)
    defer delete(data, context.allocator)

    adj_lists: [MAX_N_NODES][4]int
    adj_counts: [MAX_N_NODES]int
    corners: [4]int

    str_data := string(data)
    for line in strings.split_lines_iterator(&str_data) {
        parts, _ := strings.split(line, "-")
        lhs, lhs_strconv_ok := strconv.parse_int(parts[0], 10)
        assert(lhs_strconv_ok)
        for rhs_str, idx in strings.split(parts[1], ",") {
            rhs, rhs_strconv_ok := strconv.parse_int(rhs_str, 10)
            assert(rhs_strconv_ok)
            adj_lists[lhs][adj_counts[lhs]] = rhs
            adj_counts[lhs] += 1
            adj_lists[rhs][adj_counts[rhs]] = lhs
            adj_counts[rhs] += 1
        }
    }

    idx_next_corner := 0
    for adj_count, idx in adj_counts {
        if adj_count == 2 {
            assert(idx_next_corner < 4)
            corners[idx_next_corner] = idx
            idx_next_corner += 1
        }
    }
    assert(idx_next_corner == 4)

    corner_dists: [4][MAX_N_NODES]int

    for corner, idx in corners {
        make_dists(&corner_dists[idx], corner, 0, adj_lists, adj_counts)
    }

    side_width := min(
        corner_dists[0][corners[1]],
        corner_dists[0][corners[2]],
        corner_dists[0][corners[3]]
    ) + 1
    dim_bound := side_width - 1

    year_dists: [MAX_N_NODES]int
    make_dists(&year_dists, 2026, 0, adj_lists, adj_counts)

    coords: [4][2]int
    coords[1] = {47, 30}
    coords[2] = {29, 59}
    coords[3] = {56, 35}

    for point in 1..=3 {
        for corner, idx_corner in corners {
            manhattan := abs(dim_bound - coords[point][0]) + abs(dim_bound - coords[point][1])
            fmt.printfln("corner %d -> point %d = dist %d manhattan %d",
                corner, point, corner_dists[idx_corner][point], manhattan)
        }
    }

    // for x in 0..=80 {
    //     for y in 0..=80 {
    //         printed := false
    //         for idx in 1..=3 {
    //             if x == coords[idx][0] && y == coords[idx][1] {
    //                 fmt.print("X")
    //                 printed = true
    //             }
    //         }
    //         found := true
    //         for node in 1..=3 {
    //             manhattan_dist := abs(x - coords[node][0]) + abs(y - coords[node][1])
    //             if year_dists[node] != manhattan_dist {
    //                 found = false
    //                 break
    //             }
    //         }
    //         if found {
    //             fmt.print("@")
    //             // fmt.printfln("(%d, %d)", x, y)
    //         }
    //         if !printed {
    //             fmt.print(".")
    //         }
    //     }
    //     fmt.println()
    // }
    //
    // fmt.println("d(2026, 1) =", year_dists[1])
    // fmt.println("d(2026, 2) =", year_dists[2])
    // fmt.println("d(2026, 3) =", year_dists[3])
}
