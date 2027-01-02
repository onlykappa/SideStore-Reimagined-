#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
git submodule update --init --recursive
base=752d1ef602aa792a432ffa1e71646dc1ecf7363c
actual=$(git -C Dependencies/SideSign rev-parse HEAD)
if [ "$actual" != "$base" ]; then
    echo "SideSign revision changed; review the login patch before building." >&2
    exit 1
fi
patch="$PWD/patches/sidesign-identity-followup.patch"
if git -C Dependencies/SideSign apply --reverse --check "$patch" 2>/dev/null; then
    echo "Login patch is already applied."
else
    original="$PWD/patches/sidesign-20970.patch"
    if git -C Dependencies/SideSign apply --reverse --check "$original" 2>/dev/null; then
        echo "Updating the original identity patch to the experimental follow-up."
        git -C Dependencies/SideSign apply --reverse "$original"
    fi
    git -C Dependencies/SideSign apply --check "$patch"
    git -C Dependencies/SideSign apply "$patch"
fi
git -C Dependencies/SideSign diff --check
