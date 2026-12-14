#!/bin/sh
# Baut SquirrelSquadToolbox.zip mit nur dem Addon Ordner.
set -e
cd "$(dirname "$0")/.."
rm -f SquirrelSquadToolbox.zip
zip -rq SquirrelSquadToolbox.zip SquirrelSquadToolbox -x '*.DS_Store'
echo "SquirrelSquadToolbox.zip"
