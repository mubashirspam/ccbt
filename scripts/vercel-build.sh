#!/usr/bin/env bash
# Builds the Flutter web app on Vercel.
#
# Environment is chosen from (first match wins):
#   1. APP_ENV set in Vercel (staging | production)
#   2. VERCEL_ENV: "production" -> production, anything else (preview) -> staging
# API_BASE_URL set in Vercel overrides the value in .env.<APP_ENV>.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
FLUTTER_DIR="${FLUTTER_DIR:-${HOME}/flutter}"

# --- Install Flutter (cached between builds when possible) ---
if ! command -v unzip >/dev/null 2>&1; then
  (dnf install -y unzip || yum install -y unzip) >/dev/null
fi
if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  git clone --depth 1 --branch "${FLUTTER_VERSION}" \
    https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
fi
export PATH="${FLUTTER_DIR}/bin:${PATH}"
flutter config --no-analytics --enable-web >/dev/null
flutter --version

# --- Resolve environment ---
if [ -z "${APP_ENV:-}" ]; then
  if [ "${VERCEL_ENV:-}" = "production" ]; then APP_ENV=production; else APP_ENV=staging; fi
fi
ENV_FILE=".env.${APP_ENV}"
if [ ! -f "${ENV_FILE}" ]; then
  echo "Unknown APP_ENV '${APP_ENV}' (no ${ENV_FILE})" >&2
  exit 1
fi
if [ -z "${API_BASE_URL:-}" ]; then
  API_BASE_URL="$(grep -E '^API_BASE_URL=' "${ENV_FILE}" | cut -d= -f2-)"
fi
echo "Building APP_ENV=${APP_ENV} API_BASE_URL=${API_BASE_URL}"

# --- Build ---
flutter pub get
flutter build web --release \
  --dart-define=APP_ENV="${APP_ENV}" \
  --dart-define=API_BASE_URL="${API_BASE_URL}"
