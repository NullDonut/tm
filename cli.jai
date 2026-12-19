Args :: #import "Extensions/Args";
#import "Basic";
#import "POSIX";

Add :: struct {
    title: [..] string; @positional
}

List :: struct {}

Delete :: struct {
    id: string; @positional
}

Help :: struct {}
Init :: struct {}

Show :: struct {
    id: string; @positional
}

Command :: enum {
    ADD;
    LIST;
    SHOW;
    DELETE;
    HELP;
    INIT;
}

Cli :: struct {
    command: Command; @subcommand
    init: Init; @subcommand
    add: Add; @subcommand
    list: List; @subcommand
    show: Show; @subcommand
    delete: Delete; @subcommand
    help: Help; @subcommand
}

HELP :: Args.Help(Cli).{
    init = Args.Help(Init).{ about = "Init command" },
    add = Args.Help(Add).{ about = "Add a task", title = "titles of task" },
    list = Args.Help(List).{ about = "List tasks" },
    show = Args.Help(Show).{ about = "Show tasks", id = "ID" },
    delete = Args.Help(Delete).{ about = "Delete tasks", id = "ID" },
    help = Args.Help(Help).{ about = "Help command" },
}

main :: () {
    agrv := get_command_line_arguments();
    cli, error, set := Args.try_parse(Cli, HELP, agrv);
    if !(error.kind == .NONE) {
        if error.kind == .MISSING_COMMAND {
            print("%", Args.help_text(Cli, HELP));
            return;
        }
        Args.report(error);
        return;
    }
    cli, set = Args.parse(Cli, HELP);
    if cli.command == .HELP {
        print("%", Args.help_text(Cli, HELP));
        return;
    }
    if cli.add.title {
        print("Add command\n");
        print("%\n", cli.add.title);
    }
}
