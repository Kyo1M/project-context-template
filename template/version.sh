# shellcheck shell=bash
# 版の形・新旧の比較・版のタグの一覧。check-version.sh と sync-downstream.sh が読み込む（単体では実行しない）。
# macOS の bash 3.2 で動く書き方にする。

VERSION_RE='^[0-9]{4}\.[0-9]{2}\.[0-9]{2}(\.[0-9]+)?$'

is_version() {
  [[ "$1" =~ $VERSION_RE ]]
}

# 版を、文字列のまま新旧を比べられる形にする（2026.12.22 → 2026122200001、2026.12.22.10 → 2026122200010）
version_key() {
  local y m d n
  IFS=. read -r y m d n <<<"$1"
  printf '%s%s%s%05d' "$y" "$m" "$d" "$((10#${n:-1}))"
}

# $1: テンプレートのリポジトリ。版の形に合うタグのうち、最も新しい版を出す（無ければ何も出さない）
latest_version() {
  local tags tag
  tags="$(git -C "$1" tag --list 'v*' --sort=-v:refname)"
  while IFS= read -r tag; do
    if is_version "${tag#v}"; then
      echo "${tag#v}"
      return 0
    fi
  done <<<"$tags"
}
