#!/usr/bin/env bash
# Builds the Flutter web app on Netlify.
# Netlify's build image does not ship Flutter, so the pinned SDK is downloaded here
# (same version as the GitHub Pages workflow). The project's Dart constraint
# (<3.0.0) requires a Flutter 3.7.x release.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.7.12}"
FLUTTER_HOME="${HOME}/flutter-${FLUTTER_VERSION}"
API_BASE_URL="${BASE_URL:-https://boboexpress.onrender.com/api}"

if [ ! -x "${FLUTTER_HOME}/bin/flutter" ]; then
  echo "Downloading Flutter ${FLUTTER_VERSION}..."
  mkdir -p "${FLUTTER_HOME}"
  curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    | tar -xJ -C "${FLUTTER_HOME}" --strip-components=1
fi

export FLUTTER_ROOT="${FLUTTER_HOME}"
export PATH="${FLUTTER_HOME}/bin:${PATH}"

# First run of the Flutter tool also downloads the bundled Dart SDK.
flutter config --no-analytics >/dev/null

# Flutter 3.7 derives its own version from git metadata in the SDK checkout.
# When git cannot be queried in the build environment it reports
# "0.0.0-unknown" and pub rejects every package with a Flutter SDK minimum.
# Record the known SDK version explicitly and resolve packages with the
# SDK's bundled pub, then build without re-running pub.
printf '%s' "${FLUTTER_VERSION}" > "${FLUTTER_HOME}/version"
PUB_ENVIRONMENT="flutter_cli:get" "${FLUTTER_HOME}/bin/cache/dart-sdk/bin/dart" pub get

flutter build web --release --no-pub --base-href / --dart-define=BASE_URL="${API_BASE_URL}"
