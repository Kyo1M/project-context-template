#!/usr/bin/env bash
# 版の付け忘れを検査する。CI（.github/workflows/template.yml）が PR で実行する。手元でも実行できる。
# 使い方: template/check-version.sh
#   1. CHANGELOG.md の最初の版の見出しと .template-version が一致し、版の形に合っていること
#   2. 共通ファイル（template/common-files.txt）が最も新しい版のタグの内容と異なるなら、
#      .template-version がそのタグより新しい版になっていること
# 見つかった問題を表示して exit 1、無ければ exit 0。
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
. "$here/version.sh"
cd "$root"

status=0
ng() {
  echo "NG   $1"
  status=1
}

version="$(cat .template-version)"
heading="$(grep -m1 '^## ' CHANGELOG.md || true)"

if ! is_version "$version"; then
  ng ".template-version が版の形（YYYY.MM.DD か YYYY.MM.DD.n の 1 行）でない: ${version}"
  exit 1
fi
case "$heading" in
  "## ${version} "?*) echo "OK   CHANGELOG.md の最初の見出しと .template-version（${version}）" ;;
  *) ng "CHANGELOG.md の最初の見出しが「## ${version} <テーマ>」でない: ${heading}" ;;
esac

while IFS= read -r path; do
  [[ -z "$path" || -f "$path" ]] || ng "template/common-files.txt のファイルが無い: ${path}"
done < template/common-files.txt

latest="$(latest_version "$root")"
if [[ -z "$latest" ]]; then
  echo "OK   版のタグがまだ無いので、タグとの比較は省く"
  exit "$status"
fi

changed="$(
  { cat template/common-files.txt; git show "v${latest}:template/common-files.txt"; } | sort -u |
    while IFS= read -r path; do
      [[ -n "$path" ]] || continue
      if git cat-file -e "v${latest}:${path}" 2>/dev/null; then
        [[ -f "$path" ]] && git show "v${latest}:${path}" | cmp -s - "$path" || echo "$path"
      elif [[ -f "$path" ]]; then
        echo "$path"
      fi
    done
)"

version_order="$(version_key "$version")"
latest_order="$(version_key "$latest")"
if [[ "$version_order" < "$latest_order" ]]; then
  ng ".template-version（${version}）が、最も新しい版のタグ v${latest} より古い"
elif [[ -n "$changed" && "$version_order" == "$latest_order" ]]; then
  ng "共通ファイルが v${latest} から変わっているのに、版が上がっていない:"
  printf '%s\n' "$changed" | sed 's/^/       /'
else
  echo "OK   版（${version}）と、最も新しい版のタグ v${latest}"
fi
exit "$status"
