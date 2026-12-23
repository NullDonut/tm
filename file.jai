#import "File";
#import "File_Utilities";
#import "Basic";

top := file_list("./tasks", recursive = true, follow_directory_symlinks = false);

main :: () {
    print("File List: % \n", top);
}
