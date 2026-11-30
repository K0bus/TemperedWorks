#!/usr/bin/env bash
# Copy Craftwright's saved variables to TemperedWorks (the game names the file after the addon folder).
# Run with the game CLOSED. Usage: bash migrate_wtf.sh /path/to/game/folder   (the one that holds WTF/)
# Copies only (never moves), never overwrites an existing TemperedWorks.lua, keeps a .bak of every file it reads.
set -eu
root="${1:?usage: migrate_wtf.sh <game folder containing WTF>}"
[ -d "$root/WTF" ] || { echo "no WTF folder in $root"; exit 1; }
if pgrep -i '^wow' >/dev/null 2>&1; then echo "a WoW process is running: close the game first"; exit 1; fi
n=0
while IFS= read -r old; do
    new="${old%Craftwright.lua}TemperedWorks.lua"
    if [ -e "$new" ]; then echo "skip (exists): $new"; continue; fi
    cp -p "$old" "$old.bak" && cp -p "$old" "$new" && echo "copied: $new" && n=$((n + 1))
done < <(find "$root/WTF" -path '*SavedVariables/Craftwright.lua')
echo "$n file(s) copied. Start the game: TemperedWorks adopts them on first login."
