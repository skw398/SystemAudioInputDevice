#!/bin/sh

set -eu

repo="skw398/SystemAudioInputDevice"
bin_name="SystemAudioInputDevice"
version="1.0.0"
command="${1:-install}"

case "$command" in
  install|uninstall) ;;
  *)
    echo "Usage: install.sh [install|uninstall]"
    exit 1
    ;;
esac

case "$(uname -s)" in
  Darwin) ;;
  *)
    echo "💥 SystemAudioInputDevice only supports macOS."
    exit 1
    ;;
esac

asset="${bin_name}-v${version}.zip"
url="https://github.com/${repo}/releases/download/v${version}/${asset}"

tmpdir="$(mktemp -d)"
cleanup() {
  rm -rf "$tmpdir"
}
trap cleanup EXIT INT TERM

echo "Downloading ${asset}..."
curl -fsSL "$url" -o "$tmpdir/$asset"

if ! command -v unzip >/dev/null 2>&1; then
  echo "💥 unzip is required."
  exit 1
fi

unzip -q "$tmpdir/$asset" -d "$tmpdir"

chmod +x "$tmpdir/${bin_name}"

echo "Downloaded binary to ${tmpdir}"
echo "It will be removed after this script exits."

"$tmpdir/${bin_name}" "$command"
