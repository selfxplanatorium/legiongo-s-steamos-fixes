#!/usr/bin/env bash
# Build the patched InputPlumber in a container.
# Usage: inputplumber/build.sh [inputplumber-tag]   (default: v0.83.1)
# Output: dist/inputplumber
set -euo pipefail
TAG=${1:-v0.83.1}
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(dirname "$HERE")
WORK=$ROOT/build
PATCH=$HERE/0001-legion-go-s-touchpad-from-gamepad-report.patch
IMAGE=legion-go-s-ip-builder:1.92

command -v docker >/dev/null || { echo "docker is required" >&2; exit 1; }
command -v git >/dev/null || { echo "git is required" >&2; exit 1; }
mkdir -p "$WORK" "$ROOT/dist"

if [[ ! -d "$WORK/InputPlumber/.git" ]]; then
    git clone --depth 1 --branch "$TAG" https://github.com/ShadowBlip/InputPlumber.git "$WORK/InputPlumber"
fi
cd "$WORK/InputPlumber"
if [[ -n $(git status --porcelain --untracked-files=normal) ]]; then
    echo "build/InputPlumber has local changes; preserve them before rebuilding" >&2
    exit 1
fi
EXPECTED=$(git rev-parse --verify "refs/tags/$TAG^{commit}")
if [[ $(git rev-parse HEAD) != "$EXPECTED" ]]; then
    echo "build/InputPlumber is not at $TAG; use a separate clean checkout for that tag" >&2
    exit 1
fi
git apply --check "$PATCH"
git apply "$PATCH"

# Reverse only this run's patch, including files it added. Never reset a
# caller's work or leave added files behind to break the next build.
cleanup() {
    local status=$?
    if ! git -C "$WORK/InputPlumber" apply --reverse "$PATCH"; then
        echo "could not reverse the build patch; inspect build/InputPlumber before rebuilding" >&2
        status=1
    fi
    exit "$status"
}
trap cleanup EXIT

docker build -t "$IMAGE" "$HERE"
mkdir -p "$WORK/cargo-home"
docker run --rm \
    -v "$WORK/InputPlumber:/src" -v "$WORK/cargo-home:/home/build" -w /src \
    -e HOME=/home/build -e CARGO_HOME=/home/build/.cargo \
    --user "$(id -u):$(id -g)" "$IMAGE" \
    cargo test --locked
docker run --rm \
    -v "$WORK/InputPlumber:/src" -v "$WORK/cargo-home:/home/build" -w /src \
    -e HOME=/home/build -e CARGO_HOME=/home/build/.cargo \
    --user "$(id -u):$(id -g)" "$IMAGE" \
    cargo build --release --locked --target x86_64-unknown-linux-gnu

install -m 755 target/x86_64-unknown-linux-gnu/release/inputplumber "$ROOT/dist/inputplumber"
echo "built $ROOT/dist/inputplumber ($("$ROOT/dist/inputplumber" --version))"
