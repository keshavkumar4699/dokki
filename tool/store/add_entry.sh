#!/usr/bin/env bash
# add_entry.sh <TypeLabel> <title> <note> <tags> <file> [more files…]
# From the vault home: Add → type → Gallery → pick the pushed file(s) in
# order → Done → name it.
export MSYS_NO_PATHCONV=1
ADB=~/AppData/Local/Android/Sdk/platform-tools/adb.exe
S="-s emulator-5554"
cd "$(dirname "$0")"
type="$1"; title="$2"; note="$3"; tags="$4"; shift 4
files=("$@")
for f in "${files[@]}"; do python ui.py push "docs/$f"; done
python ui.py tap "|Add|"
sleep 1.5
python ui.py tap "|$type|"
sleep 0.8
python ui.py tap "|Gallery|"
sleep 3
python ui.py has "Dismiss||" && python ui.py tap "Dismiss||" && sleep 1
n=${#files[@]}
# Newest first: the first file pushed is the last cell.
for ((i = n; i >= 1; i--)); do
  python ui.py tapx "Photo taken" "$i"
  sleep 0.7
done
python ui.py tap "Done"
python ui.py wait "|Export|" 60
sleep 1
bash details.sh "$title" "$note" "$tags"
