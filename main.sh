#!/usr/bin/env bash
set -Eeuo pipefail

compute_narhash() {
	local rev="$1"

	local temp_dir=$(mktemp -d)

	curl -s -L "https://github.com/NixOS/nixpkgs/archive/$rev.tar.gz" | tar -xz --strip-components=1 -C "$temp_dir"
	local hash=$(nix hash path "$temp_dir")

	rm -rf "$temp_dir"

	echo "$hash"
	return 0
}

find_flakes() {
	local start_path="${1:-.}"
	local input_url="${2:-github:nixos/nixpkgs/nixos-unstable}"
	# Lowercase: https://www-zeuthen.desy.de/unix/unixguide/infohtml/bashref.html#SEC31
	input_url="${input_url,,}"

	local found=$(find "$start_path" -type f -name 'flake.nix' 2>/dev/null) || return 1

	local -a found_paths
	readarray -t found_paths <<< "$found"

	local path full_path inputs

	for path in "${found_paths[@]}"; do
		full_path=$(realpath "$path")
		inputs=$(nix eval --json --impure --expr "(import \"${full_path}\").inputs or {}")

		if jq --arg url "$input_url" --exit-status \
			'(.[].url | ascii_downcase) == $url' \
			<<< "$inputs" > /dev/null
		then
			echo "$full_path"
		fi
	done

	return 0
}

update_inputs() {
	local commit_hash="$1"
	local input_url="${2:-github:nixos/nixpkgs/nixos-unstable}"
	input_url="${input_url,,}"

	local new_url="${input_url%/*}/$commit_hash"
	local commit_info=$(nix flake metadata --json "$new_url")

	local lastModified=$(echo "$commit_info" | jq --raw-output '.locked.lastModified')
	local narHash=$(echo "$commit_info" | jq --raw-output '.locked.narHash')

	for flake_path in "${flakes[@]}"; do
		echo "Updating flake $flake_path ..."
		$debug && echo "lastModified $lastModified"
		$debug && echo "narHash $narHash"
		local inputs_json=$(nix eval --json --impure --expr "(import $flake_path).inputs")
		local input_name=$(echo "$inputs_json" | jq -r --arg url "$input_url" 'to_entries[] | { key, url: .value.url | ascii_downcase } | select(.url == $url) | .key')
		$debug && echo "Found input name $input_name"

		local lock_path="${flake_path%/flake.nix}/flake.lock"
		$debug && echo "Lock path $lock_path ..."

		jq \
			--arg input_name "$input_name" \
			--argjson lastModified "$lastModified" \
			--arg narHash "$narHash" \
			--arg rev "$commit_hash" \
			'.nodes[$input_name].locked.rev = $rev | .nodes[$input_name].locked.lastModified = $lastModified | .nodes[$input_name].locked.narHash = $narHash' \
			"$lock_path" > "$lock_path.tmp" \
		&& mv "$lock_path.tmp" "$lock_path"
	done
}

FIND_HELP_MSG="
find [start_path] [input_url]
	List all flakes that match a given input URL, recursively matched from start_path

	If no start_path is given, it will default to .
	If no input_url is given, it will default to github:nixos/nixpkgs/nixos-unstable
"

UPDATE_HELP_MSG="
echo list_of_flake_paths | update <commit> [input_url]
	For each given flake path, it will update its corresponding flake.lock,
	the specific input, to the given commit

	If no input_url is given, it will default to github:nixos/nixpkgs/nixos-unstable
"

HELP_MSG="
A small program to consolidate the nixpkgs input in different flake-based
projects.

${FIND_HELP_MSG}
${UPDATE_HELP_MSG}
"

debug=false
if [[ -v DEBUG ]]; then
	debug=true
fi

case "${1:-}" in
	find)
		shift
		find_flakes "$@"
		;;
	update)
		if [[ $# -lt 2 ]]; then
			echo "Invalid update usage:"
			echo "${UPDATE_HELP_MSG}"
			exit 1
		fi
		declare -a flakes
		readarray -t flakes
		shift
		update_inputs "$@"
		;;
	-h)
		echo "${HELP_MSG}"
		exit 0
		;;
	--help)
		echo "${HELP_MSG}"
		exit 0
		;;
	help)
		echo "${HELP_MSG}"
		exit 0
		;;
	*)
		echo "$1 not supported"
		echo "${HELP_MSG}"
		exit 1
		;;
esac
