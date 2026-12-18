#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} == -C && ${2:-} == "$FLUTTER_SDK_ROOT" ]]; then
  case ${3:-} in
    rev-parse|ls-files)
      cd -- "$FLUTTER_SDK_ROOT"
      shift 2
      ;;
  esac
fi

if [[ $PWD == "$FLUTTER_SDK_ROOT" ]]; then
  case "${1:-} ${2:-} ${3:-}" in
    '-c log.showSignature=false log')
      shift 3
      exec "$FLUTTER_SDK_GIT" log --no-show-signature "$@"
      ;;
    'tag --points-at '*)
      exec "$FLUTTER_SDK_GIT" describe --tags --exact-match "$3"
      ;;
    'symbolic-ref --short HEAD')
      exec "$FLUTTER_SDK_GIT" rev-parse --abbrev-ref HEAD
      ;;
  esac
fi

exec "$FLUTTER_SDK_GIT" "$@"
