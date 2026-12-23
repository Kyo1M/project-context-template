#!/usr/bin/env bash
# テンプレートの共通ファイル（template/common-files.txt）を、下流（このテンプレートから作った案件のリポジトリ）へ取り込む。
# 使い方: template/sync-downstream.sh <下流のパス> [--to <版>] [--dry-run]
#   --to <版>   取り込む版（既定は最も新しい版のタグ）
#   --dry-run   下流を書き換えず、報告だけを表示する
# 下流で直した箇所は 3 方向マージで残す。ブランチの作成・lint・commit はしない。手順は template/MAINTENANCE.md 4 章。
# ネットワークは使わないので、先にテンプレートのクローンで git pull を行う。
# 終了コード: 0 衝突なし / 1 衝突あり / 2 前提を満たさない・実行の失敗
# macOS の bash 3.2 で動く。テストは template/test-sync.sh（環境変数 TEMPLATE_ROOT で仮のテンプレートを渡す）。
set -Eeuo pipefail
# 想定していない失敗を、衝突（1）と取り違えないように 2 で終える
trap 'echo "エラー: 実行に失敗しました（${BASH_SOURCE[0]##*/}:${LINENO}）" >&2; exit 2' ERR

here="$(cd "$(dirname "$0")" && pwd)"
. "$here/version.sh"

die() {
  echo "エラー: $1" >&2
  exit 2
}
usage() {
  sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
}

# --- 引数 ---
down_arg='' to='' dry_run=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dry-run) dry_run=1 ;;
    --to) [[ $# -ge 2 && -n "$2" ]] || die '--to に版を指定してください'; to="$2"; shift ;;
    -*) die "分からない引数です: $1" ;;
    *) [[ -z "$down_arg" ]] || die '下流のパスは 1 つだけ指定してください'; down_arg="$1" ;;
  esac
  shift
done
[[ -n "$down_arg" ]] || { usage >&2; exit 2; }

template="$(cd "${TEMPLATE_ROOT:-$here/..}" && pwd -P)" || die 'テンプレートの場所が見つかりません'

# --- 前提の確認（ここから反映までは、下流を書き換えない） ---
down="$(cd "$down_arg" 2>/dev/null && pwd -P)" || die "下流のフォルダがありません: ${down_arg}"
top="$(git -C "$down" rev-parse --show-toplevel 2>/dev/null)" || die "下流が git リポジトリではありません: ${down}"
[[ "$(cd "$top" && pwd -P)" == "$down" ]] || die "下流はリポジトリのルートを指定してください: ${top}"
dirty="$(git -C "$down" status --porcelain --untracked-files=all)" || die '下流の git status に失敗しました'
[[ -z "$dirty" ]] || die '下流に未コミットの変更があります。commit するか退避してから実行してください'
[[ ! -L "$down/.template-version" ]] || die '下流の .template-version がシンボリックリンクです。通常のファイルにしてください'
[[ -f "$down/.template-version" ]] || die '下流に .template-version がありません。template/MAINTENANCE.md 5 章「最初の合わせ込み」を行ってください'
base="$(cat "$down/.template-version")"
is_version "$base" || die "下流の .template-version が版の形（YYYY.MM.DD か YYYY.MM.DD.n の 1 行）ではありません: ${base}"

if [[ -z "$to" ]]; then
  to="$(latest_version "$template")"
  [[ -n "$to" ]] || die 'テンプレートに版のタグがありません。テンプレートのクローンで git pull --tags を行ってください'
fi
is_version "$to" || die "--to の版の形が正しくありません（例: 2026.12.22）: ${to}"
for v in "$base" "$to"; do
  git -C "$template" rev-parse -q --verify "refs/tags/v${v}^{commit}" >/dev/null ||
    die "テンプレートに v${v} のタグがありません。テンプレートのクローンで git pull --tags を行ってください"
done
if [[ "$(version_key "$to")" < "$(version_key "$base")" ]]; then
  die "取り込む版（${to}）が、下流の版（${base}）より古いです"
fi

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp:?}"' EXIT
mkdir "$tmp/base" "$tmp/new" "$tmp/out"

