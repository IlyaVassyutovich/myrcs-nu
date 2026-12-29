# Nushell Config File
#
# version = "0.92.2"


$env.config = {
    show_banner: false

    history: {
        file_format: "sqlite"
    }

    completions: {
        case_sensitive: false # set to true to enable case-sensitive completions
        quick: true    # set this to false to prevent auto-selecting completions when only one remains
        partial: true    # set this to false to prevent partial filling of the prompt
        algorithm: "prefix"    # prefix or fuzzy
        external: {
            enable: true # set to false to prevent nushell looking into $env.PATH to find more suggestions, `false` recommended for WSL users as this look up may be very slow
            max_results: 100 # setting it lower can improve completion performance at the cost of omitting some options
            completer: null # check 'carapace_completer' above as an example
        }
        use_ls_colors: true # set this to true to enable file/path/directory completions using LS_COLORS
    }

    # Per-plugin configuration. See https://www.nushell.sh/contributor-book/plugins.html#configuration.
    plugins: {}

    abbreviations: {
        ll: "ls -l",
        g: "git",
        s: "ssh",
        c: "claude",
        mk: "minikube",
        d: "docker"
    }
}

const configDir: string = $nu.config-path | path dirname

source ($configDir | path join "config.keybindings.nu")

source ($configDir | path join "zoxide.nu")

source ($configDir | path join "nu_scripts" "custom-completions" "git" "git-completions.nu")

source ($configDir | path join "addins.dotnet.nu")
source ($configDir | path join "addins.git.nu")
source ($configDir | path join "addins.ivlink.nu")
source ($configDir | path join "addins.symlink.nu")

oh-my-posh init --config ($configDir | path join "oh-my-posh.config.json") nu

use nu_scripts/custom-completions/scoop/scoop-completions.nu *

# This is not working D:
# $nu.config-path | path dirname | ls $in | insert "filename" { |row| $row.name | path basename } | where filename =~ `^addins\..+\.nu$` | each { source $in.name }
