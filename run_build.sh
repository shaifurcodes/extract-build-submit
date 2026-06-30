#!/usr/bin/env bash
# run_build.sh
# Repeatedly: configure (cmake) -> build (make) -> test (gtest).
# Lives inside the project directory; re-run any time after editing code.
#
# Usage:
#   ./run_build.sh            # configure once if needed, then build+test
#   ./run_build.sh --clean    # wipe build/ and reconfigure from scratch
#   ./run_build.sh --watch    # loop: build+test every time a source file changes

set -euo pipefail

CLEAN=0
WATCH=0

for arg in "$@"; do
    case "$arg" in
        --clean) CLEAN=1 ;;
        --watch) WATCH=1 ;;
        *) ;;
    esac
done

if [[ "$CLEAN" -eq 1 ]]; then
    echo "==> Cleaning build directory"
    rm -rf build
fi

configure_build_test() {
    mkdir -p build
    cd build

    if [[ ! -f CMakeCache.txt ]]; then
        echo "==> Configuring (cmake)"
        cmake .. -DCMAKE_BUILD_TYPE=Debug
    fi

    echo "==> Building (make)"
    make -j"$(nproc)"

    echo "==> Running tests (gtest)"
    ./unit_tests --gtest_color=yes

    cd ..
}

if [[ "$WATCH" -eq 1 ]]; then
    if ! command -v inotifywait >/dev/null 2>&1; then
        echo "inotifywait not found. Install it with: sudo apt install -y inotify-tools" >&2
        exit 1
    fi
    echo "==> Watch mode: rebuilding on changes in src/ include/ tests/ (Ctrl+C to stop)"
    configure_build_test || true
    while inotifywait -r -e modify,create,delete src include tests >/dev/null 2>&1; do
        configure_build_test || true
    done
else
    configure_build_test
fi