in_version() { git -C "$template" cat-file -e "v$1:$2" 2>/dev/null; }
# $1: 版  $2: パス  $3: 書き出し先のフォルダ
extract() {
  mkdir -p "$(dirname "$3/$2")"
  git -C "$template" show "v$1:$2" > "$3/$2" || die "v$1 の $2 を読めませんでした"
}
common_list() {
  git -C "$template" show "v$1:template/common-files.txt" | awk 'NF'   # 空行を除き、末尾の改行を補う
}
# 触れないファイルなら、その理由を出す（リンクの先はリポジトリの外かもしれず、追跡していないファイルは git で戻せないため）
untouchable() { # $1: パス
  local p="$1"
  while [[ "$p" != . ]]; do
    if [[ -L "$down/$p" ]]; then
      echo "${p} がシンボリックリンク"
      return
    fi
    p="$(dirname "$p")"
  done
  [[ -e "$down/$1" ]] || return 0
  if [[ ! -f "$down/$1" ]]; then
    echo '通常のファイルではない'
  elif [[ -z "$(git -C "$down" ls-files -- "$1")" ]]; then
    echo 'git で追跡していない'
  fi
}
# $1: パス。基準と、取り込む前の下流の差分を出す
show_local_change() {
  echo "--- ${1}（v${base} からの下流の修正）"
  if [[ "$1" == scripts/package-lock.json ]]; then
    echo '（長いので差分は省略）'
  else
    diff -u "$tmp/base/$1" "$down/$1" | sed '1,2d' || true
  fi
  echo
}

common_list "$base" > "$tmp/base-list" || die "v${base} に template/common-files.txt がありません"
common_list "$to" > "$tmp/new-list" || die "v${to} に template/common-files.txt がありません"

# --- 新しい版が無いとき: 下流の修正だけを表示する ---
if [[ "$base" == "$to" ]]; then
  while IFS= read -r path; do
    extract "$base" "$path" "$tmp/base"
    why="$(untouchable "$path")"
    if [[ -n "$why" ]]; then
      echo "${path}（${why}）" >> "$tmp/local"
    elif [[ ! -f "$down/$path" ]]; then
      echo "${path}（下流に無い）" >> "$tmp/local"
    elif ! cmp -s "$tmp/base/$path" "$down/$path"; then
      echo "$path" >> "$tmp/local"
      show_local_change "$path" >> "$tmp/local-diff"
    fi
  done < "$tmp/new-list"
  if [[ -s "$tmp/local" ]]; then
    echo '## 下流の修正（共通ファイルのうち、基準の版と異なるもの）'
    sed 's/^/- /' "$tmp/local"
    echo
    [[ ! -s "$tmp/local-diff" ]] || cat "$tmp/local-diff"
  fi
  echo "最新です（v${base}）"
  exit 0
fi

# --- ファイルごとの判定（結果は一時フォルダに作る） ---
: > "$tmp/report"
report() { printf '%s\t%s\n' "$1" "$2" >> "$tmp/report"; }
use_new() {
  mkdir -p "$(dirname "$tmp/out/$1")"
  cp "$tmp/new/$1" "$tmp/out/$1"
}

while IFS= read -r path; do
  in_version "$to" "$path" || die "v${to} の一覧にある ${path} が、その版にありません"
  extract "$to" "$path" "$tmp/new"
  mine="$down/$path"

  why="$(untouchable "$path")"
  if [[ -n "$why" ]]; then
    report conflict "${path}（${why}ので触らない。手で合わせる）"
    continue
  fi
  if [[ "$path" == CHANGELOG.md ]]; then
    use_new "$path"
    continue
  fi
  if [[ -f "$mine" ]] && cmp -s "$mine" "$tmp/new/$path"; then
    continue
  fi
  if ! in_version "$base" "$path"; then
    if [[ -f "$mine" ]]; then
      report conflict "${path}（基準なし。新しく共通になったファイルと同じパスに、別の中身のファイルがある。触らない）"
    else
      use_new "$path"
      report added "$path"
    fi
    continue
  fi
  if [[ ! -f "$mine" ]]; then
    report deleted "$path"
    continue
  fi
  extract "$base" "$path" "$tmp/base"
  if cmp -s "$mine" "$tmp/base/$path"; then
    use_new "$path"
    report overwritten "$path"
    continue
  fi
  show_local_change "$path" >> "$tmp/local-diff"
  # テンプレートが変えていないなら、取り込むものは無い（下流の修正の一覧にだけ出す）
  if cmp -s "$tmp/base/$path" "$tmp/new/$path"; then
    continue
  fi
  if [[ "$path" == scripts/package-lock.json ]]; then
    report conflict "${path}（触らない。scripts/package.json を合わせたあと、npm install --prefix scripts で作り直す）"
    continue
  fi
  mkdir -p "$(dirname "$tmp/out/$path")"
  cp "$mine" "$tmp/out/$path"
  rc=0
  git merge-file -L 下流 -L "基準 v${base}" -L "新版 v${to}" \
    "$tmp/out/$path" "$tmp/base/$path" "$tmp/new/$path" || rc=$?
  if [[ "$rc" -eq 0 ]]; then
    report merged "$path"
  elif [[ "$rc" -le 127 ]]; then
    report conflict "${path}（衝突の印を書き込む。${rc} か所）"
  else
    die "${path} のマージに失敗しました。下流は書き換えていません"
  fi
done < "$tmp/new-list"

