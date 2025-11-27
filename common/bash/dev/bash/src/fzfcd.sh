fzfcd() {
    local start_dir="${1:-$HOME/dev}"
    local dir="$( find -L "$start_dir" \
        -maxdepth 25 \
        -type d \
        -not -path "$start_dir*/.*" \
        | sed "s|^$start_dir||" | fzf)"
    if [[ ! -z "$dir" ]]; then
        cd "$start_dir$dir"
    fi
}
