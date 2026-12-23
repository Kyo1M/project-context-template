#!/usr/bin/env bash
# sync-downstream.sh のテスト。一時フォルダに、版のタグを付けた仮のテンプレートと仮の下流を作って実行する。
# 使い方: template/test-sync.sh（全部通れば exit 0、1 つでも落ちれば exit 1）
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
sync="$here/sync-downstream.sh"
root="$(mktemp -d)" && [[ -d "$root" ]] || { echo '一時フォルダを作れませんでした' >&2; exit 2; }
trap 'rm -rf "${root:?}"' EXIT

# 実行する人の git の設定に左右されないようにする
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export TEMPLATE_ROOT="$root/template"
T="$TEMPLATE_ROOT"

# --- 仮のテンプレート ---
# AGENTS.md は 1〜9 行目を版ごとに直す。版: 2026.01.01 → 2026.01.01.2 → 2026.01.01.10
commit_version() { # $1: 版
  echo "$1" > "$T/.template-version"
  { printf '# CHANGELOG\n\n## %s テーマ %s\n\n変更 %s\n\n' "$1" "$1" "$1"; sed '1,2d' "$T/CHANGELOG.md" 2>/dev/null; } > "$T/cl.tmp"
  mv "$T/cl.tmp" "$T/CHANGELOG.md"
  git -C "$T" add -A && git -C "$T" commit -qm "$1" && git -C "$T" tag "v$1"
}
mkdir -p "$T/template" "$T/docs" "$T/scripts"
git init -q -b main "$T"
printf '%s\n' AGENTS.md CHANGELOG.md docs/guide.md docs/old.md scripts/package-lock.json > "$T/template/common-files.txt"
printf '%s\n' 1 2 3 4 5 6 7 8 9 > "$T/AGENTS.md"
echo 'guide 1' > "$T/docs/guide.md"
echo 'old 1' > "$T/docs/old.md"
echo '{"v":1}' > "$T/scripts/package-lock.json"
printf '# コメント\n.DS_Store\n' > "$T/.gitignore"
echo 'README template' > "$T/README.md"
commit_version 2026.01.01

printf '%s\n' 1 2-new 3 4 5 6 7 8 9 > "$T/AGENTS.md"
commit_version 2026.01.01.2

printf '%s\n' AGENTS.md CHANGELOG.md docs/guide.md docs/added.md scripts/package-lock.json > "$T/template/common-files.txt"
printf '%s\n' 1 2-new 3 4 5 6 7 8 9-new > "$T/AGENTS.md"
echo 'guide 2' > "$T/docs/guide.md"
echo 'added' > "$T/docs/added.md"
echo '{"v":2}' > "$T/scripts/package-lock.json"
printf '# コメント\n.DS_Store\nnode_modules/\n' > "$T/.gitignore"
commit_version 2026.01.01.10
git -C "$T" tag vtest
# タグより先の、まだ版になっていない変更（取り込まれてはいけない）
echo 'unreleased' > "$T/docs/guide.md"

# --- 道具 ---
D='' out='' rc=0 failed=0 passed=0 name=''
new_down() { # $1: 場合の名前  $2: 作った時点の版（既定 2026.01.01）
  name="$1"
  D="$root/down"
  rm -rf "${root:?}/down"
  mkdir "$D"
  git -C "$T" archive "v${2:-2026.01.01}" | tar -x -C "$D"
  rm -rf "${root:?}/down/template"
  echo 'README case' > "$D/README.md"
  git init -q -b main "$D"
  save
}
save() { git -C "$D" add -A && git -C "$D" commit -qm change; }
run() { rc=0; out="$("$sync" "$D" "$@" 2>&1)" || rc=$?; }
ok() { passed=$((passed + 1)); }
ng() {
  failed=$((failed + 1))
  echo "NG   ${name}: $1"
  printf '%s\n' "$out" | sed 's/^/       /'
}
want_rc() { if [[ "$rc" -eq "$1" ]]; then ok; else ng "終了コードが ${rc}（期待は $1）"; fi; }
want_out() { if grep -qF -- "$1" <<<"$out"; then ok; else ng "報告に「$1」が無い"; fi; }
want_no_out() { if grep -qF -- "$1" <<<"$out"; then ng "報告に「$1」がある"; else ok; fi; }
want_file() { if [[ "$(cat "$D/$1" 2>/dev/null)" == "$2" ]]; then ok; else ng "$1 の中身が異なる: $(cat "$D/$1" 2>&1)"; fi; }
want_same() { if git -C "$T" show "v$2:$1" | cmp -s - "$D/$1"; then ok; else ng "$1 が v$2 と異なる"; fi; }
want_clean() { if [[ -z "$(git -C "$D" status --porcelain)" ]]; then ok; else ng '下流が書き換わっている'; fi; }
# $1: 区分の見出しの先頭  $2: ファイル。その区分の一覧にファイルがあること
want_in() {
  local part
  part="$(awk -v head="## $1" 'index($0, "## ") == 1 { on = (index($0, head) == 1) } on' <<<"$out")"
  if grep -qF -- "- $2" <<<"$part"; then ok
  else ng "「$1」に $2 が無い"; fi
}
lines() { printf '%s\n' "$@"; }

