#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${VERCEL_CACHE_DIR:-.vercel/cache}/flutter"
if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  rm -rf "$FLUTTER_DIR"
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"

cat > .env <<ENV
FIREBASE_DB_URL=${FIREBASE_DB_URL:-}
FIREBASE_API_KEY=${FIREBASE_API_KEY:-}
API_BASE_URL=/api
GOOGLE_PLACES_PROXY_URL=/api
ENV

ANALYTICS_ID="${DALAL_GA_ID:-}"
if [ -n "$ANALYTICS_ID" ]; then
  sed -i "s/__DALAL_GA_ID__/$ANALYTICS_ID/g" web/index.html
fi

flutter config --enable-web
flutter pub get
flutter build web --release --base-href=/
