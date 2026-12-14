#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  printf 'Usage: %s [output-directory]\n' "${0##*/}"
  printf 'Build and smoke-test a Linux t3 runtime archive. Default output: release-cli/\n'
  exit 0
fi

case "$(uname -s):$(uname -m)" in
  Linux:x86_64) arch=x64; rust_target=x86_64-unknown-linux-gnu ;;
  Linux:aarch64) arch=arm64; rust_target=aarch64-unknown-linux-gnu ;;
  *) printf 'Build on Debian or Ubuntu x86_64 or ARM64.\n' >&2; exit 1 ;;
esac

for tool in node vp cargo patchelf dpkg-query; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf 'Required build tool is missing: %s\n' "$tool" >&2
    exit 1
  fi
done

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
output_dir=${1:-"$repo_root/release-cli"}
mkdir -p -- "$output_dir"
output_dir=$(cd -- "$output_dir" && pwd)
latest=t3-latest-linux-$arch.tar.gz
if [[ -e "$output_dir/$latest" && ! -L "$output_dir/$latest" ]]; then
  printf 'Expected a symlink at %s\n' "$output_dir/$latest" >&2
  exit 1
fi
cd -- "$repo_root"

node_version=$(node -p 'require("./package.json").engines.node')
with_node() {
  vp env exec --node "$node_version" "$@"
}

version=$(with_node node --input-type=module -e '
  import manifest from "./apps/server/package.json" with { type: "json" };
  import { resolveTaggedSourceVersion } from "./scripts/lib/tagged-source-version.ts";
  console.log(process.env.APP_VERSION?.trim() || resolveTaggedSourceVersion(process.cwd(), manifest.version));
')
if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+([-+][0-9A-Za-z.+-]+)?$ ]]; then
  printf 'Invalid CLI version: %s\n' "$version" >&2
  exit 1
fi
export APP_VERSION="$version"

staging_dir=$(mktemp -d "$output_dir/.t3-cli.XXXXXX")
trap 'rm -rf -- "$staging_dir"' EXIT

with_node vp run --filter t3 build
with_node node apps/server/scripts/cli.ts build-exe

cargo_target_dir=native/resource-monitor/target
cargo build --locked --release --manifest-path native/resource-monitor/Cargo.toml \
  --target "$rust_target" --target-dir "$cargo_target_dir"
install -D -m 755 "$cargo_target_dir/$rust_target/release/t3-resource-monitor" \
  "$staging_dir/resource-monitor/linux-$arch/t3-resource-monitor"

with_node node scripts/build-cli-archive.ts \
  --platform linux --arch "$arch" --version "$version" \
  --resource-monitor-dir "$staging_dir/resource-monitor" --output-dir "$staging_dir"

archive=t3-$version-linux-$arch.tar.gz
with_node node scripts/smoke-cli-archive.ts \
  --archive "$staging_dir/$archive" --expect-version "$version"

ln -s -- "./$archive" "$staging_dir/$latest"
mv -fT -- "$staging_dir/$archive" "$output_dir/$archive"
mv -fT -- "$staging_dir/$latest" "$output_dir/$latest"
printf 'Built %s\nUpdated %s -> %s\n' "$output_dir/$archive" "$output_dir/$latest" "$archive"
