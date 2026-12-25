#import "Basic";
#import "File";
#import "String";
#import "POSIX";
#import "task";
#import "Basic";

Heading_Types :: enum {
    TITLE;
    STATUS;
}

Data :: struct {
    title: string;
    status: Task_Status = .TASK_UNCOMPLETED;
    desc_cont: string;
}

main :: () {
    FILENAME: string = "./test.md";
    data, _ := parse_file(FILENAME);
    print("Data : % \n", data);
}

parse_file :: (filename: string) -> Data, int {
    fp, ok := file_open(filename);
    if (!ok) {
        print("Failed to open file for parsing");
    }
    data, read_ok := read_entire_file(fp);
    if !read_ok {
        print("ERROR: Could read the file [%s]\n", filename);
        return .{}, 0;
    }
    data = trim(data);
    lines := split(data, #char "\n");
    if lines[0] != "---" {
        print("The file {%} doesn't contain the opening level `---` slice.\n", filename);
        print("The current first line is : {%}\n", lines[0]);
        return .{}, 0;
    }
    lines = array_view(lines, 1);
    dataa: Data;
    data_idx: s64 = -1;
    for lines {
        if it == "---" {
            data_idx = it_index + 1;
            break;
        }
        parse_lines(it, *dataa);
    }
    if data_idx == -1 {
        print("ERROR: Missing closing --- in %\n", filename);
        return .{}, 0;
    }
    content: string;
    for data_idx..lines.count - 1 {
        content = tprint("%%\n", content, lines[it]);
    }
    dataa.desc_cont = content;
    return dataa, 1;
}

parse_lines :: (s: string, dataa: *Data) {
    data, ok := parse_token(*s, delimiters = ":");
    type: Heading_Types;
    data = trim(data);
    if compare_nocase(data, "title") == 0 {
        type = .TITLE;
    } else if compare_nocase(data, "status") == 0 {
        type = .STATUS;
    } else {
        print("Unknown Tag: [%] \n", data);
        return;
    }

    fields: [..] string;
    defer array_reset(*fields);

    while ok {
        data, ok = parse_token(*s, delimiters = ":");
        if data == ":" {
            continue;
        }
        if data == "" {
            break;
        }
        array_add(*fields, trim(data));
    }
    if type == .STATUS {
        if fields.count != 1 {
            print("[STATUS] field can only have one word. [Completed/Uncompleted] \n");
            return;
        }
        if compare_nocase(fields[0], "completed") == 0 {
            dataa.status = .TASK_COMPLETED;
        } else if compare_nocase(fields[0], "uncompleted") == 0 {
            dataa.status = .TASK_UNCOMPLETED;
        } else {
            print("Unknown Status: [%], defaulting to uncompleted. \n", fields[0]);
        }
    }
    if type == .TITLE {
        s := join(..fields, separator = " ");
        defer free(s);
        dataa.title = s;
    }
}
