#import "File";
#import "Basic";
#import "id";
#import "cli";
#import "String";
#import "File_Utilities";
#import "Print_Color";
#import "parser";

// Structs and Enums
Task_Status :: enum {
    TASK_COMPLETED;
    TASK_UNCOMPLETED;
}

Task :: struct {
    id: string;
    content: string;
    status: Task_Status;
}

task_array: [..] Task;

Find_Status :: enum {
    AMBIGUOS;
    FOUND;
    NOT_FOUND;
}

Find_Result :: struct {
    status: Find_Status = .NOT_FOUND;
    idx: s64 = -1;
    idx_possibles: [..] s64;
    common_chars_count: int;
}

TASKS_ROOT: string;

task_find_root :: () -> bool {
    prefix := "";
    for 0..31 { //30 retries to find is a arbitary num :0
        candidate := tprint("%tasks", prefix);
        if is_directory(candidate) {
            TASKS_ROOT = copy_string(candidate);
            return true;
        }
        prefix = tprint("%../", prefix);
    }
    return false;
}

task_new_id :: () -> string {
    for 1..100 { //100 retries again arbitary wil define it in future
        id := hex_gen(6);
        if !is_directory(tprint("%/%", TASKS_ROOT, id)) return id;
        free(id);
    }
    return "";
}

task_edit :: (id: string) {
    ft: Find_Result = task_find(id);
    if (ft.status == .FOUND) {
        ele: Task = task_array[ft.idx];
        id := ele.id;
        // print("% \n", filePath);
        // editor := "nvim";
        // env := c_getenv("EDITOR");
        // if env == null {
        //     editor = to_string(env);
        // }
        // print("% \n", to_string(env));
        // command := tprint("% %", editor, filePath);
        // status := system(temp_c_string(command));
        // print("Editor Status: %", status);

        buffer: [256] u8;
        print("Enter the new update.\n\n");
        print("> ");
        buf, ok := cus_read_line(buffer);
        if !ok {
            return;
        }
        cmd_info("New Info: % \n", buf);
        print("\n");

        // Change stuff
        if !buf return; // Empty input nothing to change
        path := tprint("%/%/main.md", TASKS_ROOT, id);
        data, parsed := parse_file(path);
        if !parsed {
            print("ERROR: Unable to parse/edit the file[%s].\n", path);
        }
        task_remove(id, false);
        task_add(id, buf, data.status, data.desc_cont);

    } else if (ft.status == .AMBIGUOS) {
        print("Multiple elements found from the prefix.\n");
        for ft.idx_possibles {
            task_individual_list(it, ft.common_chars_count);
        }
        print("Please use more accurate prefix\n");
    } else {
        print("Not found\n");
    }
}

task_add :: (id: string, title: string, status: Task_Status = Task_Status.TASK_UNCOMPLETED, desc: string = "") -> bool {
    folder := tprint("%/%", TASKS_ROOT, id);
    if !make_directory_if_it_does_not_exist(folder) return false;
    main_file := tprint("%/main.md", folder);
    status_string := task_status_to_string(status); // String to add
    content: string;
    if desc == "" {
        content = tprint("---\nTITLE: %\nSTATUS: %\n---\nAdd stuff here\n", title, status_string);
    } else {
        content = tprint("---\nTITLE: %\nSTATUS: %\n---\n%", title, status_string, desc);
    }
    if !write_entire_file(main_file, content) return false;
    array_add(*task_array, Task.{ id, title, status });
    print("%\n", main_file);
    return true;
}

task_find :: (input_id: string) -> Find_Result {
    ft: Find_Result;
    if input_id.count == 0 return ft;
    for task_array {
        if begins_with(it.id, input_id) {
            array_add(*ft.idx_possibles, it_index);
        }
    }
    if (ft.idx_possibles.count == 1) {
        ft.idx = ft.idx_possibles[0];
        ft.status = .FOUND;
        ft.common_chars_count = -1;
    } else if (ft.idx_possibles.count > 1) {
        ft.idx = -1;
        ft.status = .AMBIGUOS;
        ft.common_chars_count = input_id.count;
    } else {
        ft.idx = -1;
        ft.status = .NOT_FOUND;
        ft.common_chars_count = 0;
    }

    return ft;
}

