#!/bin/sh
# Baut SquirrelSquadAffiProfileLoader.zip mit nur dem Addon Ordner.
set -e
cd "$(dirname "$0")/.."
rm -f SquirrelSquadAffiProfileLoader.zip
zip -rq SquirrelSquadAffiProfileLoader.zip SquirrelSquadAffiProfileLoader -x '*.DS_Store'
echo "SquirrelSquadAffiProfileLoader.zip"
