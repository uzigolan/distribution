#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: REGISTRY_BINARY=/path/to/registry $0 OUTPUT_DIRECTORY" >&2
  exit 2
fi

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)
binary=${REGISTRY_BINARY:-"$repo/bin/registry"}
image=${REGISTRY_IMAGE:-local/registry:3.1.2-tls-groups}
mkdir -p -- "$1"
out=$(cd "$1" && pwd -P)
archive="$out/registry-3.1.2-tls-groups-linux-amd64.docker.tar.gz"
tmp_archive="$archive.tmp"

if [[ ! -x "$binary" ]]; then
  echo "Registry executable not found: $binary" >&2
  exit 1
fi
if ! file -b "$binary" | grep -Eq 'ELF 64-bit.*x86-64.*statically linked'; then
  echo "Expected a statically linked Linux x86-64 Registry executable" >&2
  exit 1
fi
if [[ -e "$archive" || -e "$archive.sha256" || -e "$tmp_archive" ]]; then
  echo "Refusing to overwrite an existing export: $archive" >&2
  exit 1
fi

work=$(mktemp -d "${TMPDIR:-/tmp}/registry-tls-groups.XXXXXXXX")
cleanup() {
  rm -f -- "$tmp_archive"
  rm -rf -- "$work"
}
trap cleanup EXIT

if [[ ${SKIP_IMAGE_BUILD:-0} != 1 ]]; then
  cp -- "$binary" "$work/registry"
  docker build -f "$repo/packaging/tls-groups/Dockerfile" -t "$image" "$work"
fi

platform=$(docker image inspect "$image" --format '{{.Os}}/{{.Architecture}}')
if [[ "$platform" != linux/amd64 ]]; then
  echo "Expected linux/amd64 image, got $platform" >&2
  exit 1
fi
local_hash=$(sha256sum "$binary" | cut -d ' ' -f 1)
image_hash=$(docker run --rm --network none --entrypoint sha256sum "$image" /bin/registry | cut -d ' ' -f 1)
if [[ "$local_hash" != "$image_hash" ]]; then
  echo "Image does not contain the specified Registry executable" >&2
  exit 1
fi

docker save "$image" | gzip -1 > "$tmp_archive"
gzip -t "$tmp_archive"
mv -- "$tmp_archive" "$archive"
(cd "$out" && sha256sum "$(basename "$archive")" > "$(basename "$archive").sha256")
echo "Created $archive"
