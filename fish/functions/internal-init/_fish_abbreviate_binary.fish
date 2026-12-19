function _fish_abbreviate_binary
    set -l ABBREVIATION $argv[1]
    set -l EXECUTABLE $argv[2]

    abbr --position command -a $ABBREVIATION $EXECUTABLE
    abbr_anysubcommand_arg command $ABBREVIATION $EXECUTABLE
end
