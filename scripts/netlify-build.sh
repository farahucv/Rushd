#!/usr/bin/env bash
set -euo pipefail

sdk_dir=$(mktemp -d)
trap 'rm -rf -- "$sdk_dir"' EXIT
archive="$sdk_dir/flutter.tar.xz"

curl --fail --silent --show-error --location --retry 3 \
  https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.44.4-stable.tar.xz \
  --output "$archive"
printf '%s  %s\n' c853cda0312a162854c481fe6a1bc286d84fbb74bfab7037c39750061dc9b466 "$archive" | sha256sum --check --status
tar -xJf "$archive" -C "$sdk_dir"
rm -- "$archive"

export CI=true
export FLUTTER_SDK_ROOT="$sdk_dir/flutter"
export FLUTTER_SDK_GIT="$(command -v git)"
install -D -m 755 scripts/flutter-sdk-git.sh "$sdk_dir/bin/git"
export PATH="$sdk_dir/bin:$PATH"

flutter="$FLUTTER_SDK_ROOT/bin/flutter"
"$flutter" pub get --enforce-lockfile
"$flutter" build web --release --no-pub
