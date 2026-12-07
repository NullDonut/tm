#import "Basic";
#import "File";
#import "String";
#import "POSIX";
#import "task";

Heading_Types :: enum {
    TITLE;
    STATUS;
}

Data :: struct {
    title: string;
    status: Task_Status;
}


main :: () {
    fp, ok := file_open("./test.md");
    if (!ok) {
        print("Failed to open file for parsing");
    }
    data := read_entire_file(fp);
    data = trim(data);
    lines := split(data, #char "\n");
    if lines[0] != "---" {
        print("The file doesn't contain the opening level `---` slice.\n");
        return;
    }
    lines = array_view(lines, 1);
    dataa: Data;
    for lines {
        if it == "---" {
            break;
        }
        parse_lines(it, *dataa);
    }
    print("Data: % \n", dataa);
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
            print("Unknown Status [%],defaulting to uncompleted. \n", fields[0]);
        }
    }
    if type == .TITLE {
        s := join(..fields, separator = " ");
        defer free(s);
        dataa.title = s;
    }

}
