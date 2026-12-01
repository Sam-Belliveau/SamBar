#!/usr/bin/env bash
# CI signing setup. With the certificate secrets present, imports the Apple
# Development identity into a throwaway keychain; otherwise the build is
# ad-hoc signed. Either way iCloud is left out, since CI has no profile.
#
# Secrets: SIGNING_CERTIFICATE_P12 (base64 .p12), SIGNING_CERTIFICATE_PASSWORD
set -euo pipefail

local_config="Configuration/Local.xcconfig"

if [[ -n "${SIGNING_CERTIFICATE_P12:-}" ]]; then
  keychain="$RUNNER_TEMP/signing.keychain-db"
  password="$(uuidgen)"
  echo "$SIGNING_CERTIFICATE_P12" | base64 --decode > "$RUNNER_TEMP/cert.p12"
  security create-keychain -p "$password" "$keychain"
  security set-keychain-settings -lut 21600 "$keychain"
  security unlock-keychain -p "$password" "$keychain"
  security import "$RUNNER_TEMP/cert.p12" -P "${SIGNING_CERTIFICATE_PASSWORD:-}" \
    -A -t cert -f pkcs12 -k "$keychain"
  security set-key-partition-list -S apple-tool:,apple: -k "$password" "$keychain" >/dev/null
  security list-keychains -d user -s "$keychain" login.keychain
  cat > "$local_config" <<CONFIG
CODE_SIGN_STYLE = Manual
CODE_SIGN_IDENTITY = Apple Development
CODE_SIGN_ENTITLEMENTS = SamBar/Resources/SamBar-Unprovisioned.entitlements
PROVISIONING_PROFILE_SPECIFIER =
CONFIG
  echo "Signing with the Apple Development certificate"
else
  cat > "$local_config" <<CONFIG
CODE_SIGN_STYLE = Manual
CODE_SIGN_IDENTITY = -
DEVELOPMENT_TEAM =
CODE_SIGN_ENTITLEMENTS = SamBar/Resources/SamBar-Unprovisioned.entitlements
CONFIG
  echo "No signing secrets: building ad-hoc signed"
fi
