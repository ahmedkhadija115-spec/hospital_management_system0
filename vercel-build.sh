#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
FLUTTER_HOME="${FLUTTER_HOME:-${HOME}/flutter}"

if [[ ! -x "${FLUTTER_HOME}/bin/flutter" ]]; then
  if [[ -e "${FLUTTER_HOME}" ]]; then
    echo "FLUTTER_HOME exists but does not contain a Flutter SDK: ${FLUTTER_HOME}" >&2
    exit 1
  fi

  command -v git >/dev/null 2>&1 || {
    echo "Git is required to install the stable Flutter SDK." >&2
    exit 1
  }

  mkdir -p "$(dirname "${FLUTTER_HOME}")"
  git clone --depth 1 --single-branch --branch stable \
    https://github.com/flutter/flutter.git "${FLUTTER_HOME}"
fi

export PATH="${FLUTTER_HOME}/bin:${PATH}"
cd "${PROJECT_ROOT}"

flutter channel stable
flutter --version
flutter pub get
rm -rf "${PROJECT_ROOT}/build/web"
flutter build web --release

if [[ ! -s "${PROJECT_ROOT}/build/web/index.html" ]]; then
  echo "Flutter web build did not produce build/web/index.html." >&2
  exit 1
fi

echo "Vercel web output is ready in build/web."
