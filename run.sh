#!/usr/bin/env bash
# Run the optimized build; keep build output on the project drive by default.
set -euo pipefail
. "$HOME/.cargo/env"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$DIR/target}"
cd "$DIR"
exec cargo run --release -- "$@"
