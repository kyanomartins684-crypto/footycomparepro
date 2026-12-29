#!/bin/bash
set -eu
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"
python3 "$DIR/Tools/make_layers.py"
echo "layers regenerated in $DIR/Resources/AppIcon.icon/Layers"
