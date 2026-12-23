#!/usr/bin/env bash
# Run once, in a GitHub Codespace. Makes the signing key outside the repository.
set -euo pipefail
dir="$HOME/throttlebug-key"
mkdir -p "$dir"
if [ -e "$dir/release.keystore" ]; then
  echo "A key already exists in $dir. Not overwriting it." >&2
  exit 1
fi
read -rsp "Choose a password (6+ characters, letters and numbers): " PASS; echo
read -rsp "Type it again: " AGAIN; echo
[ "$PASS" = "$AGAIN" ] || { echo "Passwords differ. Run it again." >&2; exit 1; }
export PASS
keytool -genkeypair -keystore "$dir/release.keystore" -storetype PKCS12 \
  -alias throttlebug -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass:env PASS -keypass:env PASS -dname "CN=Throttle Bug"
base64 -w0 "$dir/release.keystore" > "$dir/release.base64"
echo
echo "Done. Open this file, select all and copy it:"
echo "  code $dir/release.base64"
echo "ANDROID_KEY_ALIAS is: throttlebug"
