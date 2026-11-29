#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail

test "$(gh api "repos/$GITHUB_REPOSITORY/branches/main" --jq .commit.sha)" = "$GITHUB_SHA"
(cd dist && sha256sum -c SHA256SUMS)
tag="v$VERSION"
releases="repos/$GITHUB_REPOSITORY/releases"
printf 'Verifying release %s at %s\n' "$tag" "$GITHUB_SHA"
gh api --paginate "$releases?per_page=100" | jq -s --arg tag "$tag" \
  '[.[][] | select(.tag_name == $tag)]' > matches.json
if [[ $(jq length matches.json) == 0 ]]; then
  jq -n --arg tag "$tag" --arg sha "$GITHUB_SHA" --arg name "YoungLion Calendar $VERSION" \
    --rawfile body "docs/releases/$tag.md" \
    '{tag_name: $tag, target_commitish: $sha, name: $name, body: $body, draft: true}' |
    gh api --method POST "$releases" --input - > draft.json
else
  jq -e 'if length == 1 then .[0] else error("More than one matching release") end' matches.json > draft.json
fi
jq -e --arg sha "$GITHUB_SHA" '.draft and .target_commitish == $sha' draft.json
release_id=$(jq -er .id draft.json)
upload_url=$(jq -er '.upload_url | split("{")[0]' draft.json)
[[ "$upload_url" == "https://uploads.github.com/$releases/$release_id/assets" ]]

gh api --paginate "$releases/$release_id/assets?per_page=100" | jq -s 'add' > remote-assets.json
for path in dist/*; do
  name=$(basename "$path")
  digest=$(sha256sum -- "$path" | cut -d ' ' -f 1)
  remote=$(jq -r --arg name "$name" '.[] | select(.name == $name) | .digest' remote-assets.json)
  if [[ -z "$remote" ]]; then
    curl --fail-with-body --silent --show-error -X POST \
      -H "Authorization: Bearer $GH_TOKEN" -H 'Content-Type: application/octet-stream' \
      --data-binary "@$path" "$upload_url?name=$name" > /dev/null
  else
    [[ "$remote" == "sha256:$digest" ]]
  fi
  printf 'sha256:%s  %s\n' "$digest" "$name"
done > expected-assets.txt
sort -o expected-assets.txt expected-assets.txt
gh api --paginate "$releases/$release_id/assets?per_page=100" |
  jq -sr '.[][] | "\(if .state == "uploaded" then .digest else null end)  \(.name)"' | sort > uploaded-assets.txt
cmp expected-assets.txt uploaded-assets.txt
test "$(gh api "repos/$GITHUB_REPOSITORY/branches/main" --jq .commit.sha)" = "$GITHUB_SHA"
tag_ref=$(gh api "repos/$GITHUB_REPOSITORY/git/matching-refs/tags/$tag" \
  --jq ".[] | select(.ref == \"refs/tags/$tag\") | .ref")
test -z "$tag_ref"
gh api --method PATCH "$releases/$release_id" -F draft=false -f make_latest=true |
  jq -e --arg sha "$GITHUB_SHA" --arg tag "$tag" \
    'select((.draft | not) and .target_commitish == $sha and .tag_name == $tag) | .html_url'
