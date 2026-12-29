function dev-HEAD
    set COMMAND $DOTFILES_FOLDER/scripts/containers/dev-HEAD $argv
    string join -- " " (string escape -- $COMMAND)
    command $COMMAND
end

# False positive
# @fish-lsp-disable-next-line 1004
dev-HEAD --completions fish | source >/dev/null
