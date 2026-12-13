package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

InstAppend :: struct {
    str: string,
}

InstMul :: struct {
    num: int,
}

InstDiv :: struct {
    num: int,
}

InstReplace :: struct {
    from: string,
    to: string,
}

InstOct :: struct {}

InstBksp :: struct {}

Inst :: union { InstAppend, InstMul, InstDiv, InstReplace, InstOct, InstBksp }

make_inst :: proc(raw_source: string) -> Inst {
    source := strings.trim(raw_source, "[]")

    if (len(source) == 1) {
        return InstAppend { str = source }
    } else if (strings.starts_with(source, "*")) {
        num_source, substr_ok := strings.substring_from(source, 1)
        assert(substr_ok)
        num, strconv_ok := strconv.parse_int(num_source, 10)
        assert(strconv_ok)
        return InstMul { num = num }
    } else if (strings.starts_with(source, "/")) {
        num_source, substr_ok := strings.substring_from(source, 1)
        assert(substr_ok)
        num, strconv_ok := strconv.parse_int(num_source, 10)
        assert(strconv_ok)
        return InstDiv { num = num }
    } else if (strings.contains(source, "->")) {
        parts := strings.split(source, "->")
        return InstReplace { from = parts[0], to = parts[1] }
    } else if (strings.contains(source, "oct")) {
        return InstOct {}
    } else if (strings.contains(source, "bksp")) {
        return InstBksp {}
    } else {
        fmt.eprintln(raw_source)
        panic("encountered unknown source")
    }
    fmt.println(source)
    return InstMul {
        num = 50,
    }
}

main :: proc() {
    data, err := os.read_entire_file("data/05-test01", context.allocator)
    assert(err == nil)
    defer delete(data, context.allocator)

    insts := make([dynamic]Inst)
    defer delete(insts)

    for source in strings.split(string(data), " ") {
        append(&insts, make_inst(source))
    }

    fmt.println(insts)
}
