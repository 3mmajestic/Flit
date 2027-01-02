#!/bin/bash
# Signs the Windows package with the key of the MOST updates:
# sign.sh <package.zip> <version> <build>. KEY_BASE64 (a PKCS#12 file) and
# KEY_PASSWORD come from the environment. The private key only exists in a
# temporary folder of this script.
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
file="$1" version="$2" build="$3"

umask 077
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
# The installed app accepts only this key.
sed -n "s/^const updatePublicKey = '\([0-9a-f]*\)';.*/\1/p" "$here/lib/updater.dart" | xxd -r -p |
  openssl pkey -pubin -inform DER -out "$work/expected.pem"
printf '%s' "$KEY_BASE64" | tr -d '\r\n ' | base64 -d > "$work/key.p12"
# A pasted secret can end with a line break; the password does not.
KEY_PASSWORD="$(printf '%s' "$KEY_PASSWORD" | tr -d '\r\n')"
export KEY_PASSWORD
# Newer Java protects the file with PBMAC1, which older OpenSSL cannot check.
# The key is still decrypted with the password.
openssl pkcs12 -in "$work/key.p12" -passin env:KEY_PASSWORD -nocerts -nodes -out "$work/key.pem" 2> /dev/null ||
  openssl pkcs12 -in "$work/key.p12" -passin env:KEY_PASSWORD -nocerts -nodes -nomacver -out "$work/key.pem"
grep -q 'PRIVATE KEY' "$work/key.pem" || { echo '::error::Could not decrypt the update key. Check UPDATE_KEYSTORE_PASSWORD.'; exit 1; }
openssl pkey -in "$work/key.pem" -pubout -out "$work/public.pem"
cmp -s "$work/public.pem" "$work/expected.pem" || { echo '::error::The signing key is not updatePublicKey in updater.dart.'; exit 1; }

umask 022
sha256sum "$file" > "$file.sha256"
# Signed release manifest: binds the package to its version and build, so an
# older signed package cannot be offered again as a newer one.
printf 'product=MOST-Windows\nversion=%s\nbuild=%s\nfile=%s\nsha256=%s\n' \
  "$version" "$build" "$file" "$(cut -d' ' -f1 "$file.sha256")" > "$file.release"
for item in "$file" "$file.release"; do
  openssl dgst -sha256 -sign "$work/key.pem" -out "$item.sig" "$item"
  openssl dgst -sha256 -verify "$work/expected.pem" -signature "$item.sig" "$item"
done
