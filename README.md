# Consolidate flakes

I like NixOS and flakes, and use devshells and Direnv for all my projects. But
one issue I'll often run into is that whenever I start a new project, it will
lock a different commit of the nixpkgs input.

The main downside then is that projects that were started at different times
will all pull a different commit of Nixpkgs. In some cases this is intended,
perhaps you need a newer or older version of a package. Most times, I just
want the latest.

One way to solve this would be to rely on the flakes registry, but that
reduces reproducibility, as it requires every consumer to use the registry,
and likely they would be using a different commit of Nixpkgs.

So to solve this I made this very simple Bash script to find and update the
Nixpkgs commit in multiple flake-based projects at once.

## Usage

There are two commands, `find` and `update`.

### Find
Find will search recursively from a path (by default CWD). It will search all
`flake.nix` files that use some input URL (by default
`github:NixOS/nixpkgs/nixos-unstable`, case insensitive).

Then it will output all the flakes found matching the given input URL, one per
line, absolute paths.

### Update

Update takes in the list of absolute flake.nix paths through stdin, a commit
to update to, and an optional input URL again to know which input to update.
If no input URL is given, it defaults to
`github:NixOS/nixpkgs/nixos-unstable`.

### Chaining with vipe

If you use `vipe` (from `moreutils`), it will insert $EDITOR into a pipe,
allowing you to edit the flakes list in-place before it gets passed to the
`update` command:

```sh
nix run github:Sighery/consolidate-flakes -- find $HOME | vipe | nix run github:Sighery/consolidate-flakes -- update e713fda5ec9fad59317d86214b1ee646a11896ea
```

## Help

You can run `nix run github:Sighery/consolidate-flakes -- help` for the latest
help. This might not always be up to date:

<!-- HELP_01_S -->
```
A small program to consolidate the nixpkgs input in different flake-based
projects.


find [start_path] [input_url]
	List all flakes that match a given input URL, recursively matched from start_path

	If no start_path is given, it will default to .
	If no input_url is given, it will default to github:nixos/nixpkgs/nixos-unstable


echo list_of_flake_paths | update <commit> [input_url]
	For each given flake path, it will update its corresponding flake.lock,
	the specific input, to the given commit

	If no input_url is given, it will default to github:nixos/nixpkgs/nixos-unstable
```
<!-- HELP_01_E -->
