Current rev: 1c89083e451e891152365b799595cf7790a43325

"nixpkgs-unstable": {
      "locked": {
        "lastModified": 1793341285,
        "narHash": "sha256-Y1CiZ4SoBUjLQyQM/pY+rS2dXD3CHLPstF0lmOc73D4=",
        "owner": "NixOS",
        "repo": "nixpkgs",
        "rev": "1c89083e451e891152365b799595cf7790a43325",
        "type": "github"
      },

To reproduce:

```
rev="1c89083e451e891152365b799595cf7790a43325"
temp_dir=$(mktemp -d)

curl "https://github.com/NixOS/nixpkgs/archive/$rev.tar.gz" | tar -xz -C "$temp_dir"
nix hash path

url_sha256=$(nix-prefetch-url --unpack 'https://github.com/NixOS/nixpkgs/archive/rev.tar.gz')
nix hash convert --hash-algo sha256 --to sri "$url_sha256"

rm -rf "$temp_dir"
```

Last rev: 1d060086d60cb76a40cf37109f979d88a5bd6396

nix flake --override-input nixpkgs-unstable 'github:NixOS/nixpkgs/nixos-unstable?rev=1d060086d60cb76a40cf37109f979d88a5bd6396'
