#import "Basic";
#import "cli";


main :: () {
    args: = get_command_line_arguments();
    cmd_parse_args(args);
}