# --- 9 章の表の場合 ---
new_down '新しい案件（何も直していない）'
run
want_rc 0; want_in 上書き AGENTS.md; want_in 上書き docs/guide.md; want_in 追加 docs/added.md
want_no_out '## マージ'; want_no_out '## 衝突'; want_no_out unreleased
for f in AGENTS.md CHANGELOG.md docs/guide.md docs/added.md scripts/package-lock.json; do want_same "$f" 2026.01.01.10; done
want_file .template-version 2026.01.01.10; want_file README.md 'README case'
want_out '## 2026.01.01.10 テーマ'; want_out '## 2026.01.01.2 テーマ'; want_no_out '## 2026.01.01 テーマ'

new_down '離れた行を直した'
lines 1 2 3 4 5-local 6 7 8 9 > "$D/AGENTS.md"; save; run
want_rc 0; want_in マージ AGENTS.md; want_out '+5-local'
want_file AGENTS.md "$(lines 1 2-new 3 4 5-local 6 7 8 9-new)"

new_down '間に変更の無い行が 1 行だけある'
lines 1 2 3 4-local 5 6 7 8 9 > "$D/AGENTS.md"; save; run
want_rc 0; want_file AGENTS.md "$(lines 1 2-new 3 4-local 5 6 7 8 9-new)"

new_down '隣り合う行を直した'
lines 1 2 3-local 4 5 6 7 8 9 > "$D/AGENTS.md"; save; run
want_rc 1; want_in 衝突 AGENTS.md
if grep -q '^<<<<<<< 下流' "$D/AGENTS.md"; then ok; else ng '衝突の印が無い'; fi

new_down '同じ行を別の文面に直した'
lines 1 2-local 3 4 5 6 7 8 9 > "$D/AGENTS.md"; save; run
want_rc 1; want_in 衝突 AGENTS.md; want_file .template-version 2026.01.01.10; want_same docs/guide.md 2026.01.01.10

new_down '同じ行を同じ文面に直した'
lines 1 2-new 3 4 5 6 7 8 9 > "$D/AGENTS.md"; save; run
want_rc 0; want_same AGENTS.md 2026.01.01.10

new_down '下流が新版と同じ'
echo 'guide 2' > "$D/docs/guide.md"; save; run
want_rc 0; want_no_out '- docs/guide.md'; want_same docs/guide.md 2026.01.01.10

new_down '増えた共通ファイルと同じパスに別のファイルがある'
echo mine > "$D/docs/added.md"; save; run
want_rc 1; want_in 衝突 'docs/added.md（基準なし'; want_file docs/added.md mine

new_down '共通ファイルが一覧から外れた'
run
want_rc 0; want_in テンプレートの共通ファイルから外れた docs/old.md; want_file docs/old.md 'old 1'

new_down '下流が共通ファイルを消している'
rm "$D/docs/guide.md"; save; run
want_rc 0; want_in 下流で削除済み docs/guide.md
if [[ ! -e "$D/docs/guide.md" ]]; then ok; else ng 'docs/guide.md が復元された'; fi

new_down 'CHANGELOG.md を消している'
rm "$D/CHANGELOG.md"; save; run
want_rc 0; want_same CHANGELOG.md 2026.01.01.10; want_no_out '- CHANGELOG.md'

new_down 'CHANGELOG.md を書き換えている'
echo mine > "$D/CHANGELOG.md"; save; run
want_rc 0; want_same CHANGELOG.md 2026.01.01.10; want_no_out '- CHANGELOG.md'

new_down 'package-lock.json を別々に変えた'
echo '{"v":"mine"}' > "$D/scripts/package-lock.json"; save; run
want_rc 1; want_in 衝突 scripts/package-lock.json; want_out 'npm install --prefix scripts'; want_file scripts/package-lock.json '{"v":"mine"}'

new_down '未コミットの変更がある'
echo x >> "$D/README.md"; run
want_rc 2; want_file .template-version 2026.01.01; want_same AGENTS.md 2026.01.01

new_down '.template-version が無い'
rm "$D/.template-version"; save; run
want_rc 2; want_clean; want_out '最初の合わせ込み'

new_down '.template-version の形が正しくない'
echo 2026.1.1 > "$D/.template-version"; save; run
want_rc 2; want_clean

