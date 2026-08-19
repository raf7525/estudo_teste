#!/bin/sh

set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
TOOLS_DIR="$ROOT_DIR/.utilities/tools"
MAVEN_VERSION="${MAVEN_VERSION:-3.9.14}"
MAVEN_ARCHIVE="apache-maven-$MAVEN_VERSION-bin.tar.gz"
MAVEN_URL="https://archive.apache.org/dist/maven/maven-3/$MAVEN_VERSION/binaries/$MAVEN_ARCHIVE"
MAVEN_HOME="$TOOLS_DIR/apache-maven-$MAVEN_VERSION"
MAVEN_BIN="$MAVEN_HOME/bin/mvn"

download_maven() {
    mkdir -p "$TOOLS_DIR"

    if [ ! -f "$TOOLS_DIR/$MAVEN_ARCHIVE" ]; then
        printf "Maven was not found on PATH. Downloading Maven %s...\n" "$MAVEN_VERSION" >&2

        if command -v curl >/dev/null 2>&1; then
            curl --fail --location --retry 3 --output "$TOOLS_DIR/$MAVEN_ARCHIVE" "$MAVEN_URL"
        elif command -v wget >/dev/null 2>&1; then
            wget -O "$TOOLS_DIR/$MAVEN_ARCHIVE" "$MAVEN_URL"
        else
            printf "Maven is missing and neither curl nor wget is available to download it.\n" >&2
            exit 1
        fi
    fi

    rm -rf "$MAVEN_HOME"
    tar -xzf "$TOOLS_DIR/$MAVEN_ARCHIVE" -C "$TOOLS_DIR"
}

if command -v mvn >/dev/null 2>&1; then
    printf "mvn\n"
    exit 0
fi

if [ ! -x "$MAVEN_BIN" ]; then
    download_maven
fi

if [ ! -x "$MAVEN_BIN" ]; then
    printf "Failed to prepare Maven at %s\n" "$MAVEN_BIN" >&2
    exit 1
fi

printf "%s\n" "$MAVEN_BIN"