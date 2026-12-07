#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_dir="$(mktemp -d)"
trap 'rm -rf -- "$source_dir"' EXIT

git clone --depth 1 --branch master https://github.com/m1k1o/neko.git "$source_dir"
commit="$(git -C "$source_dir" rev-parse HEAD)"
image="neko-mcp-dev/chromium:$commit"

echo "Building Neko from upstream master commit $commit"
(
    cd "$source_dir"
    ./build --yes --repository neko-mcp-dev --tag "$commit"
    ./build --yes --repository neko-mcp-dev --tag "$commit" --application chromium
)

cd "$repo_root"
docker compose build --build-arg "NEKO_BASE_IMAGE=$image" neko
echo "Neko build completed from commit $commit"
