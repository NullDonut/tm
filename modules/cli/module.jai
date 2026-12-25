Args :: #import "Extensions/Args";
#import "Basic";
#import "POSIX";
#import "File";
#import "task";
#import "File_Utilities";

Add :: struct {
    title: [..] string; @positional
}

List :: struct {
    available: bool; @short=a
}

Delete :: struct {
    id: string; @positional
}

Help :: struct {}
Init :: struct {}

Show :: struct {
    id: string; @positional
}

Toggle :: struct {
    id: string; @positional
}

Edit :: struct {
    id: string; @positional
}

Command :: enum {
    ADD;
    LIST;
    SHOW;
    DELETE;
    HELP;
    EDIT;
    TOGGLE;
    INIT;
}

Cli :: struct {
    command: Command; @subcommand
    init: Init; @subcommand
    add: Add; @subcommand
    list: List; @subcommand
    show: Show; @subcommand
    edit: Edit; @subcommand
    delete: Delete; @subcommand
    help: Help; @subcommand
    toggle: Toggle; @subcommand
}

HELP :: Args.Help(Cli).{
    init = Args.Help(Init).{ about = "Init command" },
    add = Args.Help(Add).{ about = "Add a task", title = "title(s) of task to be added" },
    list = Args.Help(List).{ about = "List tasks", available = "List only available task(s)" },
    show = Args.Help(Show).{ about = "Show tasks", id = "ID exact/prefix" },
    delete = Args.Help(Delete).{ about = "Delete tasks", id = "ID exsct/prefix" },
    help = Args.Help(Help).{ about = "Help command" },
    edit = Args.Help(Edit).{ about = "Edit command", id = "ID exact/prefix" },
    toggle = Args.Help(Toggle).{ about = "Toggle the status.", id = "ID exact/prefix" }
}

cli_handler :: () {
    agrv := get_command_line_arguments();
    cli, error := Args.try_parse(Cli, HELP, agrv);
    if !(error.kind == .NONE) {
        if error.kind == .MISSING_COMMAND {
            print("%", Args.help_text(Cli, HELP));
            return;
        }
        if error.kind == .HELP {
            print("%", error.text);
            return;
        }
        Args.report(error);
        exit(2);
    }
    if cli.command == .HELP {
        print("%", Args.help_text(Cli, HELP));
        return;
    }

    // Init Command
    if cli.command == .INIT {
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

    // Tasks Find root
    if !task_find_root() {
        print("[Error] No tasks folder found. Run 'tm init' first.\n");
        exit(1);
    }
    task_load();

    if cli.command == .ADD {
        for cli.add.title {
            id := task_new_id();
            if id.count == 0 {
                print("[Error] Could not generate a unique task id\n");
                exit(1);
            }
            if !task_add(id, it) {
                print("[Error] Could not write task (root='%')\n", TASKS_ROOT);
                exit(1);
            }
        }
    }
    if cli.command == .SHOW {
        cmd_info("%\n", "Show mode");
        id: string = cli.show.id;
        if id == "" {
            print("ERROR: Less arguments given. \n");
            return;
        }
        task_show(id);
    }
    if cli.command == .LIST {
        cmd_info("%\n\n", "List mode");
        task_list(cli.list.available);
    }
    if cli.command == Command.DELETE {
        id: string = cli.delete.id;
        if id == "" {
            print("ERROR: Less arguments given. \n");
            return;
        }
        cmd_info("%\n", "Remove mode");
        task_remove(id);
    }
    if cli.command == Command.EDIT {
        id: string = cli.edit.id;
        if id == "" {
            print("ERROR: Less arguments given. \n");
            return;
        }
        cmd_info("%\n", "Edit mode");
        task_edit(id);
    }
    if cli.command == Command.TOGGLE {
        id: string = cli.toggle.id;
        if id == "" {
            print("ERROR: Less arguments given. \n");
            return;
        }
        cmd_info("% \n", "Toggle mode.");
        task_toggle(id);
    }
}

cmd_info :: (format_string: string, a: ..Any) {
    if CMD_SHOW_INFO {
        frm_str := tprint("[INFO] %", format_string);
        print(frm_str, ..a);
    }
}

CMD_SHOW_INFO :: false;
