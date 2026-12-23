#!/usr/bin/env bash
# check-private-words.sh と check-version.sh のテスト。一時フォルダに仮のリポジトリを作って実行する。
# 使い方: template/test-checks.sh（全部通れば exit 0、1 つでも落ちれば exit 1）
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(mktemp -d)" && [[ -d "$root" ]] || { echo '一時フォルダを作れませんでした' >&2; exit 2; }
trap 'rm -rf "${root:?}"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

out='' rc=0 passed=0 failed=0
# $1: 場合の名前  $2: 期待する終了コード  $3: 報告にある文字列（空なら見ない）  $4...: 実行するもの
expect() {
  local name="$1" want="$2" text="$3"
  shift 3
  rc=0
  out="$("$@" 2>&1)" || rc=$?
  if [[ "$rc" -eq "$want" ]] && { [[ -z "$text" ]] || grep -qF -- "$text" <<<"$out"; }; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    echo "NG   ${name}: 終了コード ${rc}（期待は ${want}）、報告に「${text}」が要る"
    printf '%s\n' "$out" | sed 's/^/       /'
  fi
}

# --- check-private-words.sh（語はすべて架空） ---
words="$here/check-private-words.sh"
export PRIVATE_WORDS="$root/words.txt"
printf '\xEF\xBB\xBFHimitsu\r\n\n架空ガス\n' > "$PRIVATE_WORDS"   # BOM・CR・空行を含む一覧
P="$root/words-repo"
git init -q -b main "$P"
cd "$P" || exit 2
echo base > a.txt
git add -A && git commit -qm base && git update-ref refs/remotes/origin/main HEAD
reset() { git checkout -q main && git reset -q --hard origin/main && git clean -fdq; }

expect '語が無い' 0 '該当する語はありません' "$words"
echo HIMITSU >> a.txt; git add -A
expect 'ステージ済みの行（大文字）' 1 'a.txt: HIMITSU' "$words"
git config color.diff always; git config diff.noprefix true
expect '色と接頭辞の設定があっても見つける' 1 'a.txt: ' "$words"
git config --unset color.diff; git config --unset diff.noprefix
git commit -qm x; echo base > a.txt; git commit -qam y
expect '途中のコミットで入れて後で消した語' 1 'HIMITSU' "$words"
reset; echo 'ＨＩＭＩＴＳＵ' >> a.txt; git add -A
expect '全角の英字' 1 '' "$words"
reset; printf '架空カ\xE3\x82\x99ス\n' >> a.txt; git add -A   # 濁点の分かれた文字（NFD）
expect '濁点の分かれた文字' 1 '' "$words"
reset; printf 'x\0himitsu\n' > b.bin; git add -A
expect 'NUL を含むファイル' 1 'b.bin' "$words"
reset; printf 'x\0y\n' > b.bin; git add -A
expect 'テキストでないファイルは名前を表示する' 0 '- b.bin' "$words"
reset; echo '*.txt -diff' > .gitattributes; echo himitsu >> a.txt; git add -A
expect '.gitattributes で -diff のファイル' 1 'himitsu' "$words"
reset; echo x > 架空ガス.txt; git add -A
expect 'ファイルのパス' 1 'パス] 架空ガス.txt' "$words"
reset; git commit -q --allow-empty -m '架空ガスの件'
expect 'コミットメッセージ' 1 'メッセージ' "$words"
reset; GIT_AUTHOR_EMAIL=a@himitsu.example git commit -q --allow-empty -m x
expect '作者のメールアドレス' 1 '作者' "$words"
reset; git checkout -q -b fix-himitsu
expect 'ブランチ名' 1 'ブランチ名' "$words"
reset; echo 'himitsu の件' > 'draft=1.md'
expect '引数で渡したファイル（名前に = を含む）' 1 'himitsu' "$words" 'draft=1.md'
expect '無いファイル' 2 '' "$words" none.md
expect '語の一覧が無い' 2 '' env PRIVATE_WORDS="$root/none" "$words"
printf '\n \n' > "$root/empty"
expect '語の一覧が空' 2 '' env PRIVATE_WORDS="$root/empty" "$words"
git update-ref -d refs/remotes/origin/main
expect 'origin/main が無い' 2 '' "$words"

# --- check-version.sh ---
V="$root/version-repo"
mkdir -p "$V/template" "$V/scripts"
cp "$here/check-version.sh" "$here/version.sh" "$V/template/"
git init -q -b main "$V"
cd "$V" || exit 2
check="$V/template/check-version.sh"
release() { # $1: 版。節を上に追加して .template-version を書き換える
  echo "$1" > .template-version
  { printf '# CHANGELOG\n\n## %s テーマ\n\n' "$1"; sed '1,2d' CHANGELOG.md 2>/dev/null; } > cl.tmp
  mv cl.tmp CHANGELOG.md
}
back() { git reset -q --hard && git clean -fdq; }
printf '%s\n' AGENTS.md CHANGELOG.md scripts/a.ts > template/common-files.txt
echo 1 > AGENTS.md; echo 1 > scripts/a.ts; echo readme > README.md
release 2026.01.01
git add -A && git commit -qm 1

expect 'タグがまだ無い（最初の版）' 0 '比較は省く' "$check"
git update-ref refs/remotes/origin/main HEAD
echo x >> README.md; git add -A; git commit -qm 2
expect 'main の版のタグが無い' 1 'タグが無い' "$check"
git tag v2026.01.01 origin/main; git tag vtest
expect '共通でないファイルだけを変えた' 0 '' "$check"
echo 2 > AGENTS.md
expect '共通ファイルを変えて版を上げていない' 1 '版が上がっていない' "$check"
release 2026.01.01.2
expect '共通ファイルを変えて版を上げた' 0 '' "$check"
back; printf '%s\n' AGENTS.md CHANGELOG.md scripts/a.ts README.md > template/common-files.txt
expect '一覧だけを変えた' 1 'template/common-files.txt' "$check"
back; echo x > scripts/b.ts
expect '一覧に載せ忘れたファイル' 1 'scripts/b.ts' "$check"
back; printf '%s\n%s' "$(cat template/common-files.txt)" none.md > template/common-files.txt
expect '一覧のファイルが無い（末尾の改行なし）' 1 'none.md' "$check"
back; echo 2026.01.02 > .template-version
expect '見出しと .template-version が一致しない' 1 '最初の見出し' "$check"
back; sed 's/2026\.01\.01/2026.01.02/' CHANGELOG.md > cl.tmp; mv cl.tmp CHANGELOG.md; echo 2026.01.02 > .template-version
expect '前の版の見出しを書き換えた' 1 '前の版' "$check"
back; release 2025.12.31
expect 'タグより古い版' 1 'より古い' "$check"
back; release 2999.01.01
expect '先の日付の版' 1 '先の日付' "$check"
for v in 2026.13.01 2026.12.32 2026.1.1 2026.01.02.1; do
  back; release "$v"
  expect "版の形でない（${v}）" 1 '版の形' "$check"
done

echo "通過 ${passed} 件、失敗 ${failed} 件"
[[ "$failed" -eq 0 ]]
