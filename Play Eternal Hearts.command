#!/bin/zsh
cd "$(dirname "$0")" || exit 1
engine="$PWD/.tools/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$engine" ]]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
if [[ ! -d .godot/imported ]]; then "$engine" --headless --import || exit 1; fi
exec "$engine" --path "$PWD" "$@"
