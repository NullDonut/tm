#import "Basic";
#import "task";
#import "File";
#import "File_Utilities";


CMD_SHOW_INFO :: false;

// Functions declartions and implementations
#scope_file cmd_help :: (code: s32 = 0) {
    print("tm-Task manager\t\tv0.0.2\n\n");
    print("Usage:\n");
    print("    tm init\n");
    print("    tm add task1 task2 task3\n");
    print("    tm remove <id>\n");
    print("    tm show <id>\n");
    print("    tm list\n");
    print("    tm edit <id>\n");
    exit(code);
}

#scope_export cmd_info :: (format_string: string, a: ..Any) {
    if CMD_SHOW_INFO {
        frm_str := tprint("[INFO] %", format_string);
        print(frm_str, ..a);
    }
}

#scope_export cmd_parse_args :: (args: [] string) {
    if args.count <= 1 {
        cmd_help();
    }
    mcf := args[1]; //main_command_flag
    if mcf == "init" {
        cmd_init();
        return;
    }
    if mcf == "help" || mcf == "-h" || mcf == "--help" {
        cmd_help();
    }

    if mcf == "add" || mcf == "list" || mcf == "show" || mcf == "remove" || mcf == "edit" {
        if !task_find_root() {
            print("[Error] No tasks folder found. Run 'tm init' first.\n");
            exit(1);
        }
        task_load();
        if mcf == "add" {
            cmd_add(args);
        } else if mcf == "list" {
            cmd_list();
        } else if mcf == "show" {
            cmd_show(args);
        } else if mcf == "remove" {
            cmd_remove(args);
        } else if mcf == "edit" {
            cmd_edit(args);
        }
        return;
    }
    print("[Error] Unknown command: %\n", mcf);
    cmd_help(1);
}

#scope_file cmd_init :: () {
    if is_directory("tasks") {
        print("Already initialized: ./tasks\n");
        return;
    }
    if !make_directory_if_it_does_not_exist("tasks") {
        print("[ERROR] Could not create ./tasks\n");
        exit(1);
    }
    cmd_info("%\n\n", "Init mode");
    print("Initialized empty task folder in ./tasks \n");
    print("\n");
}

#scope_file cmd_add :: (args: [] string) {
    if (args.count < 3) {
        print("[ERROR] Insufficient arguments\n");
        exit(1);
    }
    cmd_info("%\n\n", "Add mode");
    for 2..args.count - 1 {
        print("Adding task: %\n", args[it]);
        id := task_new_id();
        if id.count == 0 {
            print("[Error] Could not generate a unique task id\n");
            exit(1);
        }
        if !task_add(id, args[it]) {
            print("[Error] Could not write task (root='%')\n", TASKS_ROOT);
            exit(1);
        }
    }
}

#scope_file cmd_show :: (args: [] string) {
    if args.count < 3 {
        print("[ERROR] Insufficient arguments\n");
        return;
    }
    cmd_info("%\n", "Show mode");
    id: string = args[2];
    task_show(id);
}

#scope_file cmd_edit :: (args: [] string) {
    if args.count < 3 {
        print("[ERROR] Insufficient arguments\n");
        return;
    }
    cmd_info("%\n", "Edit mode");
    id: string = args[2];
    task_edit(id);
}

#scope_file cmd_remove :: (args: [] string) {
    if args.count < 3 {
        print("[ERROR] Insufficient arguments\n");
        return;
    }
    cmd_info("%\n", "Remove mode");
    id: string = args[2];
    task_remove(id);
}

#scope_file cmd_list :: () {
    cmd_info("%\n\n", "List mode");
    task_list();
}
