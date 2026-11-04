#!/usr/bin/env bash

compute_narhash() {
	local rev="$1"

	local temp_dir=$(mktemp -d)

	curl -s -L "https://github.com/NixOS/nixpkgs/archive/$rev.tar.gz" | tar -xz --strip-components=1 -C "$temp_dir"
	local hash=$(nix hash path "$temp_dir")

	rm -rf "$temp_dir"

	echo "$hash"
	return 0
}

find_nixpkgs() {
	local start_path="${1:-.}"
	local input_name="${2:-nixpkgs}"

	# local found_paths
	# readarray -t found_paths < <(find "$start_path" 2>/dev/null -type f -name 'flake.lock')

	# echo "$found_paths"
	# printf '%s\n' "${found_paths[@]}"

	grep -nrw --include flake.lock "$input_name" "$start_path"
}
