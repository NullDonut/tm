Args :: #import "Extensions/Args";
#import "Basic";

Add :: struct {
    title: [..] string; @positional
}

List :: struct {}

Delete :: struct {
    id: string; @positional
}

Show :: struct {
    id: string; @positional
}

Command :: enum {
    ADD;
    LIST;
    SHOW;
    DELETE;
}

Cli :: struct {
    command: Command; @subcommand
    add: Add; @subcommand
    list: List; @subcommand
    show: Show; @subcommand
    delete: Delete; @subcommand
}

HELP :: Args.Help(Cli).{
    add = Args.Help(Add).{ about = "Add a task", title = "titles of task" },
    list = Args.Help(List).{ about = "List tasks" },
    show = Args.Help(Show).{ about = "Show tasks", id = "ID" },
    delete = Args.Help(Delete).{ about = "Delete tasks", id = "ID" },
}

main :: () {
    cli, set := Args.parse(Cli, HELP);
    if cli.add.title {
        print("Add command\n");
        print("%\n", cli.add.title);
    }
}
