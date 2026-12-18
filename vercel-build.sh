#!/usr/bin/env bash
set -Eeuo pipefail

# Vercel build for this Flutter Web project.
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
FLUTTER_HOME="${FLUTTER_HOME:-${HOME}/flutter}"

on_error() {
  status=$?
  echo >&2
  echo "Flutter/Vercel build failed at line ${BASH_LINENO[0]} (exit ${status})." >&2
  echo "Review the Flutter command immediately above this message for the real error." >&2
  exit "${status}"
}
trap on_error ERR

echo "==> Preparing Flutter SDK"
if [[ ! -x "${FLUTTER_HOME}/bin/flutter" ]]; then
  if [[ -e "${FLUTTER_HOME}" ]]; then
    rm -rf "${FLUTTER_HOME}"
  fi
  command -v git >/dev/null 2>&1 || {
    echo "ERROR: Git is not available in the Vercel build environment." >&2
    exit 1
  }
  mkdir -p "$(dirname "${FLUTTER_HOME}")"
  git clone --depth 1 --single-branch --branch stable \
    https://github.com/flutter/flutter.git "${FLUTTER_HOME}"
fi

export PATH="${FLUTTER_HOME}/bin:${PATH}"
export CI=true
export FLUTTER_SUPPRESS_ANALYTICS=true
git config --global --add safe.directory "${FLUTTER_HOME}" || true

cd "${PROJECT_ROOT}"
echo "==> Flutter version"
flutter --version

echo "==> Enabling Flutter Web"
flutter config --enable-web

echo "==> Resolving Dart/Flutter packages"
# Do not enforce the checked-in lockfile on Vercel. Pub will resolve packages
# compatible with the stable Flutter/Dart SDK installed above.
flutter pub get

echo "==> Building release web application"
flutter build web --release

if [[ ! -s "${PROJECT_ROOT}/build/web/index.html" ]]; then
  echo "ERROR: Flutter did not create build/web/index.html." >&2
  exit 1
fi

echo "==> Flutter Web build completed successfully."
