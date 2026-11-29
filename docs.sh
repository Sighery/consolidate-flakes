#!/usr/bin/env bash
set -Eeuo pipefail

update_help_readme() {
	local help_output
	# Trimming leading and trailing whitespace
	help_output=$(./main.sh help | sed -z 's/^\s*//; s/\s*$//') || return 1

	awk -v help="$help_output" '
		/<!-- HELP_01_S -->/ {
			print
			print "```"
			print help
			print "```"
			skipping = 1
			next
		}

		/<!-- HELP_01_E -->/ {
			skipping = 0
		}

		!skipping {
			print
		}
	' README.md > README.md.tmp && mv README.md.tmp README.md
}

case "${1:-}" in
	update)
		update_help_readme
		;;
esac
