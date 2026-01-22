#!/bin/bash
# Download and setup pre-built GBDK-2020 release
# This is easier than building from source (which requires SDCC)

set -e

GBDK_VERSION="4.5.0"
GBDK_DIR="$(cd "$(dirname "$0")/.." && pwd)/gbdk-bin"

# Detect platform
case "$(uname -s)" in
    Darwin)
        if [[ "$(uname -m)" == "arm64" ]]; then
            PLATFORM="macos-arm64"
        else
            PLATFORM="macos"
        fi
        EXT="tar.gz"
        ;;
    Linux)
        if [[ "$(uname -m)" == "aarch64" ]]; then
            PLATFORM="linux-arm64"
        else
            PLATFORM="linux64"
        fi
        EXT="tar.gz"
        ;;
    MINGW*|MSYS*|CYGWIN*)
        PLATFORM="win64"
        EXT="zip"
        ;;
    *)
        echo "Unsupported platform: $(uname -s)"
        exit 1
        ;;
esac

# New naming convention: gbdk-<platform>.<ext> (no version in filename)
ARCHIVE="gbdk-$PLATFORM.$EXT"
URL="https://github.com/gbdk-2020/gbdk-2020/releases/download/$GBDK_VERSION/$ARCHIVE"

echo "Downloading GBDK $GBDK_VERSION for $PLATFORM..."
echo "URL: $URL"

# Create directory
mkdir -p "$GBDK_DIR"
cd "$GBDK_DIR"

# Download if not already present
if [ ! -f "$ARCHIVE" ]; then
    curl -L -o "$ARCHIVE" "$URL"
fi

# Extract
echo "Extracting..."
if [[ "$EXT" == "tar.gz" ]]; then
    tar -xzf "$ARCHIVE"
else
    unzip -o "$ARCHIVE"
fi

# The archive extracts to a 'gbdk' subdirectory
if [ -d "gbdk" ]; then
    echo ""
    echo "GBDK installed to: $GBDK_DIR/gbdk"
    echo ""
    echo "Testing lcc..."
    "$GBDK_DIR/gbdk/bin/lcc" -v 2>&1 | head -1
    echo ""
    echo "Ready! Run: make test"
else
    echo "Error: Expected 'gbdk' directory not found after extraction"
    ls -la
    exit 1
fi
