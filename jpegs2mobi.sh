#!/bin/bash

# jpegs2mobi.sh - Convert a folder of JPEGs into a MOBI file
# Usage: ./jpegs2mobi.sh /path/to/jpeg/folder [output.mobi]

set -euo pipefail

INPUT_DIR="${1:-}"
OUTPUT_FILE="${2:-}"

if [[ -z "$INPUT_DIR" ]]; then
    echo "Usage: $0 /path/to/jpeg/folder [output.mobi]"
    echo ""
    echo "Converts a folder of JPEG images into a MOBI ebook."
    echo "Images are compressed for size reduction."
    exit 1
fi

if [[ ! -d "$INPUT_DIR" ]]; then
    echo "Error: '$INPUT_DIR' is not a directory"
    exit 1
fi

# Set default output name if not provided
if [[ -z "$OUTPUT_FILE" ]]; then
    BASENAME=$(basename "$INPUT_DIR")
    OUTPUT_FILE="${BASENAME}.mobi"
fi

# Check for Calibre
if [[ ! -x "/Applications/calibre.app/Contents/MacOS/ebook-convert" ]]; then
    echo "Error: Calibre not found at /Applications/calibre.app/"
    exit 1
fi

# Check for ImageMagick
if ! command -v convert &> /dev/null; then
    echo "Warning: ImageMagick 'convert' not found. Skipping compression."
    COMPRESS=0
else
    COMPRESS=1
fi

echo "=== JPEG to MOBI Converter ==="
echo ""

# Collect metadata
echo "Enter metadata (press Enter to skip):"
read -p "Title: " META_TITLE
read -p "Author: " META_AUTHOR
read -p "Publisher: " META_PUBLISHER
read -p "Tags (comma-separated): " META_TAGS

# Default values
META_TITLE="${META_TITLE:-$(basename "$INPUT_DIR")}"
META_AUTHOR="${META_AUTHOR:-Unknown}"

# Create temp directory
TEMPDIR=$(mktemp -d -t "jpegs2mobi")
trap "rm -rf '$TEMPDIR'" EXIT

COMIC_DIR="$TEMPDIR/comic"
mkdir -p "$COMIC_DIR"

echo ""
echo "Processing images..."

# Sort and process JPEGs
COUNTER=1
for img in "$INPUT_DIR"/*.jpg "$INPUT_DIR"/*.jpeg "$INPUT_DIR"/*.JPG "$INPUT_DIR"/*.JPEG; do
    [[ -e "$img" ]] || continue

    # Zero-padded filename for proper ordering
    printf -v PADDED_NUM "%03d" "$COUNTER"

    if [[ "$COMPRESS" -eq 1 ]]; then
        # Compress to 80% quality, resize if too large (max 1600px width)
        magick convert "$img" -quality 80 -resize '1600x>' "$COMIC_DIR/page_${PADDED_NUM}.jpg"
    else
        cp "$img" "$COMIC_DIR/page_${PADDED_NUM}.jpg"
    fi

    echo "  -> page_${PADDED_NUM}.jpg"
    ((COUNTER++))
done

if [[ "$COUNTER" -eq 1 ]]; then
    echo "Error: No JPEG files found in '$INPUT_DIR'"
    exit 1
fi

echo ""
echo "Found $((COUNTER-1)) images"
echo ""

# Create a comic archive (CBZ) as intermediate format
CBZ_FILE="$TEMPDIR/comic.cbz"
(cd "$COMIC_DIR" && zip -r -X "$CBZ_FILE" .)

# Build metadata args for ebook-convert
METADATA_ARGS=()
METADATA_ARGS+=(--authors "$META_AUTHOR")
METADATA_ARGS+=(--title "$META_TITLE")

if [[ -n "$META_PUBLISHER" ]]; then
    METADATA_ARGS+=(--publisher "$META_PUBLISHER")
fi

if [[ -n "$META_TAGS" ]]; then
    METADATA_ARGS+=(--tags "$META_TAGS")
fi

# Comic/manga specific options for better Kindle display
METADATA_ARGS+=(--comic-image-size "1200x1920")
METADATA_ARGS+=(--output-profile kindle_pw)

echo "Converting to MOBI..."
/Applications/calibre.app/Contents/MacOS/ebook-convert \
    "$CBZ_FILE" \
    "$OUTPUT_FILE" \
    "${METADATA_ARGS[@]}"

echo ""
echo "✓ Created: $OUTPUT_FILE"
