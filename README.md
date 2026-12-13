# synkopa-flake

Unofficial Nix flake for [Synkopa](https://github.com/miskibin/synkopa), an open-source
DAW with an FL Studio-style pattern workflow. It repackages upstream's Linux `.deb`
release (x86_64-linux); the binary is fetched from upstream's GitHub releases.

A daily GitHub Actions job checks upstream's latest release, pins its version and
hash in `release.json`, builds it, and commits if it builds. Following this flake
therefore follows new releases, with every version locked by git commit.

## Use

```nix
# flake.nix
inputs.synkopa.url = "github:alfredricker/synkopa-flake";
inputs.synkopa.inputs.nixpkgs.follows = "nixpkgs";

# then either
nixpkgs.overlays = [ inputs.synkopa.overlays.default ];   # pkgs.synkopa
# or
environment.systemPackages = [ inputs.synkopa.packages.x86_64-linux.default ];
```

Try it: `nix run github:alfredricker/synkopa-flake`

Commands: `synkopa-app` opens the app, `synkopa` is the CLI.

## Update by hand

`./update.sh` (needs `curl`, `jq`, `nix`) rewrites `release.json` from the latest release.

## License

The Nix expressions here are MIT. Synkopa itself is AGPL-3.0.
