#!/bin/sh

set -eu

REPO="Nulldonut/tm"
VERSION="v0.0.1"
ASSET="tm-v0.0.1-linux-x86_64"
BINARY="tm"
INSTALL_DIR="$HOME/.local/bin"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

echo "Installing $BINARY"

RELEASE_URL="https://github.com/$REPO/releases/download/$VERSION/$ASSET"

echo "Downloading release..."
curl -fL --progress-bar "$RELEASE_URL" -o "$TMP_DIR/$BINARY"

mkdir -p "$INSTALL_DIR"
install -m 755 "$TMP_DIR/$BINARY" "$INSTALL_DIR/$BINARY"

echo "Successfully installed $BINARY!"
echo "Location: $INSTALL_DIR/$BINARY"

case ":$PATH" in 
    *":$INSTALL_DIR:"*) ;;
    *)
        echo "Warning: $INSTALL_DIR is not in your PATH."
        ;;
esac
