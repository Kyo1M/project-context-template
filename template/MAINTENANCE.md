# テンプレートの保守ガイド

テンプレートを直す人が読むガイドです。このテンプレートから作った案件を使うだけの人は読まなくて構いません（`template/` はセットアップで消えます）。

## 1. 直す順番

テンプレートのファイルは 3 つに分かれます。

| 区分 | ファイル |
|---|---|
| **共通**（テンプレートが正本。案件のリポジトリで、案件に合わせて直してもよい） | `AGENTS.md`、`CLAUDE.md`、`docs/guide/` の 3 本、`scripts/` の中身、`.github/workflows/lint.yml` |
| **案件**（初期の形だけを置き、案件が書き込む） | `PROJECT.md`、`README.md`、`docs/wiki/index.md`、`llms.txt`、`tasks/index.md`、`.gitignore`、`docs/` と `tasks/` の中身 |
| **テンプレート本体だけ**（セットアップで消すか差し替える） | `template/`、`LICENSE`、採用手順を書いた `README.md` |

- 正本を先に直し、転写先へ写す（2 章の表）。
- `AGENTS.md` には、どの案件でも毎回要る決まりと、依頼と読む先の対応表だけを置く。依頼ごとの手順と型はガイドに置く。
- 共通ファイルに、セットアップで案件の値に置き換える箇所（`{{...}}`）を置かない。`docs/guide/setup-guide.md` が、置き換える対象の文字列を説明として書くのはよい。
- ガイドの frontmatter の `date` には、テンプレートの改訂日を書く。
- 共通ファイルから、テンプレート本体だけのファイル（`template/`・`LICENSE`）へ Markdown のリンクを張らない。パスの文字列（バッククォート）で書く。案件のリポジトリにはリンク先が無く、リンク切れの検査で落ちるため。
- 公開リポジトリなので、ファイル・ブランチ名・commit・PR の題と本文に、案件名・クライアント名・人名を書かない（「下流」「案件のリポジトリ」と書く）。

## 2. 正本と転写先の表

同じ内容を意図して複数箇所に置くものは、正本を先に直してから転写先に写します。

| 正本 | 転写先 | 同期するとき |
|------|--------|--------------|
| `docs/guide/project-ops-guide.md` 2・3・4・7 節（タスクの管理方法・議事録の構成・ネクストアクション表・台帳・決定の判定・wiki 差分の範囲・保存前の確認・タスクファイルの型） | `tasks/index.md` の凡例／`AGENTS.md`「ディレクトリの選び方」の決定とタスクの行／`docs/wiki/index.md`「主な決定」の説明／`llms.txt`・`README.md`・`docs/guide/setup-guide.md` 5 章の説明 | 列・ID・状態の値・番号の規則・判定基準・行を追記する人を変えたとき |
| `docs/guide/` の 3 本の節の番号と、依頼ごとの手順（`docs/guide/project-ops-guide.md` 8 節など） | `AGENTS.md`「依頼と読む先」の表／`docs/guide/setup-guide.md` 4 章の表 | 節を増減・移動したとき、依頼に使う skill を変えたとき |
| `docs/guide/project-ops-guide.md` 8-6（`llms.txt` の構造） | `llms.txt` の初期の形 | 節や「運用ルール」の行を変えたとき |
| `docs/guide/data-definition-guide.md`（テーブル定義・指標の定義の型・wiki と `llms.txt` の行・初めて使うときに追加するもの） | `AGENTS.md`「ディレクトリの選び方」・命名規約・frontmatter スキーマ・「データの扱い」の要約／[Kyo1M/skills](https://github.com/Kyo1M/skills) の `table-definition/references/table-schema.md`・`metric-definition/references/metric-schema.md` | 項目・値の選択肢・書かないもの・一覧の列を変えたとき |
| `AGENTS.md`「frontmatter スキーマ」 | `scripts/lint-frontmatter.ts` の `VALID_TYPES`・`VALID_STATUSES`・`REQUIRED_FIELDS`／`README.md` の早見表 | type・status・必須フィールドを変えたとき |
| `AGENTS.md`「命名規約」 | `README.md` の早見表 | 名前の形を変えたとき |
| `AGENTS.md`「Git 運用ルール」 | `docs/guide/project-ops-guide.md` 1 節・2 節の確定の方法／`README.md`・`docs/guide/setup-guide.md` 5 章の Git の流れの説明 | 確認の回数・確定の方法を変えたとき |
| `AGENTS.md`「ディレクトリの選び方」 | `README.md`・`docs/guide/setup-guide.md` 5 章のディレクトリ構造／`docs/wiki/index.md`「歩き方」 | ディレクトリを増減したとき |
| `docs/guide/setup-guide.md` 1 章・2 章・4 章 | `README.md`「採用手順」「必要なもの」 | 聞く項目・手順・消すファイル・skill を変えたとき |
| `README.md`「日常運用フロー」 | `docs/guide/setup-guide.md` 5 章「日常の頼み方」 | 頼み方・出るものを変えたとき |
