#!/usr/bin/env bash
# Bumps third-party manifests only to releases that are at least `min_age_days` old, so a
# release that gets pulled or fixed within the first days never reaches `scoop update`.
# Scoop reads the `version` in the bucket, so holding it back is the cooldown.
# Config: .github/cooldown.json. Needs gh (GH_TOKEN) and jq. Writes manifests, never commits.
set -euo pipefail

cd "$(dirname "$0")/../.."
config=.github/cooldown.json
now=$(date +%s)

for app in $(jq -r 'keys[]' "$config"); do
  manifest="bucket/$app.json"
  repo=$(jq -r --arg a "$app" '.[$a].repo' "$config")
  days=$(jq -r --arg a "$app" '.[$a].min_age_days' "$config")
  prefix=$(jq -r --arg a "$app" '.[$a].tag_prefix' "$config")
  template=$(jq -r --arg a "$app" '.[$a].asset' "$config")
  current=$(jq -r .version "$manifest")

  # Newest stable release (the API lists newest first) that is old enough.
  tag=$(gh api "repos/$repo/releases?per_page=30" | jq -r --argjson cutoff "$((now - days * 86400))" '
    [.[] | select(.draft == false and .prerelease == false
                  and (.published_at | fromdateiso8601) <= $cutoff)] | first | .tag_name // empty')
  if [ -z "$tag" ]; then
    echo "$app: no stable release older than $days days"
    continue
  fi

  version=${tag#"$prefix"}
  # Only move forward: never downgrade a manifest that was bumped by hand.
  if [ "$version" = "$current" ] || [ "$(printf '%s\n%s\n' "$current" "$version" | sort -V | tail -1)" = "$current" ]; then
    echo "$app: $current is up to date (candidate $version)"
    continue
  fi

  asset=${template//\{version\}/$version}
  info=$(gh api "repos/$repo/releases/tags/$tag" | jq -c --arg n "$asset" '.assets[] | select(.name == $n)')
  url=$(jq -r '.browser_download_url // empty' <<< "$info")
  hash=$(jq -r '.digest // empty' <<< "$info")
  hash=${hash#sha256:}
  if [ -z "$url" ] || [ -z "$hash" ]; then
    echo "$app: $tag has no asset $asset with a sha256 digest, skipping" >&2
    continue
  fi

  # extract_dir may embed the version (zips with a versioned top folder).
  jq --arg v "$version" --arg c "$current" --arg u "$url" --arg h "$hash" \
    '.version = $v | .architecture["64bit"].url = $u | .architecture["64bit"].hash = $h
     | if .extract_dir then .extract_dir |= (split($c) | join($v)) else . end' \
    "$manifest" > "$manifest.tmp"
  mv "$manifest.tmp" "$manifest"
  echo "$app: $current -> $version"
done
