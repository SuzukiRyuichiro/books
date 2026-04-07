# Repository Guidelines

This repository contains a utility script for converting EPUB files to MOBI format using Calibre.

## Project Structure

```
.
├── epub2mobi.sh    # Main conversion script
└── AGENTS.md       # This file
```

The project is intentionally minimal: a single bash script with no external dependencies beyond Calibre.

## Development Commands

Validate script syntax before committing:

```bash
# Check for shell syntax errors
bash -n epub2mobi.sh

# Lint with shellcheck (recommended)
shellcheck epub2mobi.sh
```

## Coding Style

- Use 4-space indentation
- Quote all variable expansions (e.g., `"$1"`, `"$DIRNAME"`)
- Use `--` with `dirname` and `basename` to handle filenames starting with `-`
- Prefer `$(command)` over backticks for command substitution
- Use `mktemp` for temporary directories, always clean up with `rm -rf`

## Testing Guidelines

Manual testing is required due to the dependency on Calibre:

1. Test with a single `.epub` file: `./epub2mobi.sh /path/to/book.epub`
2. Test with an unpacked EPUB directory: `./epub2mobi.sh /path/to/book/`
3. Verify output `.mobi` file is created in the same directory as input
4. Check that temporary files are cleaned up after conversion

Ensure Calibre is installed at `/Applications/calibre.app/` before testing.

## Commit Guidelines

Follow the existing pattern: concise, descriptive messages in present tense.

- Use format: `description:`
- Keep the first line under 50 characters
- Example: `initial commit:`

## Pull Request Requirements

- Verify the script runs without errors: `bash -n epub2mobi.sh`
- Test locally with both file and directory inputs
- Briefly describe the change and rationale
