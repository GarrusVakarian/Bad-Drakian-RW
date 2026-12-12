#!/bin/bash
# Builds asset bundles with tools/asset_bundler.py and publishes them to the CDN:
#
#   <CDN_ROOT>/bundles/{icons,sounds}/<hash>.zip   shared pool, one file per bundle hash
#   <CDN_ROOT>/DD_MM_YYYY-HHMMSS-ID/manifest.json  what each deployment contains
#   <CDN_ROOT>/DD_MM_YYYY-HHMMSS-ID/resource_urls.json
#
# Bundles are content-addressed, so an unchanged bundle keeps the same URL across
# builds and clients never download it twice. After publishing, retain all builds
# on the retained dates and prune archives unreferenced by their manifests.
#
# Also writes resource_urls.json, which SSresource_preload reads at world init.
#
# Usage: deploy_asset_bundles.sh <game_dir>
#
# Environment overrides:
#   CDN_ROOT            webroot to publish into          (default: /var/www/cdn)
#   CDN_BASE_URL        public URL of CDN_ROOT           (required)
#   CDN_KEEP_DIRS       number of earlier deployment dates to retain (default: 7)
#   CHUNK_SIZE_MB       max bundle size, passed through  (default: 50)
#   RESOURCE_URLS_PATH  where to write the url list      (default: <game_dir>/config/resource_urls.json)
#                       Under TGS point it at Configuration/GameStaticFiles/config/resource_urls.json,
#                       since the deployment's own config/ is replaced by the static files symlink.

set -euo pipefail

game_dir="$(cd "${1:?game directory required}" && pwd)"

CDN_ROOT="${CDN_ROOT:-/var/www/cdn}"
CDN_BASE_URL="${CDN_BASE_URL:?CDN_BASE_URL must be set, e.g. https://cdn.example.com}"
CDN_KEEP_DIRS="${CDN_KEEP_DIRS:-7}"
CHUNK_SIZE_MB="${CHUNK_SIZE_MB:-50}"
RESOURCE_URLS_PATH="${RESOURCE_URLS_PATH:-$game_dir/config/resource_urls.json}"

CDN_BASE_URL="${CDN_BASE_URL%/}"
if [[ ! "$CDN_KEEP_DIRS" =~ ^[0-9]+$ ]]; then
	echo "CDN_KEEP_DIRS must be a nonnegative integer." >&2
	exit 1
fi
pool_dir="$CDN_ROOT/bundles"

staging="$(mktemp -d)"
incoming=""
lock_dir=""
cleanup() {
	if [[ -n "$incoming" ]]; then
		rm -rf -- "$incoming"
	fi
	rm -rf -- "$staging"
	if [[ -n "$lock_dir" ]]; then
		rmdir -- "$lock_dir"
	fi
}
trap cleanup EXIT

echo "Building asset bundles from $game_dir..."
python3 "$game_dir/tools/asset_bundler.py" \
	--root "$game_dir" \
	--output "$staging/bundles" \
	--chunk-size-mb "$CHUNK_SIZE_MB" \
	--no-staging

mkdir -p "$pool_dir"
# Serialize publication and pruning for this pool. After an abrupt shutdown,
# confirm the old job has stopped before removing the empty lock directory.
if ! mkdir "$CDN_ROOT/.bundle-deploy.lock"; then
	echo "Another bundle deployment holds the lock at $CDN_ROOT/.bundle-deploy.lock." >&2
	exit 1
fi
lock_dir="$CDN_ROOT/.bundle-deploy.lock"
timestamp="$(date +%d_%m_%Y-%H%M%S)"
incoming="$(mktemp -d "$CDN_ROOT/.incoming_${timestamp}_XXXXXX")"
version="$timestamp-${incoming##*_}"
target_dir="$CDN_ROOT/$version"
if [[ -e "$target_dir" ]]; then
	echo "Deployment already exists at $target_dir." >&2
	exit 1
fi

