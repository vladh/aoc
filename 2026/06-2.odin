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
    corner_ids: [4]int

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

    next_corner_index := 0
    for adj_count, idx in adj_counts {
        if adj_count == 2 {
            assert(next_corner_index < 4)
            corner_ids[next_corner_index] = idx
            next_corner_index += 1
        }
    }
    assert(next_corner_index == 4)

    corner_dists: [4][MAX_N_NODES]int

    for corner_id, idx in corner_ids {
        make_dists(&corner_dists[idx], corner_id, 0, adj_lists, adj_counts)
    }

    side_width := min(
        corner_dists[0][corner_ids[1]],
        corner_dists[0][corner_ids[2]],
        corner_dists[0][corner_ids[3]]
    ) + 1
    dim_bound := side_width - 1

    distal_corner_index: int
    distal_corner_dist := 0
    for corner_index in 1..=3 {
        corner_dist := corner_dists[0][corner_ids[1]]
        if corner_dist > distal_corner_dist {
            distal_corner_index = corner_index
            distal_corner_dist = corner_dist
        }
    }
    fmt.printfln("the distal corner for 0 is %d", distal_corner_index)

    basis_vector_corner_indices: [2]int
    next_basis_vector_index := 0

    for corner_index in 1..=3 {
        if corner_index != distal_corner_index {
            basis_vector_corner_indices[next_basis_vector_index] = corner_index
            next_basis_vector_index += 1
        }
    }

    coords: [MAX_N_NODES][2]int

    year_dists: [MAX_N_NODES]int
    make_dists(&year_dists, 2026, 0, adj_lists, adj_counts)

    point_coords: [4][2]int
    point_coords[1] = {47, 30}
    point_coords[2] = {29, 59}
    point_coords[3] = {56, 35}

    for x in 0..=80 {
        for y in 0..=80 {
            is_point := 0
            for idx in 1..=3 {
                if x == point_coords[idx][0] && y == point_coords[idx][1] {
                    is_point = idx
                }
            }
            found := true
            for point in 1..=3 {
                manhattan_dist := abs(x - (dim_bound - point_coords[point][0])) +
                    abs(y - (dim_bound - point_coords[point][1]))
                if year_dists[point] != manhattan_dist {
                    found = false
                    break
                }
            }
            dist_to_p1 := abs(x - point_coords[1][0]) + abs(y - point_coords[1][1])
            dist_to_p2 := abs(x - point_coords[2][0]) + abs(y - point_coords[2][1])
            dist_to_p3 := abs(x - point_coords[3][0]) + abs(y - point_coords[3][1])
            if found {
                fmt.printfln("(%d, %d)", x, y)
                fmt.print("@")
            } else if is_point > 0 {
                fmt.printf("%d", is_point)
            } else if (
                dist_to_p1 == corner_dists[0][1] &&
                dist_to_p2 == corner_dists[0][2] &&
                dist_to_p3 == corner_dists[0][3]
            ) {
                fmt.print("A")
            } else if (
                dist_to_p1 == corner_dists[1][1] &&
                dist_to_p2 == corner_dists[1][2] &&
                dist_to_p3 == corner_dists[1][3]
            ) {
                fmt.print("D")
            } else if (
                dist_to_p1 == corner_dists[2][1] &&
                dist_to_p2 == corner_dists[2][2] &&
                dist_to_p3 == corner_dists[2][3]
            ) {
                fmt.print("C")
            } else if (
                dist_to_p1 == corner_dists[3][1] &&
                dist_to_p2 == corner_dists[3][2] &&
                dist_to_p3 == corner_dists[3][3]
            ) {
                fmt.print("B")
            } else if (abs(x - point_coords[1][0]) + abs(y - point_coords[1][1])) == year_dists[1] {
                fmt.print("a")
            } else if (abs(x - point_coords[2][0]) + abs(y - point_coords[2][1])) == year_dists[2] {
                fmt.print("b")
            } else if (abs(x - point_coords[3][0]) + abs(y - point_coords[3][1])) == year_dists[3] {
                fmt.print("c")
            } else {
                fmt.print(".")
            }
            fmt.print(" ")
        }
        fmt.println()
    }

    fmt.println("d(2026, 1) =", year_dists[1])
    fmt.println("d(2026, 2) =", year_dists[2])
    fmt.println("d(2026, 3) =", year_dists[3])
    fmt.println("d(c0, 2) =", corner_dists[0][2])
    fmt.println("d(c1, 2) =", corner_dists[1][2])
    fmt.println("d(c2, 2) =", corner_dists[2][2])
    fmt.println("d(c3, 2) =", corner_dists[3][2])
}