task_show :: (s: string) {
    ft: Find_Result = task_find(s);
    if (ft.status == .FOUND) {
        ele: Task = task_array[ft.idx];
        file_path := tprint("%/%/main.md", TASKS_ROOT, ele.id);
        data, _ := parse_file(file_path);
        print("Task: %\n", data.title);
        print("ID: %\n", ele.id);
        print("Status: %\n", data.status);
        print("FilePath: %\n", file_path);
        print("---\n");
        print("%\n", data.desc_cont);
    } else if (ft.status == .AMBIGUOS) {
        print("Multiple elements found from the prefix.\n");
        for ft.idx_possibles {
            task_individual_list(it, ft.common_chars_count);
        }
        print("Please use more accurate prefix\n");
    } else {
        print("Not found\n");
    }
}

task_toggle :: (s: string) {
    ft: Find_Result = task_find(s);
    if (ft.status == .FOUND) {
        id := task_array[ft.idx].id;
        path := tprint("%/%/main.md", TASKS_ROOT, id);
        data, ok := parse_file(path);
        if !ok {
            print("ERROR: Unable to toggle/edit the file[%s].\n", path);
            exit(1);
        }
        task_remove(id, show_logs = false);
        new_status: Task_Status = ifx data.status == .TASK_UNCOMPLETED then .TASK_COMPLETED else .TASK_UNCOMPLETED;
        task_add(id, task_array[ft.idx].content, new_status, data.desc_cont);
        print("[");
        print_color("%", id, color = .GREEN);
        print("] % -> % \n", task_status_to_string(data.status), task_status_to_string(new_status));
    }
}

task_remove :: (s: string, show_logs: bool = true) {
    ft: Find_Result = task_find(s);
    if (ft.status == .FOUND) {
        id := task_array[ft.idx].id;
        folder_name := tprint("%/%", TASKS_ROOT, id);
        if !delete_directory_tree(folder_name) {
            print("[ERROR] Could not delete %\n", folder_name);
            exit(1);
        }
        if (show_logs) {
            print("Successfully deleted item with id: % \n", id);
        }
    } else if (ft.status == .AMBIGUOS) {
        print("Multiple elements found from the prefix.\n");
        for ft.idx_possibles {
            task_individual_list(it, ft.common_chars_count);
        }
        print("Please use more accurate prefix\n");
    } else {
        print("Not found\n");
    }
}

task_list :: (available_only := false) {
    count := task_array.count;
    ele_count := 0;
    for 0..count - 1 {
        if available_only && task_array[it].status == .TASK_COMPLETED continue;
        task_individual_list(it, task_array[it].id.count);
        ele_count += 1;
    }
    if (ele_count == 0) {
        print("No tasks found.\n");
        return;
    }
}

task_individual_list :: (it: int, color_count: int) {
    ele: Task;
    ele = task_array[it];
    SPACES := 10;
    SPACES -= ele.id.count;
    print("[");
    cc := min(color_count, ele.id.count);
    coloured_slice: string = slice(ele.id, 0, cc);
    uncoloured_slice: string = slice(ele.id, cc, ele.id.count - cc);
    print_color("%", coloured_slice, color = .GREEN, style = .BOLD);
    print("%", uncoloured_slice);
    print("]");
    print(" [%]", task_status_to_string(ele.status));
    for 0..SPACES - 1 {
        print(" ");
    }
    print("%\n", ele.content); // Will be implemented in future

}

task_status_to_string :: (status: Task_Status) -> string {
    if status == .TASK_COMPLETED {
        return "Completed";
    } else {
        return "Uncompleted";
    }
}

task_string_to_status :: (s: string) -> Task_Status {
    if s == "Completed" {
        return .TASK_COMPLETED;
    } else {
        return .TASK_UNCOMPLETED;
    }
}


task_load :: () {
    dirs_in_save := directory_parsing(TASKS_ROOT);
    cmd_info("Tasks list: %\n", dirs_in_save);
    for dirs_in_save {
        main_file_name := tprint("%/%/main.md", TASKS_ROOT, it);
        if !file_exists(main_file_name) continue;
        data, ok := parse_file(main_file_name);
        if !ok {
            print("[WARN] Could not read %\n", main_file_name);
            continue;
        }
        array_add(*task_array, Task.{ it, data.title, data.status });
    }
    cmd_info("Loaded tasks folders successfully.\n");
}
