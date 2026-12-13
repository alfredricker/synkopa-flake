#!/usr/bin/env bash
# Rewrite release.json from upstream's latest GitHub release.
# Uses GitHub's asset digest as the hash, so the .deb isn't downloaded here.
set -euo pipefail
cd "$(dirname "$0")"

auth=()
[[ -n "${GITHUB_TOKEN:-}" ]] && auth=(-H "Authorization: Bearer $GITHUB_TOKEN")

json=$(curl -fsSL "${auth[@]}" https://api.github.com/repos/miskibin/synkopa/releases/latest)
version=$(jq -r '.tag_name | ltrimstr("v")' <<<"$json")
asset=$(jq -c --arg n "Synkopa_${version}_amd64.deb" '.assets[] | select(.name == $n)' <<<"$json")
[[ -n "$asset" ]] || { echo "release v$version has no Synkopa_${version}_amd64.deb" >&2; exit 1; }

url=$(jq -r .browser_download_url <<<"$asset")
digest=$(jq -r '.digest // empty' <<<"$asset")
[[ "$digest" == sha256:* ]] || { echo "asset has no sha256 digest" >&2; exit 1; }
hash=$(nix hash convert --hash-algo sha256 --to sri "${digest#sha256:}")

jq -n --arg version "$version" --arg url "$url" --arg hash "$hash" \
  '{version: $version, url: $url, hash: $hash}' > release.json
echo "release.json -> $version"
