#import "Basic";
#import "cli";
#import "task";
#import "File";


main :: () {
    make_directory_if_it_does_not_exist("./tasks");
    task_load();
    args: = get_command_line_arguments();
    cmd_parse_args(args);
}
