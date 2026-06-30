#!/usr/bin/env bash
# extract_and_setup.sh
# Extracts $fname (tar, tgz, tar.gz, or zip) into the CURRENT folder,
# then copies run_build.sh into the directory that was created.
#
# Usage:
#   ./extract_and_setup.sh <fname>
#   ./extract_and_setup.sh canonical-practice.tar.gz

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <archive-file>" >&2
    exit 1
fi

fname="$1"

if [[ ! -f "$fname" ]]; then
    echo "File not found: $fname" >&2
    exit 1
fi

# Snapshot directory contents before extracting so we can tell what's new.
before_listing="$(mktemp)"
find . -maxdepth 1 -mindepth 1 -type d | sort > "$before_listing"

echo "==> Extracting $fname into $(pwd)"

case "$fname" in
    *.tar.gz|*.tgz)
        tar -xzf "$fname"
        ;;
    *.tar)
        tar -xf "$fname"
        ;;
    *.zip)
        unzip -q "$fname"
        ;;
    *)
        echo "Unsupported archive type: $fname" >&2
        exit 1
        ;;
esac

after_listing="$(mktemp)"
find . -maxdepth 1 -mindepth 1 -type d | sort > "$after_listing"

new_dir="$(comm -13 "$before_listing" "$after_listing" | head -n1 | sed 's|^\./||')"
rm -f "$before_listing" "$after_listing"

if [[ -z "$new_dir" ]]; then
    echo "Could not determine the extracted directory (archive may not contain a top-level folder)." >&2
    exit 1
fi

echo "==> Extracted into: $new_dir"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp "$script_dir/run_build.sh" "$new_dir/run_build.sh"
chmod +x "$new_dir/run_build.sh"

echo "==> Copied run_build.sh into $new_dir/"
echo "==> Next: cd $new_dir && ./run_build.sh"
