#!/usr/bin/env bash
# 公開してはいけない語（案件名・クライアント名・人名）が、これから公開するものに混ざっていないかを検査する。
# 使い方: template/check-private-words.sh             ステージ済みの差分、origin/main から先の全コミット、ブランチ名を検索する
#         template/check-private-words.sh <ファイル>...  そのファイルを検索する（コミットメッセージ・PR の題と本文の下書き用）
# 語の一覧は ~/.config/project-context-template/private-words.txt（1 行 1 語。公開しない。環境変数 PRIVATE_WORDS で変えられる）。
# 大文字と小文字、全角と半角、濁点の分かれた文字とそうでない文字は区別しない。
# 改行で分かれた語と、圧縮された形式（pptx・pdf・画像など）の中身は見つけられない。後者はファイル名を表示する。
# 終了コード: 0 該当なし / 1 該当あり / 2 検査できない（語の一覧が無い・空、origin/main が無いなど）
set -Eeuo pipefail
# 想定していない失敗を、該当あり（1）と取り違えないように 2 で終える
trap 'echo "エラー: 検査に失敗しました（${BASH_SOURCE[0]##*/}:${LINENO}）" >&2; exit 2' ERR

die() {
  echo "エラー: $1" >&2
  exit 2
}

list="${PRIVATE_WORDS:-$HOME/.config/project-context-template/private-words.txt}"
[[ -f "$list" ]] || die "語の一覧がありません: ${list}"

# 文字の形をそろえる（NFKC）。BOM・CR・NUL も除く
normalize() {
  perl -MEncode=decode,encode -MUnicode::Normalize=NFKC -ne \
    '$_ = decode("UTF-8", $_); s/[\x{FEFF}\r\0]//g; print encode("UTF-8", NFKC($_))'
}

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp:?}"' EXIT
# 空行を残すと全部の行に当たるので除く
normalize < "$list" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d' > "$tmp/words"
[[ -s "$tmp/words" ]] || die "語の一覧が空です: ${list}"

# 差分から、追加した行だけを「パス: 行」の形で取り出す
added_lines() {
  tr -d '\000' | LC_ALL=C awk '
    /^diff --git / { header = 1; file = ""; next }
    header && /^\+\+\+ / { file = substr($0, 5); sub(/^b\//, "", file); next }
    /^@@ / { header = 0; next }
    !header && /^\+/ { print file ": " substr($0, 2) }
  '
}
prefix() { # $1: 行の頭に付ける場所の名前
  LC_ALL=C awk -v name="[$1] " '{ print name $0 }'
}

: > "$tmp/target"
: > "$tmp/binary"
if [[ $# -gt 0 ]]; then
  for f in "$@"; do
    [[ -f "$f" ]] || die "ファイルがありません: ${f}"
    tr -d '\000' < "$f" | prefix "$(basename "$f")" >> "$tmp/target"
  done
else
  top="$(git rev-parse --show-toplevel 2>/dev/null)" || die 'git リポジトリの中で実行してください'
  cd "$top"
  git rev-parse -q --verify origin/main >/dev/null || die 'origin/main がありません。git fetch を行ってください'

  # 使う人の git の設定（色・外部の差分・接頭辞など）で行の形が変わらないようにする
  diff_of() { # $1: ステージ済みなら --cached、コミットならその ID  $2...: 追加の引数
    local target="$1"
    shift
    if [[ "$target" == --cached ]]; then
      git -c core.quotepath=off -c diff.noprefix=false -c diff.mnemonicPrefix=false diff --cached \
        --no-color --no-ext-diff --no-textconv --no-renames "$@"
    else
      git -c core.quotepath=off -c diff.noprefix=false -c diff.mnemonicPrefix=false show --format= --first-parent -m \
        --no-color --no-ext-diff --no-textconv --no-renames "$@" "$target"
    fi
  }
  search() { # $1: --cached かコミットの ID  $2: 場所の名前
    diff_of "$1" --text -U0 > "$tmp/diff"
    added_lines < "$tmp/diff" | prefix "$2" >> "$tmp/target"
    diff_of "$1" --name-only | prefix "$2・パス" >> "$tmp/target"
    diff_of "$1" --numstat | awk -F '\t' '$1 == "-" { print $3 }' >> "$tmp/binary"
  }

  search --cached ステージ
  git rev-list origin/main..HEAD > "$tmp/commits"
  while IFS= read -r c; do
    s="$(git rev-parse --short "$c")"
    search "$c" "$s"
    git show -s --no-color --format=%B "$c" | prefix "${s}・メッセージ" >> "$tmp/target"
    git show -s --no-color --format='%an <%ae>%n%cn <%ce>' "$c" | prefix "${s}・作者" >> "$tmp/target"
  done < "$tmp/commits"
  git rev-parse --abbrev-ref HEAD | prefix ブランチ名 >> "$tmp/target"
fi
normalize < "$tmp/target" > "$tmp/normalized"

if [[ -s "$tmp/binary" ]]; then
  echo '次のファイルはテキストでないので、中身を十分に検査できません。人が確認してください:'
  sort -u "$tmp/binary" | sed 's/^/- /'
fi
rc=0
grep -iF -f "$tmp/words" "$tmp/normalized" > "$tmp/hit" || rc=$?
case "$rc" in
  0) echo '公開してはいけない語が見つかりました:'; cat "$tmp/hit"; exit 1 ;;
  1) echo '該当する語はありません' ;;
  *) die '検索に失敗しました' ;;
esac
