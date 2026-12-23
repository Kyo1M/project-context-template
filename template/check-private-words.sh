#!/usr/bin/env bash
# 公開してはいけない語（案件名・クライアント名・人名）が、これから公開するものに混ざっていないかを検査する。
# 使い方: template/check-private-words.sh             ステージ済みの差分、origin/main から先の全コミット、ブランチ名を検索する
#         template/check-private-words.sh <ファイル>...  そのファイルを検索する（コミットメッセージ・PR の題と本文の下書き用）
# 語の一覧は ~/.config/project-context-template/private-words.txt（1 行 1 語。公開しない。環境変数 PRIVATE_WORDS で変えられる）。
# 大文字と小文字は区別しない。バイナリの中身は検索できない（ファイルのパスは検索する）。
# 終了コード: 0 該当なし / 1 該当あり / 2 検査できない（語の一覧が無い・空、origin/main が無いなど）
set -euo pipefail

die() {
  echo "エラー: $1" >&2
  exit 2
}

list="${PRIVATE_WORDS:-$HOME/.config/project-context-template/private-words.txt}"
[[ -f "$list" ]] || die "語の一覧がありません: ${list}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# 空行を残すと全部の行に当たるので除く
tr -d '\r' < "$list" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d' > "$tmp/words"
[[ -s "$tmp/words" ]] || die "語の一覧が空です: ${list}"

# 差分から、追加した行だけを「パス: 行」の形で取り出す
added_lines() {
  awk '
    /^diff --git / { header = 1; file = ""; next }
    header && /^\+\+\+ / { file = substr($0, 5); sub(/^b\//, "", file); next }
    /^@@ / { header = 0; next }
    !header && /^\+/ { print file ": " substr($0, 2) }
  '
}

target="$tmp/target"
: > "$target"
if [[ $# -gt 0 ]]; then
  for f in "$@"; do
    [[ -f "$f" ]] || die "ファイルがありません: ${f}"
    awk '{ print "[" name ":" NR "] " $0 }' name="$(basename "$f")" "$f" >> "$target"
  done
else
  top="$(git rev-parse --show-toplevel 2>/dev/null)" || die 'git リポジトリの中で実行してください'
  cd "$top"
  git rev-parse -q --verify origin/main >/dev/null || die 'origin/main がありません。git fetch を行ってください'
  g() { git -c core.quotepath=off -c color.ui=false "$@"; }
  diff_opts='--no-ext-diff --no-renames'

  # diff_opts は空白で分けて渡す
  # shellcheck disable=SC2086
  {
    g diff --cached $diff_opts -U0 > "$tmp/diff"
    added_lines < "$tmp/diff" | sed 's/^/[ステージ] /'
    g diff --cached $diff_opts --name-only | sed 's/^/[ステージ・パス] /'
    git rev-list origin/main..HEAD > "$tmp/commits"
    while IFS= read -r c; do
      s="$(git rev-parse --short "$c")"
      g show --format= --first-parent -m $diff_opts -U0 "$c" > "$tmp/diff"
      added_lines < "$tmp/diff" | sed "s/^/[${s}] /"
      g show --format= --first-parent -m $diff_opts --name-only "$c" | sed "s/^/[${s}・パス] /"
      g show -s --format=%B "$c" | sed "s/^/[${s}・メッセージ] /"
    done < "$tmp/commits"
    git rev-parse --abbrev-ref HEAD | sed 's/^/[ブランチ名] /'
  } >> "$target"
fi

rc=0
grep -iF -f "$tmp/words" "$target" > "$tmp/hit" || rc=$?
case "$rc" in
  0) echo '公開してはいけない語が見つかりました:'; cat "$tmp/hit"; exit 1 ;;
  1) echo '該当する語はありません' ;;
  *) die '検索に失敗しました' ;;
esac
