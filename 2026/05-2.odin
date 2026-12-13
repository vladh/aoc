package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

InstAppend :: struct {
    num: u64,
}

InstMul :: struct {
    num: u64,
}

InstDiv :: struct {
    num: u64,
}

InstReplace :: struct {
    from: string,
    to: string,
}

InstOct :: struct {}

InstBksp :: struct {}

Inst :: union { InstAppend, InstMul, InstDiv, InstReplace, InstOct, InstBksp }

make_inst :: proc(raw_source: string) -> Inst {
    source := strings.trim(raw_source, "[]\n")

    if len(source) == 1 {
        num, strconv_ok := strconv.parse_u64(source, 10)
        assert(strconv_ok)
        return InstAppend { num = num }
    } else if strings.starts_with(source, "*") {
        num_source, substr_ok := strings.substring_from(source, 1)
        assert(substr_ok)
        num, strconv_ok := strconv.parse_u64(num_source, 10)
        assert(strconv_ok)
        return InstMul { num = num }
    } else if strings.starts_with(source, "/") {
        num_source, substr_ok := strings.substring_from(source, 1)
        assert(substr_ok)
        num, strconv_ok := strconv.parse_u64(num_source, 10)
        assert(strconv_ok)
        return InstDiv { num = num }
    } else if strings.contains(source, "->") {
        parts := strings.split(source, "->")
        return InstReplace { from = parts[0], to = parts[1] }
    } else if strings.contains(source, "oct") {
        return InstOct {}
    } else if strings.contains(source, "bksp") {
        return InstBksp {}
    }
    fmt.eprintln(raw_source)
    panic("encountered unknown source")
}

apply_inst :: proc(result: u64, inst: Inst) -> u64 {
    switch concrete_inst in inst {
    case InstAppend:
        return result * 10 + concrete_inst.num
    case InstMul:
        return result * concrete_inst.num
    case InstDiv:
        return result / concrete_inst.num
    case InstReplace:
        builder := strings.builder_make()
        defer strings.builder_destroy(&builder)
        fmt.sbprintf(&builder, "%d", result)
        result_str := strings.to_string(builder)
        new_result_str, _ := strings.replace_all(result_str, concrete_inst.from, concrete_inst.to)
        new_result, strconv_ok := strconv.parse_u64(new_result_str, 10)
        assert(strconv_ok)
        return new_result
    case InstOct:
        builder := strings.builder_make()
        defer strings.builder_destroy(&builder)
        fmt.sbprintf(&builder, "%o", result)
        new_result_str := strings.to_string(builder)
        new_result, strconv_ok := strconv.parse_u64(new_result_str, 10)
        assert(strconv_ok)
        return new_result
    case InstBksp:
        return result / 10
    }
    return result
}

enumerate :: proc(result: u64, steps_left: int, instset: [dynamic]Inst, result_map: ^map[u64]bool) {
    if result in result_map {
        return
    }
    result_map[result] = true
    for inst in instset {
        new_result := apply_inst(result, inst)
        if new_result > 9999 {
            continue
        }
        enumerate(new_result, steps_left - 1, instset, result_map)
    }
}

main :: proc() {
    data, err := os.read_entire_file("data/05", context.allocator)
    assert(err == nil)
    defer delete(data, context.allocator)

    instset := make([dynamic]Inst)
    defer delete(instset)

    for source in strings.split(string(data), " ") {
        append(&instset, make_inst(source))
    }

    result_map := make(map[u64]bool)
    defer delete(result_map)

    enumerate(0, 50, instset, &result_map)

    distinct_result_sum: u64
    for result, _ in result_map {
        distinct_result_sum += result
    }
    fmt.println(distinct_result_sum)
}