# --- 報告を作る（読み取りの失敗で途中まで反映されないように、反映より先に作る） ---
# $1: 区分  $2: 見出し
section() {
  local items
  items="$(awk -F '\t' -v kind="$1" '$1 == kind { print "- " $2 }' "$tmp/report")"
  [[ -z "$items" ]] || printf '## %s\n%s\n\n' "$2" "$items"
}

make_report() {
  if [[ "$dry_run" -eq 1 ]]; then
    echo "# 取り込みの報告（--dry-run。下流は書き換えていない）: v${base} → v${to}"
  else
    echo "# 取り込みの報告: v${base} → v${to}"
  fi
  echo
  section overwritten '上書き（下流で直していないファイル）'
  section merged 'マージ（下流の修正を残して取り込んだファイル）'
  section added '追加（新しく共通になったファイル）'
  section deleted '下流で削除済み（復元しない）'

  removed="$(grep -vxF -f "$tmp/new-list" "$tmp/base-list" || true)"
  if [[ -n "$removed" ]]; then
    echo '## テンプレートの共通ファイルから外れた（下流のファイルは消さない）'
    while IFS= read -r path; do
      note=''
      if [[ -z "$(untouchable "$path")" && -f "$down/$path" ]]; then
        extract "$base" "$path" "$tmp/base"
        if ! cmp -s "$tmp/base/$path" "$down/$path"; then
          note='（下流の修正あり。改名なら、新しいファイルへ手で移す）'
          show_local_change "$path" >> "$tmp/local-diff"
        fi
      fi
      echo "- ${path}${note}"
    done <<<"$removed"
    echo
  fi

  if in_version "$to" .gitignore; then
    extract "$to" .gitignore "$tmp/new"
    touch "$tmp/empty"
    mine="$down/.gitignore"
    [[ -f "$mine" ]] || mine="$tmp/empty"
    while IFS= read -r line || [[ -n "$line" ]]; do
      case "$line" in ''|'#'*) continue ;; esac
      grep -qxF -- "$line" "$mine" || echo "- \`${line}\`" >> "$tmp/ignore"
    done < "$tmp/new/.gitignore"
    if [[ -s "$tmp/ignore" ]]; then
      echo '## 下流の .gitignore に無い行（要るものを手で追加する）'
      cat "$tmp/ignore"
      echo
    fi
  fi

  if [[ -s "$tmp/local-diff" ]]; then
    echo '## 下流の修正（案件に関係なく使えるものは、テンプレートへ戻す）'
    echo
    cat "$tmp/local-diff"
  fi

  if [[ -f "$tmp/new/CHANGELOG.md" ]]; then
    echo "## v${base} より新しい CHANGELOG.md の節"
    echo
    show=0
    while IFS= read -r line || [[ -n "$line" ]]; do
      if [[ "$line" == '## '* ]]; then
        v="${line#\#\# }"
        v="${v%% *}"
        show=0
        if is_version "$v" && [[ "$(version_key "$v")" > "$(version_key "$base")" ]]; then show=1; fi
      fi
      [[ "$show" -eq 0 ]] || printf '%s\n' "$line"
    done < "$tmp/new/CHANGELOG.md"
    echo
  fi

  if grep -q '^conflict' "$tmp/report"; then
    conflicts=1
    section conflict '衝突（解消してから commit する）'
  else
    echo '衝突はありません'
  fi
}
conflicts=0
make_report > "$tmp/text"

# --- 下流への反映（書き込めなければ、書いた分を元に戻す） ---
put() { # $1: 書く中身のファイル  $2: パス
  if [[ -f "$down/$2" ]]; then
    mkdir -p "$(dirname "$tmp/backup/$2")"
    cp "$down/$2" "$tmp/backup/$2" || return 1
  fi
  echo "$2" >> "$tmp/written"
  mkdir -p "$(dirname "$down/$2")" && cp "$1" "$down/$2"
}
roll_back() {
  local path
  while IFS= read -r path; do
    if [[ ! -f "$tmp/backup/$path" ]]; then
      rm -f "${down:?}/${path:?}"   # 取り込みで新しく作ったファイル
    elif ! cmp -s "$tmp/backup/$path" "$down/$path"; then
      cp "$tmp/backup/$path" "$down/$path" || die "${path} を元に戻せませんでした。下流の git status を確認してください"
    fi
  done < "$tmp/written"
}
if [[ "$dry_run" -eq 0 ]]; then
  : > "$tmp/written"
  echo "$to" > "$tmp/version"
  (cd "$tmp/out" && find . -type f) | sed 's|^\./||' > "$tmp/out-list"
  while IFS= read -r path; do
    put "$tmp/out/$path" "$path" || { roll_back; die "${path} を書き込めませんでした。下流は元に戻しました"; }
  done < "$tmp/out-list"
  put "$tmp/version" .template-version || { roll_back; die '.template-version を書き込めませんでした。下流は元に戻しました'; }
fi

cat "$tmp/text"
exit "$conflicts"
