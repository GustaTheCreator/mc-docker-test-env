#!/bin/sh
# usage: get-mcpfabric.sh <fabric|neoforge> <mc-version> <seed>
# Downloads the mcpfabric jar (https://github.com/denfry/mcpfabric) into s/<seed>/mods/.
# Covers Fabric and NeoForge on 1.21.1-1.21.11 and 26.1-26.3 (no NeoForge jar for 1.21.2).
set -e
V=${MCPFABRIC_VERSION-1.1.0}
case "$1" in
  fabric)   TAG=v$V;           F=mcpfabric-$V+$2.jar ;;
  neoforge) TAG=neoforge-v$V;  F=mcpfabric-neoforge-$V+$2.jar ;;
  *) echo "no mcpfabric build for loader '$1' (only fabric, neoforge)" >&2; exit 1 ;;
esac
D=$(dirname "$0")/s/$3/mods
mkdir -p "$D"
curl -sSfL -o "$D/$F" "https://github.com/denfry/mcpfabric/releases/download/$TAG/$F"
echo "$D/$F"
if [ "$1" = fabric ]; then   # mcpfabric depends on Fabric API
  U=$(curl -sSf "https://api.modrinth.com/v2/project/fabric-api/version?game_versions=%5B%22$2%22%5D&loaders=%5B%22fabric%22%5D" \
      | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["files"][0]["url"])')
  curl -sSfL -o "$D/$(basename "$U")" "$U"
  echo "$D/$(basename "$U")"
fi
