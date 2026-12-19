function _fish_abbreviate_binary_from_homebrew
    argparse --strict-longopts homebrew-name= lgarron -- $argv

    set -l ABBREVIATION $argv[1]
    set -l EXECUTABLE $argv[2]
    set -l HOMEBREW_NAME $argv[2]
    if set -ql _flag_lgarron
        set HOMEBREW_NAME lgarron/lgarron/$argv[2]
    end
    if set -ql _flag_homebrew_name
        set HOMEBREW_NAME $_flag_homebrew_name
    end

    _fish_abbreviate_binary $ABBREVIATION $EXECUTABLE
    abbr_anysubcommand_arg brew $ABBREVIATION $HOMEBREW_NAME
end