new_down '基準の版のタグが無い'
echo 2025.12.31 > "$D/.template-version"; save; run
want_rc 2; want_clean; want_out v2025.12.31

new_down '--to に古い版を指定した' 2026.01.01.10
run --to 2026.01.01.2
want_rc 2; want_clean

new_down '--to に途中の版を指定した'
run --to 2026.01.01.2
want_rc 0; want_file .template-version 2026.01.01.2; want_same AGENTS.md 2026.01.01.2; want_same docs/guide.md 2026.01.01

new_down '下流の .gitignore に無い行'
run
want_out '- `node_modules/`'; want_no_out '- `.DS_Store`'; want_same .gitignore 2026.01.01

new_down '--dry-run（衝突なし）'
run --dry-run
want_rc 0; want_clean; want_in 上書き AGENTS.md

new_down '--dry-run（衝突あり）'
lines 1 2-local 3 4 5 6 7 8 9 > "$D/AGENTS.md"; save; run --dry-run
want_rc 1; want_clean; want_in 衝突 AGENTS.md

new_down '基準と新版が同じ' 2026.01.01.10
lines 1-local 2-new 3 4 5 6 7 8 9-new > "$D/AGENTS.md"; save; run
want_rc 0; want_clean; want_out '- AGENTS.md'; want_out '+1-local'; want_out '最新です'

# --- 表に無い場合 ---
new_down 'マージできない中身（バイナリ）なら何も書き換えない'
printf 'a\0b' > "$D/AGENTS.md"; save; run
want_rc 2; want_clean

new_down '共通ファイルがシンボリックリンク'
rm "$D/docs/guide.md"; ln -s ../README.md "$D/docs/guide.md"; save; run
want_rc 1; want_in 衝突 docs/guide.md; want_file README.md 'README case'

new_down 'リポジトリの中のフォルダを指定した'
D="$D/docs"; run; D="$root/down"
want_rc 2; want_clean

new_down '一覧から外れたファイルを下流が直している'
echo 'old local' > "$D/docs/old.md"; save; run
want_rc 0; want_in テンプレートの共通ファイルから外れた 'docs/old.md（下流の修正あり'; want_out '+old local'; want_file docs/old.md 'old local'

new_down 'テンプレートが変えていないファイルを下流が直した'
echo '{"v":"mine"}' > "$D/scripts/package-lock.json"; echo 'guide local' > "$D/docs/guide.md"; save; run --to 2026.01.01.2
want_rc 0; want_no_out '## マージ'; want_no_out '## 衝突'; want_out '+guide local'
want_file scripts/package-lock.json '{"v":"mine"}'; want_file docs/guide.md 'guide local'

new_down '途中のフォルダがシンボリックリンク'
mv "$D/docs" "$root/outside-$$"; ln -s "$root/outside-$$" "$D/docs"; save; run
want_rc 1; want_in 衝突 'docs/guide.md（docs がシンボリックリンク'
if [[ "$(cat "$root/outside-$$/guide.md")" == 'guide 1' ]]; then ok; else ng 'リポジトリの外のファイルが書き換わった'; fi

new_down '.template-version がシンボリックリンク'
mv "$D/.template-version" "$D/ver"; ln -s ver "$D/.template-version"; save; run
want_rc 2; want_clean

new_down 'git で追跡していないファイルがある'
git -C "$D" rm -q --cached CHANGELOG.md; echo CHANGELOG.md >> "$D/.gitignore"; echo mine > "$D/CHANGELOG.md"; save; run
want_rc 1; want_in 衝突 'CHANGELOG.md（git で追跡していない'; want_file CHANGELOG.md mine

new_down '未追跡のファイルを表示しない設定'
git -C "$D" config status.showUntrackedFiles no; echo mine > "$D/docs/added.md"; run
want_rc 2; want_file docs/added.md mine

new_down '--to が空'
run --to ''
want_rc 2; want_clean

if [[ "$(id -u)" -ne 0 ]]; then   # root は書き込み不可のファイルにも書けるので省く
  new_down '途中で書き込めなければ元に戻す'
  chmod 444 "$D/docs/guide.md"; run
  want_rc 2; want_clean; want_out '元に戻しました'

  new_down '.template-version に書き込めなければ元に戻す'
  chmod 444 "$D/.template-version"; run
  want_rc 2; want_clean
fi

# 一覧の末尾に改行が無い版（最後の行のファイルも取り込む）
printf '%s\n%s' "$(cat "$T/template/common-files.txt")" docs/last.md > "$T/template/common-files.txt"
echo last > "$T/docs/last.md"
commit_version 2026.01.02
new_down '一覧の末尾に改行が無い'
run
want_rc 0; want_in 追加 docs/last.md; want_file docs/last.md last

echo "通過 ${passed} 件、失敗 ${failed} 件"
[[ "$failed" -eq 0 ]]
