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
    print("% \n", lines);
    if lines[0] != "---" {
        print("The file doesn't contain the opening level `---` slice.\n");
        return;
    }
    lines = array_view(lines, 1);
    for lines {
        if it == "---" {
            print("Parsing finished break. \n");
            break;
        }
        parse_lines(it);
    }
}

parse_lines :: (s: string) {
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

    print("Parsed [%] \n", data);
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
    print("Fields: % \n", fields);
    dataa: Data;
    if type == .STATUS {
        if fields.count != 1 {
            print("[STATUS] field can only have one word. [Completed/Uncompleted] \n");
            return;
        }
        if compare_nocase(fields[0], "completed") == 0 {
            print("Completed.\n");
            dataa.status = .TASK_COMPLETED;
        } else if compare_nocase(fields[0], "uncompleted") == 0 {
            dataa.status = .TASK_UNCOMPLETED;
            print("Uncompleted.\n");
        } else {
            print("Unknown Status [%],defaulting to uncompleted. \n", fields[0]);
        }


    }
}
