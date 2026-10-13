#!/usr/bin/env bash
# details.sh "<title>" "<note>" "<tags>" — fill the Edit details sheet of the
# entry on screen and save. Fields are found by their hint labels.
export MSYS_NO_PATHCONV=1
ADB=~/AppData/Local/Android/Sdk/platform-tools/adb.exe
S="-s emulator-5554"
cd "$(dirname "$0")"
enc() { printf '%s' "$1" | sed 's/ /%s/g'; }
python ui.py has "Separate with commas" || { python ui.py tap "Edit details"; sleep 1.5; }
fill() {
  python ui.py tap "||$1"
  sleep 1
  $ADB $S shell input keyevent KEYCODE_MOVE_END
  for i in $(seq 1 60); do $ADB $S shell input keyevent KEYCODE_DEL; done
  sleep 0.3
  if [ -n "$2" ]; then $ADB $S shell input text "$(enc "$2")"; fi
  sleep 0.5
}
fill "Title" "$1"
[ -n "$2" ] && fill "Note" "$2"
[ -n "$3" ] && fill "Tags" "$3"
python ui.py list | grep -E "\|\|(Title|Note|Tags)"
python ui.py tap "|Save|"
sleep 1.5
