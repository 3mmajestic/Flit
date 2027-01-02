#!/bin/bash
# Signs the APK with the Flit key: sign.sh <in.apk> <out.apk>. The ANDROID_
# values come from the environment. The keystore only exists in a temporary
# folder of this script.
set -euo pipefail
# The update has to carry the key of the installed app, or Android refuses it.
# The fingerprint is public: anyone can read it from an APK.
expected='8c2597d06b5c87acbce681aa70bc5d3a2ba76880cbc6fb12fb1faa1869cf122c'
here="$(dirname "$(readlink -f "$0")")"
full="$(sed -n 's/^version: *//p' "$here/pubspec.yaml" | tr -d '\r')"
tool() { find "$ANDROID_HOME/build-tools" -name "$1" -type f | sort -V | tail -1; }

# The package has to be this app in this version.
package="$("$(tool aapt2)" dump badging "$1")"
package="${package%%$'\n'*}"
case "$package" in
  "package: name='pl.majestic.most' versionCode='${full##*+}' versionName='${full%%+*}' "*) ;;
  *) echo "::error::Not the expected app: $package"; exit 1 ;;
esac

umask 077
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
printf '%s' "$ANDROID_KEYSTORE_BASE64" | tr -d '\r\n ' | base64 -d > "$work/key"
# A pasted secret can end with a line break; none of these values does.
ANDROID_KEYSTORE_PASSWORD="$(printf '%s' "$ANDROID_KEYSTORE_PASSWORD" | tr -d '\r\n')"
ANDROID_KEY_PASSWORD="$(printf '%s' "$ANDROID_KEY_PASSWORD" | tr -d '\r\n')"
export ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_PASSWORD
# The same kinds of signature (v1 and v2) as the versions published so far.
"$(tool apksigner)" sign --ks "$work/key" --ks-key-alias "$(printf '%s' "$ANDROID_KEY_ALIAS" | tr -d '\r\n')" \
  --v1-signer-name CERT --ks-pass env:ANDROID_KEYSTORE_PASSWORD --key-pass env:ANDROID_KEY_PASSWORD \
  --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled false --v4-signing-enabled false \
  --out "$work/signed.apk" "$1"
rm -f "$work/key"

"$(tool apksigner)" verify --print-certs "$work/signed.apk" > "$work/certs.txt"
if [ "$(sed -n 's/.*certificate SHA-256 digest: //p' "$work/certs.txt" | sort -u)" != "$expected" ]; then
  echo '::error::The APK is not signed with the Flit key. Check the ANDROID_ secrets.'
  exit 1
fi
umask 022
cp "$work/signed.apk" "$2"
