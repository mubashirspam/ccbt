#!/usr/bin/env bash
# Builds the Flutter web app (used by AWS Amplify, see amplify.yml).
#
# Environment (which .env file is used):
#   BUILD_ENV=production|staging   if set, wins
#   otherwise AWS_BRANCH=main      -> production
#   otherwise                      -> staging
# Any key from that file that is also set as an Amplify environment variable
# (APP_ENV, API_BASE_URL) uses the Amplify value.
#
# Run locally with:  BUILD_ENV=staging bash scripts/build_web.sh
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter}"

# 1. Install Flutter if needed.
if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
    echo "Installing Flutter $FLUTTER_VERSION..."
    command -v unzip >/dev/null 2>&1 || dnf install -y unzip >/dev/null 2>&1 || yum install -y unzip >/dev/null 2>&1 || true
    git clone --depth 1 --branch "$FLUTTER_VERSION" \
      https://github.com/flutter/flutter.git "$FLUTTER_HOME"
  fi
  export PATH="$FLUTTER_HOME/bin:$PATH"
fi
flutter config --no-analytics >/dev/null
flutter --version

# 2. Choose the env file and apply environment-variable overrides.
if [ -z "${BUILD_ENV:-}" ]; then
  if [ "${AWS_BRANCH:-}" = "main" ]; then BUILD_ENV=production; else BUILD_ENV=staging; fi
fi
case "$BUILD_ENV" in
  production) ENV_FILE=".env.production" ;;
  staging)    ENV_FILE=".env.staging" ;;
  *) echo "Unknown BUILD_ENV '$BUILD_ENV' (use production or staging)"; exit 1 ;;
esac
echo "Branch: ${AWS_BRANCH:-local}, BUILD_ENV: $BUILD_ENV, using $ENV_FILE"

DEFINES_FILE="$(mktemp -t dart-defines.XXXXXX).env"
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in ''|\#*) continue ;; esac
  key="${line%%=*}"
  value="${line#*=}"
  if [ -n "${!key:-}" ]; then
    value="${!key}"
    echo "  $key = $value (from environment variable)"
  else
    echo "  $key = $value (from $ENV_FILE)"
  fi
  printf '%s=%s\n' "$key" "$value" >> "$DEFINES_FILE"
done < "$ENV_FILE"

# 3. Build.
flutter pub get
flutter build web --release \
  --dart-define-from-file="$DEFINES_FILE" \
  --base-href /