# Copy new archives into the pool. Same name means same content, so existing ones
# are left untouched; new ones go in under a temp name and are renamed into place.
echo "Publishing bundles to $pool_dir..."
added=0
while IFS= read -r -d '' archive; do
	rel="${archive#"$staging/bundles/"}"
	dst="$pool_dir/$rel"
	[ -f "$dst" ] && continue
	mkdir -p "$(dirname "$dst")"
	cp "$archive" "$dst.tmp"
	chmod a+r "$dst.tmp"
	mv "$dst.tmp" "$dst"
	added=$((added + 1))
done < <(find "$staging/bundles" -name '*.zip' -print0)
echo "$added new archives added"

echo "Writing $RESOURCE_URLS_PATH..."
mkdir -p "$(dirname "$RESOURCE_URLS_PATH")"
python3 - "$staging/bundles/manifest.json" "$staging/resource_urls.json" "$CDN_BASE_URL/bundles" "$version" <<'EOF'
import json
import sys

manifest_path, out_path, base_url, version = sys.argv[1:5]
with open(manifest_path, encoding="utf-8") as fh:
    manifest = json.load(fh)

result = {"version": version, "base_url": base_url + "/"}
# Icons first, then sounds: the order here is the order clients download in.
for category in ("icons", "sounds"):
    result[category] = [
        {"url": f"{base_url}/{bundle['archive']}", "size": bundle["total_size"]}
        for bundle in manifest["categories"].get(category, [])
    ]

with open(out_path, "w", encoding="utf-8") as fh:
    json.dump(result, fh, indent=2)
print(f"{len(result['icons'])} icon bundles, {len(result['sounds'])} sound bundles")
EOF
# Record this deployment after its bundles exist, then switch the server manifest.
cp "$staging/bundles/manifest.json" "$staging/resource_urls.json" "$incoming/"
chmod -R a+rX "$incoming"
mv "$incoming" "$target_dir"
incoming=""
cp "$staging/resource_urls.json" "$RESOURCE_URLS_PATH.tmp"
mv "$RESOURCE_URLS_PATH.tmp" "$RESOURCE_URLS_PATH"

echo "Pruning bundle pool..."
python3 - "$CDN_ROOT" "$pool_dir" "$version" "$CDN_KEEP_DIRS" <<'EOF'
from datetime import datetime
import json
from pathlib import Path
import re
import shutil
import sys

cdn_root, pool_dir = map(Path, sys.argv[1:3])
current_date = datetime.strptime(sys.argv[3][:10], "%d_%m_%Y").date()
keep_days = int(sys.argv[4])
deployment_name = re.compile(r"\d{2}_\d{2}_\d{4}(?:-\d{6}-[A-Za-z0-9]+)?")
builds = []
for directory in cdn_root.iterdir():
    manifest = directory / "manifest.json"
    if (
        not deployment_name.fullmatch(directory.name)
        or directory.is_symlink()
        or not manifest.is_file()
    ):
        continue
    try:
        build_date = datetime.strptime(directory.name[:10], "%d_%m_%Y").date()
    except ValueError:
        continue
    builds.append((build_date, manifest))

# Keep the current date and every build on each retained earlier date.
earlier = sorted({day for day, _ in builds if day < current_date}, reverse=True)
retained = set(earlier[:keep_days])
referenced = set()
expired = []
for day, manifest in builds:
    if day < current_date and day not in retained:
        expired.append(manifest.parent)
        continue
    # Validate every retained manifest before deleting any directories or archives.
    data = json.loads(manifest.read_text(encoding="utf-8"))
    for bundles in data["categories"].values():
        referenced.update(bundle["archive"] for bundle in bundles)

for directory in expired:
    print(f"Removing old build dir {directory}")
    shutil.rmtree(directory)

removed = 0
for directory in (pool_dir / "icons", pool_dir / "sounds"):
    if directory.is_symlink():
        continue
    for archive in directory.glob("*.zip"):
        if archive.is_file() and archive.relative_to(pool_dir).as_posix() not in referenced:
            archive.unlink()
            removed += 1
print(f"{len(referenced)} archives still referenced, {removed} removed")
EOF

echo "Asset bundles deployed: $CDN_BASE_URL/bundles/ (build $version)"
