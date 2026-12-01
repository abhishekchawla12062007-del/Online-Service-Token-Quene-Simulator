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

./build.sh

PORT="${1:-8080}"
echo "Starting JAVA-P079 Online Service Token Queue Simulator Web UI on port $PORT..."
echo "Open in browser: http://localhost:$PORT"
exec "$JAVA" -cp bin com.tokenqueue.web.TokenQueueWebServer "$PORT"
