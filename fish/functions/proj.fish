function proj --description "Pick a git repo with fzf and cd into it"
    set -l dir (fzf-project $argv)
    or return
    test -n "$dir"; or return
    cd "$dir"
end
