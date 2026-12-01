#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

if [ -x "/opt/homebrew/opt/openjdk/bin/javac" ]; then
    JAVAC="/opt/homebrew/opt/openjdk/bin/javac"
elif [ -x "/opt/homebrew/opt/openjdk@21/bin/javac" ]; then
    JAVAC="/opt/homebrew/opt/openjdk@21/bin/javac"
elif command -v javac >/dev/null 2>&1; then
    JAVAC="javac"
else
    echo "Error: javac not found." >&2
    exit 1
fi

echo "Using javac: $JAVAC"
rm -rf bin
mkdir -p bin

find src tests -name "*.java" > sources.txt
"$JAVAC" -d bin @sources.txt
rm -f sources.txt

echo "Build successful! Compiled classes placed in bin/"
