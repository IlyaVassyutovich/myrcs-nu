# Create a symbolic link on Windows (file or directory is detected automatically).
#
# Argument order is the same as in `ln -s`. The link always stores an absolute target path.
# Requires either Developer Mode or an elevated shell.
@example "Link a file into the current directory" { symlink ~/dotfiles/.gitconfig }
@example "Link a directory under another name" { symlink D:\projects ~/projects }
def symlink [
    target: path  # Existing file or directory to point to
    link?: path   # Link to create, or a directory to create it in (default: current directory)
]: nothing -> string {
    let target_path = $target | path expand --no-symlink
    if not ($target_path | path exists) {
        error make { msg: "Target does not exist", label: { text: $target_path, span: (metadata $target).span } }
    }

    let requested = $link | default "." | path expand --no-symlink
    let link_path = if ($requested | path type) == "dir" {
        $requested | path join ($target_path | path basename)
    } else {
        $requested
    }

    let flags = if ($target_path | path expand | path type) == "dir" { ["/D"] } else { [] }

    # Paths go through delayed expansion, so cmd does not interpret spaces, & or % in them.
    let result = with-env { NU_LINK: $'"($link_path)"', NU_TARGET: $'"($target_path)"' } {
        ^cmd /d /v:on /c mklink ...$flags !NU_LINK! !NU_TARGET! | complete
    }
    if $result.exit_code != 0 {
        error make --unspanned { msg: $"Cannot create ($link_path): ($result.stderr | str trim)" }
    }

    $link_path
}
