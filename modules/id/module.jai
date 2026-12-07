#import "Extensions/Time";
#import "Basic";
#import "POSIX";
Posix :: #import "POSIX";
#import "Random";
#import "Extensions/Io";

// Time function could be used later on

// #scope_export id_generator :: () -> string {
//     instant, error := timestamp_now();
//     assert(error.kind == .NONE);
//     a := seconds_to_apollo(instant.seconds);
//     ct := to_calendar(a);
//
//     return sprint("%_%_%_%", ct.year, ct.month_starting_at_0, ct.day_of_month_starting_at_0, instant.nanoseconds);
// }

#scope_export directory_parsing :: (path: string) -> [] string {
    sarr: [..] string;

    pdir: *DIR = opendir(to_c_string(path));
    if (!pdir) {
        print("[Error] Task folder not found in current project root.\n");
        exit(1);
    }
    while true {
        entry := readdir(pdir);
        if !entry break;
        s: string = to_string(entry.d_name.data);
        if s == "." || s == ".." continue;
        array_add(*sarr, copy_string(s));
    }
    closedir(pdir);
    return sarr;
}

id_seeded := false;

#scope_export hex_gen :: (count: int) -> string {
    // arr: [..] u8;
    // defer array_free(arr);
    // r: Random_State;
    // instant, error := timestamp_now();
    // assert(error.kind == .NONE);
    // random_seed(*r, xx instant.nanoseconds);
    // for 1..count {
    //     w: u8 = xx random_get_within_range(*r, 1, 36);
    //     if w <= 10 {
    //         w += 47;
    //     } else {
    //         w += 86;
    //     }
    //     array_add(*arr, w);
    // }
    // return to_string(arr);
    if !id_seeded {
        instant, error := timestamp_now();
        assert(error.kind == .NONE);
        random_seed(xx instant.nanoseconds);
        id_seeded = true;
    }
    charset :: "0123456789abcdefghijklmnopqrstuvwxyz";
    result := alloc_string(count);
    for 0..count - 1 {
        result[it] = charset[random_get() % charset.count];
    }
    return result;
}

// Custom Read line
#scope_export cus_read_line :: (buffer: [] u8) -> string, bool {
    n := Posix.read(0, buffer.data, cast(u64) buffer.count);
    if n <= 0 {
        return "", false;
    }

    line: string;
    line.data = buffer.data;
    line.count = n;
    if line[line.count - 1] == #char "\n" line.count -= 1;
    return line, true;


}
