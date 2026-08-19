#!/bin/sh

set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
MIN_JAVA_VERSION=26

cd "$SCRIPT_DIR"

resolve_java_home() {
    if [ -n "${JAVA_HOME:-}" ]; then
        printf "%s\n" "$JAVA_HOME"
        return 0
    fi

    if [ -x "/usr/libexec/java_home" ]; then
        /usr/libexec/java_home 2>/dev/null && return 0
    fi

    if command -v readlink >/dev/null 2>&1; then
        JAVA_PATH=$(readlink -f "$(command -v javac)" 2>/dev/null || true)
        if [ -n "$JAVA_PATH" ]; then
            dirname "$(dirname "$JAVA_PATH")"
            return 0
        fi
    fi

    return 1
}

resolve_java_major_version() {
    javac -version 2>&1 | awk '{split($2, version, "."); print version[1]}'
}

printf "####### RESTFUL-BOOKER-PLATFORM #######
####                               ####
####       PRE FLIGHT CHECKS       ####
####                               ####
#######################################\n"


if ! command -v java >/dev/null 2>&1; then
    printf "The Java Runtime Environment is missing. To learn how to install it please visit:
    https://automationintesting.com/setup/settingupjava\n"
    exit 1
fi

if ! command -v javac >/dev/null 2>&1; then
    printf "The Java Development Kit is missing. To learn how to install it please visit:
    https://automationintesting.com/setup/settingupjava\n"
    exit 1
fi

JAVA_MAJOR_VERSION=$(resolve_java_major_version)

if [ -z "$JAVA_MAJOR_VERSION" ] || [ "$JAVA_MAJOR_VERSION" -lt "$MIN_JAVA_VERSION" ]; then
        printf "JDK %s or higher is required, but javac reports version %s.\n" "$MIN_JAVA_VERSION" "${JAVA_MAJOR_VERSION:-unknown}"
        exit 1
fi

if ! MAVEN_BIN=$(/bin/sh "$SCRIPT_DIR/.utilities/resolve_maven.sh"); then
    printf "Maven could not be found or bootstrapped locally. To learn how to install it please visit:
    https://automationintesting.com/setup/settingupmaven\n"
    exit 1
fi

if ! JAVA_HOME=$(resolve_java_home); then
  printf "JAVA_HOME has not been set. To learn how to set it please visit:
    https://automationintesting.com/setup/settingupmaven\n"
  exit 1
fi

export JAVA_HOME

if ! node -v; then
    printf "Node is missing or broken. To learn how to install it please visit:
    https://automationintesting.com/setup/settingupnode\n"
    exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
    printf "Npm is missing. To learn how to install it please visit:
    https://automationintesting.com/setup/settingupnode\n"
    exit 1
fi

printf "\n####### RESTFUL-BOOKER-PLATFORM #######
####                               ####
####       BUILDING PROJECT        ####
####                               ####
#######################################\n"

"$MAVEN_BIN" clean install

/bin/sh "$SCRIPT_DIR/run_locally.sh" -e true
