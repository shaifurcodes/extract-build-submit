#!/usr/bin/env bash
# package_submission.sh
# Run this from the directory ONE LEVEL ABOVE your project folder.
# It removes build/ and any compiled artifacts, then zips the project
# back up in a clean, upload-ready archive.
#
# Usage:
#   ./package_submission.sh <project_dir>
#   ./package_submission.sh canonical-practice
#   ./package_submission.sh canonical-practice --format tar.gz   # default: zip
#
# Output:
#   <project_dir>-submission-ready.zip      (or .tar.gz)
#   sitting next to <project_dir>, ready to upload to DevSkiller.
#   (suffixed so it never collides with the original input archive)

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <project_dir> [--format zip|tar.gz]" >&2
    exit 1
fi

PROJECT_DIR="$1"
FORMAT="zip"

shift
while [[ $# -gt 0 ]]; do
    case "$1" in
        --format)
            FORMAT="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

if [[ ! -d "$PROJECT_DIR" ]]; then
    echo "Directory not found: $PROJECT_DIR" >&2
    exit 1
fi

# Strip trailing slash for clean naming.
PROJECT_DIR="${PROJECT_DIR%/}"

# Work on a throwaway copy so the live project (and your run_build.sh) is untouched.
STAGE_PARENT="$(mktemp -d)"
STAGE_DIR="$STAGE_PARENT/$PROJECT_DIR"
echo "==> Staging a clean copy of $PROJECT_DIR"
cp -r "$PROJECT_DIR" "$STAGE_DIR"

echo "==> Cleaning build artifacts"
rm -rf "${STAGE_DIR:?}/build"
find "$STAGE_DIR" -name "*.o" -delete
find "$STAGE_DIR" -name "CMakeCache.txt" -delete
find "$STAGE_DIR" -name "compile_commands.json" -delete
find "$STAGE_DIR" -type d -name "CMakeFiles" -prune -exec rm -rf {} +

echo "==> Removing local helper scripts (not part of original scaffold)"
rm -f "$STAGE_DIR/run_build.sh" "$STAGE_DIR/build_and_test.sh"

case "$FORMAT" in
    zip)
        OUT="$(pwd)/${PROJECT_DIR}-submission-ready.zip"
        rm -f "$OUT"
        echo "==> Zipping into $OUT"
        (cd "$STAGE_PARENT" && zip -rq "$OUT" "$PROJECT_DIR" -x "*.git*")
        ;;
    tar.gz)
        OUT="$(pwd)/${PROJECT_DIR}-submission-ready.tar.gz"
        rm -f "$OUT"
        echo "==> Tarring into $OUT"
        tar --exclude=".git" -czf "$OUT" -C "$STAGE_PARENT" "$PROJECT_DIR"
        ;;
    *)
        echo "Unsupported format: $FORMAT (use zip or tar.gz)" >&2
        exit 1
        ;;
esac

rm -rf "$STAGE_PARENT"

echo "==> Done: $OUT"
echo "==> Ready to upload to DevSkiller."
