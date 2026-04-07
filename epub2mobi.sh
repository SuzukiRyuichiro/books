#!/bin/bash

DIRNAME=$(dirname -- "$1")
BASENAME=$(basename -- "$1")

if [ ! -d "$1" ]; then
    # The EPUB is already a file, convert straight away
    /Applications/calibre.app/Contents/MacOS/ebook-convert "$1" "$DIRNAME/$BASENAME.mobi"
else
    # The EPUB is a directory, convert it to a file before conversion
    TEMPDIR=$(mktemp -d -t "ConvertToMobi")
    EPUBFILE="$TEMPDIR/$BASENAME"

    # Convert epub directory (package) to an epub file
    # by zipping the package's contents with the epub extension
    $(cd "$1" && zip -r -X "$EPUBFILE" *)

    # Convert the epub file to MOBI
    /Applications/calibre.app/Contents/MacOS/ebook-convert "$EPUBFILE" "$DIRNAME/$BASENAME.mobi"

    rm -rf $TEMPDIR
fi
