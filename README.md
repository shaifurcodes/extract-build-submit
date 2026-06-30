# extract-build-submit

Three small bash scripts that remove the repetitive friction from C++ take-home
coding assessments (HackerRank, DevSkiller, CodeSignal, etc.) that use
CMake + GTest: extract whatever archive the platform hands you, iterate on a
build/test loop locally, and package a clean submission archive when you're done.

## Why

Timed assessments are short. Manually hunting for the extracted folder name,
remembering whether you've already run `cmake ..`, and making sure your
`build/` directory doesn't end up in the submission zip all eat into time you'd
rather spend on the actual problem. These scripts automate that away.

## Assumptions about your project layout

These scripts assume a fairly standard CMake + GTest layout:

```
your-project/
├── CMakeLists.txt
├── include/
├── src/
└── tests/
```

...and that your CMake build produces a test binary named `unit_tests` inside
`build/`. If your harness uses a different binary name, adjust the
`./unit_tests` line in `run_build.sh` accordingly.

## Scripts

### `extract_and_setup.sh`

Extracts an archive (`.tar`, `.tgz`, `.tar.gz`, or `.zip` — any filename,
including the randomized ones download buttons love to generate) into the
current directory, detects which folder it unpacked to, and copies
`run_build.sh` into it.

```bash
./extract_and_setup.sh "project-download (1).zip"
```

### `run_build.sh`

Lives inside the extracted project. Configures CMake once (skips
reconfiguring on repeat runs by checking for `CMakeCache.txt`), builds with
all available cores, and runs the GTest binary with colored output.

```bash
cd project-download
./run_build.sh              # configure (if needed) + build + test
./run_build.sh --clean      # wipe build/ and reconfigure from scratch
./run_build.sh --watch      # rebuild + retest automatically on file save
                             # (requires inotify-tools: sudo apt install inotify-tools)
```

### `package_submission.sh`

Run from one level **above** your project directory. Copies the project to a
temporary staging area (your live working copy is untouched), strips
`build/`, compiled objects, `CMakeCache.txt`, `compile_commands.json`,
`CMakeFiles/`, and the two helper scripts above (since they aren't part of
the platform's original scaffold), then zips the result with a `-submission-ready`
suffix so it never collides with the original downloaded archive.

```bash
./package_submission.sh project-download                    # → project-download-submission-ready.zip
./package_submission.sh project-download --format tar.gz    # if the platform wants tar.gz instead
```

## Full workflow

```bash
chmod +x extract_and_setup.sh run_build.sh package_submission.sh

# 1. Extract
./extract_and_setup.sh "project-download (1).zip"

# 2. Iterate
cd project-download
./run_build.sh --watch
# ... implement, save, watch tests go green, Ctrl+C when done ...

# 3. Final clean check
./run_build.sh --clean

# 4. Package
cd ..
./package_submission.sh project-download
```

Upload the resulting `*-submission-ready.zip` (or `.tar.gz`) back to the platform.

## Requirements

- `bash`, `tar`, `unzip`/`zip`
- `cmake`, `make`, a C++ compiler, GTest (`libgtest-dev` on Debian/Ubuntu)
- Optional: `inotify-tools` for `run_build.sh --watch`

## License

MIT — see [LICENSE](LICENSE).
