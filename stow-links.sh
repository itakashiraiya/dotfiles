find_stows() {
	printf "%s\n" stows/*
}

find_targets_in_stow() {
	find "$1" -type f -print 2>/dev/null;
}


find_targets() {
	while IFS= read -r target; do
		find_targets_in_stow "$target"
	done < <(find_stows)
}

mapfile -t targets < <(find_targets)
while IFS= read -r -d '' link; do
    link_target=$(realpath "$link")

    for target in "${targets[@]}"; do
        if [[ "$link_target" == "$(realpath "$target")" ]]; then
		if [[ "$1" == "rm" ]]; then
			rm "$link"
			echo "removed: $link"
		else
		    printf '%s -> %s\n' "$link" "$target"
		fi
            break
        fi
    done
done < <(find ~ -type l -print0)
