#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

if [ -x "/opt/homebrew/opt/openjdk/bin/java" ]; then
    JAVA="/opt/homebrew/opt/openjdk/bin/java"
elif [ -x "/opt/homebrew/opt/openjdk@21/bin/java" ]; then
    JAVA="/opt/homebrew/opt/openjdk@21/bin/java"
elif command -v java >/dev/null 2>&1; then
    JAVA="java"
else
    echo "Error: java not found." >&2
    exit 1
fi

if [ ! -f "bin/com/tokenqueue/Main.class" ]; then
    echo "Project not compiled yet. Building..."
    ./build.sh
fi

exec "$JAVA" -cp bin com.tokenqueue.Main "$@"
