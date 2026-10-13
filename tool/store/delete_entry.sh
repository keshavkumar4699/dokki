#!/usr/bin/env bash
# delete_entry.sh "<title>" — open the entry from the home grid and delete it.
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")"
python ui.py tap "|$1|"
python ui.py wait "|Export|" 30
python ui.py tap "|Show menu|"
sleep 1.2
python ui.py tap "Delete"
sleep 1.2
# The confirm dialog's red button.
python ui.py tapx "Delete" 2 || python ui.py tap "Delete"
sleep 2
