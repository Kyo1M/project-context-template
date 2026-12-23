#!/usr/bin/env bash
# 版の付け忘れを検査する。CI（.github/workflows/template.yml）が PR と main への push で実行する。手元でも実行できる。
# 使い方: template/check-version.sh（先に git fetch --tags を行う）
#   1. CHANGELOG.md の最初の版の見出しと .template-version が一致し、版の形に合っていること（先の日付でないこと）
#   2. template/common-files.txt のファイルが全部あり、scripts/・docs/guide/ のファイルが一覧から漏れていないこと
#   3. main にある版のタグが付いていること
#   4. 共通ファイル（一覧の増減を含む）が最も新しい版のタグの内容と異なるなら、
#      .template-version がそのタグより新しい版になっていること
# 見つかった問題を表示して exit 1、無ければ exit 0。
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
. "$here/version.sh"
cd "$root"

list=template/common-files.txt
status=0
ng() {
  echo "NG   $1"
  status=1
}

# --- 1. 版の形と見出し ---
version="$(cat .template-version)"
heading="$(grep -m1 '^## ' CHANGELOG.md || true)"
if ! is_version "$version"; then
  ng ".template-version が版の形（YYYY.MM.DD か YYYY.MM.DD.n の 1 行。n は 2 以上）でない: ${version}"
  exit 1
fi
case "$heading" in
  "## ${version} "?*) echo "OK   CHANGELOG.md の最初の見出しと .template-version（${version}）" ;;
  *) ng "CHANGELOG.md の最初の見出しが「## ${version} <テーマ>」でない: ${heading}" ;;
esac
today="$(TZ=Asia/Tokyo date +%Y.%m.%d)"
if [[ "$(version_key "${version:0:10}")" > "$(version_key "$today")" ]]; then
  ng "版（${version}）が今日（${today}）より先の日付になっている"
fi

# --- 2. 共通ファイルの一覧 ---
while IFS= read -r path; do
  [[ -f "$path" ]] || ng "${list} のファイルが無い: ${path}"
done < <(awk 'NF' "$list")
while IFS= read -r path; do
  grep -qxF -- "$path" "$list" || ng "${path} が ${list} に無い（取り込まれない）"
done < <(git ls-files --cached --others --exclude-standard -- scripts docs/guide)

# --- 3. main の版のタグ ---
if [[ "$(git rev-parse -q --verify origin/main || true)" != "$(git rev-parse HEAD)" ]]; then
  released="$(git show origin/main:.template-version 2>/dev/null || true)"
  if [[ -n "$released" ]] && ! git rev-parse -q --verify "refs/tags/v${released}" >/dev/null; then
    ng "main の版 v${released} のタグが無いので比較できない（タグ付けの完了を待つか、git fetch --tags を行う）"
  fi
fi

# --- 4. 最も新しい版のタグとの比較 ---
latest="$(latest_version "$root")"
if [[ -z "$latest" ]]; then
  echo 'OK   版のタグがまだ無いので、タグとの比較は省く'
  exit "$status"
fi
grep -q "^## ${latest//./\\.} " CHANGELOG.md || ng "CHANGELOG.md に、前の版 ${latest} の節が無い（書き換えずに、上に新しい節を追加する）"

git show "v${latest}:${list}" > /dev/null || { ng "v${latest} に ${list} が無い"; exit 1; }
changed="$(
  { echo "$list"; awk 'NF' "$list"; git show "v${latest}:${list}" | awk 'NF'; } | sort -u |
    while IFS= read -r path; do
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
