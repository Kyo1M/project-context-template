# project-context-template

プロジェクトごとの情報（議事録・決定事項・タスク・思考メモ・恒久ナレッジ・クライアント説明資料・AI 壁打ち成果物）をまとめて置くための **GitHub Template Repository**。

人は普通の Markdown を直接書き、AI は `AGENTS.md`・`llms.txt`・トピック別の索引（トピックハブ）から関連ファイルをたどる。Karpathy の LLM-wiki の考え方と、llms.txt・AGENTS.md の規約を取り入れている。

---

## このテンプレートで得られること

案件が進むと、議事録・決定・タスクの状態が会議メモやチャット、個人の手元に散らばり、途中から加わった人や AI が「何が決まっていて、いま何が残っているか」を追えなくなる。このテンプレートから作ったリポジトリでは、次のことができる。

- 会議の文字起こしと議事メモを置いて頼むと、議事録・タスク台帳への追記・決定の案が毎回同じ型でそろう
- タスクの一覧と状態を `tasks/index.md` の 1 か所で確認できる
- AI が索引（`llms.txt`・wiki・トピックハブ）から関連ファイルをたどるので、「これまでの経緯」「いまの決定」「未解決論点」を毎回説明し直さずに聞ける
- 過去の議論の振り返りと、AI との壁打ちによる今後の方針の検討を、同じリポジトリの中で続けられる
- テンプレートを更新したら、始まっている案件にも、案件で直した箇所を残したまま取り込める
- 案件ごとに同じ構造のリポジトリをすぐ作れるので、案件をまたいでも置き場に迷わない

---

## 必要なもの

- `AGENTS.md` を読む AI コーディングエージェント（Claude Code・Codex など）
- lint を動かす場合は Node.js 20 以上
- 推奨 skill（任意）: `meeting-minutes` ほか（分析案件なら `table-definition`・`metric-definition` も）。無くても `AGENTS.md` と、そこが指すガイドの型だけで運用できる。一覧・出どころ・導入手順は `docs/guide/setup-guide.md` 4 章

---

## 採用手順（Use this template）

### 1. テンプレからリポジトリを生成

1. GitHub の本リポジトリページで **「Use this template」** ボタンをクリック
2. 新規リポジトリ名: `{project}-context` を推奨（例: `acme-onboarding-context`）
3. ローカルに `git clone`

### 2. 初期セットアップ（AI に任せる）

clone したディレクトリで **Claude Code（または好みの AI コーディングエージェント）を起動** し、次のように伝える:

> 「セットアップしたい」

AI は `docs/guide/setup-guide.md` の手順に従って:

1. プロジェクト名・概要・ステークホルダー・前提・進行・定例・案件固有の指示・初期トピックを聞き取る
2. `docs/wiki/index.md` / `llms.txt` / `tasks/index.md` のプレースホルダを置換し、聞き取った内容を wiki と `PROJECT.md` に書く
3. この `README.md` を案件用の版に差し替え、テンプレート本体だけのファイル（`template/`・`LICENSE`・`.github/workflows/template.yml`）を消す
4. 初期トピックハブを作成（指定があれば）
5. プレースホルダの残りと `scripts/` の lint を確認
6. 初回コミットをし、push の前に確認する

`AGENTS.md` を読み込めるエージェント（Claude Code / Cursor / Aider / Codex 等）なら、「セットアップしたい」と伝えるだけでこの手順に入る。AI を使わずに手で行う場合は、`docs/guide/setup-guide.md` 3 章を参照。

### 3. リポジトリ Settings（任意）

- Branch protection を main に設定し、`lint` Actions が通ることをマージの条件にする
- Settings → General の「Pull Requests」にある「Automatically delete head branches」を有効にし、マージしたブランチを GitHub から自動で消す（テンプレートから作ったリポジトリには引き継がれない）
- このテンプレ自体を再びテンプレ化したい場合のみ Settings → Template repository を有効化

### 4. 運用開始

最初の議事録は、会議を録音して作った文字起こし（`docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt`）と、会議中の議事メモ（`docs/minutes/_drafts/yyyymmdd_<topic>-memo.md`）を置いて始めるのがおすすめ。録音できない会議はメモだけでもよい。普段の頼み方は下の「日常運用フロー」、依頼ごとに AI が読む場所は `AGENTS.md` の「依頼と読む先」、型と手順の正本は `docs/guide/project-ops-guide.md` を参照。

---

## ディレクトリ構造（早見表）

```
docs/
├── minutes/        議事録（_drafts/ に文字起こしと議事メモ。定例ごとのサブフォルダ可）
├── decisions/      決定事項（ADR。前提・定義・対象範囲・体制を変える重い決定だけ）
├── memo/           思考メモ
├── wiki/
│   ├── index.md    プロジェクトの「いま」（目的・前提・進行・主な決定・未解決論点）と歩き方
│   └── topics/     トピック別の索引（トピックハブ）
├── guide/
│   ├── project-ops-guide.md  運用ガイド（議事録・タスク台帳・決定・wiki の型と、依頼ごとの手順の正本）
│   ├── data-definition-guide.md  データ定義のガイド（テーブル定義・指標の定義の型の正本。分析案件だけ）
│   └── setup-guide.md  セットアップガイド（初回の手順、推奨 skill と入れ方、案件用 README のひな形）
├── tables/         テーブル定義（1 論理テーブル 1 YAML。分析案件で初めて使うときに作る）
├── metrics/        指標の定義（1 指標 1 YAML。同上）
├── deliverables/   クライアント説明資料（スライドの pptx、レポート・ダッシュボードの HTML）
├── explorations/   AI 壁打ち成果物（主に HTML）
└── references/     受領資料の原本・md に変換する前の資料（中身は git で追跡しない）
tasks/
├── index.md        タスク台帳（タスクの一覧と状態の正本）
└── yyyymmdd_<slug>.md  分量のある要件・仕様（台帳の 1 行に収まらないものだけ）
scripts/            frontmatter の lint
llms.txt            LLM 向け全体索引
AGENTS.md           AI 向けの共通の運用ルール（毎回要る決まりと、依頼と読む先の対応表）
PROJECT.md          案件固有の指示と、共通の決まりの読み替え
CLAUDE.md           AGENTS.md と PROJECT.md を読み込む短いファイル
CHANGELOG.md        テンプレートの版ごとの変更点
.template-version   テンプレートの版
template/           テンプレート本体の保守ガイドと、更新を取り込むスクリプト（セットアップで消す）
```

「どこに何を書くか」の表は `AGENTS.md` の「ディレクトリの選び方」参照。

---

## 命名規約（早見表）

```
yyyymmdd_<kebab-case-slug>.{md,html}
```

- `20260517_onboarding-kickoff.md`
- `20260530_pricing-model-decision.md`
- `20260601_onboarding-report.html`

日本語タイトルは frontmatter `title:` に記載する（ファイル名は ASCII のみ）。

---

## frontmatter 規約（早見表）

`docs/` と `tasks/` の MD / HTML ファイルは先頭に以下の YAML を置く:

```yaml
---
type: minutes | decision | memo | wiki | task | deliverable | exploration | topic
title: <日本語タイトル>
date: "YYYY-MM-DD"
status: draft | active | superseded | archived | done | cancelled
topics: []
tags: []
derived_from: []     # 派生元ファイルへのリポジトリ相対パス
related: []
---
```

HTML はファイル先頭に同じ内容を HTML コメント (`<!-- --- ... --- -->`) で埋め込む。種別ごとの追加フィールドは `AGENTS.md` 参照。

---

## 日常運用フロー

| 状況 | やること |
|------|----------|
| 会議中 | 会議を録音し、要点・決定・気になった点を `docs/minutes/_drafts/yyyymmdd_<topic>-memo.md` にメモ |
| 会議後 | 録音の文字起こしを `docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt` として置き、Claude に「議事録化して」と依頼（`meeting-minutes` skill）→ `minutes/` に議事録、`tasks/index.md` に追記（会議で報告された着手・完了も反映）、重い決定だけ `decisions/` の案、`llms.txt` への追記、wiki の差分案 |
| タスクを整理・分解したい時 | Claude に「T-n を整理したい」と依頼 → 壁打ちで `tasks/yyyymmdd_<slug>.md` に要件・やること・完了条件、台帳の「詳細」列にリンク |
| タスクに着手した・終えた時 | `tasks/index.md` の状態を直す（完了は完了日を書いて完了節へ） |
| 会議外でタスクが出た時 | Claude に「タスクに追加して」と依頼 → AI が見せる行の案を承認すると、`tasks/index.md` の進行中節に入る（自分で 1 行追記してもよい。出典は `チャット`／`壁打ち`＋日付） |
| 分析で使うテーブル・指標の定義を残したい時 | Claude に「テーブル定義を整理したい」「指標の定義を整理したい」と依頼（`table-definition`・`metric-definition` skill）→ `docs/tables/`・`docs/metrics/` に 1 テーブル・1 指標 1 YAML、wiki の「データ」表・「用語」表に 1 行。型は `docs/guide/data-definition-guide.md` |
| 前提・定義・対象範囲・体制を変える決定をした時 | Claude に「ADR にして」と依頼 → `decisions/` にファイル生成、wiki「主な決定」表に 1 行 |
| 過去を振り返りたい時 | Claude に「`<topic>` の経緯を振り返って」と依頼 |
| 方針を考えたい時 | Claude に「`<topic>` を壁打ちしたい」と依頼 → `explorations/` に md か HTML で保存 |
| クライアント資料を作りたい時 | Claude に「`<topic>` のスライド作って」と依頼 → 構成 md を固めてから `deliverables/` に pptx を組む |

#### Git ワークフロー

`main` 直接ではなくブランチで作業する。AI に何かを依頼すると、ブランチを切り（`<type>/<yyyymmdd>-<slug>` 形式）、差分を確認して commit し、最初の push の前に 1 回だけ確認してから PR を作る。マージは依頼してから行う。詳細は `AGENTS.md` の「Git 運用ルール」セクション参照。

---

## 自動化（CI）

- **frontmatter lint**: `scripts/lint-frontmatter.ts` が必須フィールド・type 列挙値・ファイル名規約を検証
- **dead link 検出**: `lychee-action` が MD/HTML 内のリンク切れを検出（リポジトリ内のリンクだけ。外部の URL は対象外）

PR で frontmatter lint が落ちた場合は frontmatter かファイル名を、dead link 検出が落ちた場合はリンク先のパスを修正してから再 push。

---

## カスタマイズ

- **案件固有の指示**: 実数値を置いてよい範囲、呼び方、共通の決まりの読み替え（Git 運用・ファイルの置き場など）は `PROJECT.md` に書く。`AGENTS.md` と異なるときは `PROJECT.md` に従う
- **タスク管理**: 一覧と状態は `tasks/index.md`（台帳）に、分量のある要件は `tasks/yyyymmdd_<slug>.md` に置く。管理方法は `docs/guide/project-ops-guide.md` 3 節
- **外部のタスク管理ツールにつなぐ**: 既定では連携しない。GitHub Issue・Linear などで管理したい案件は、運用ガイド 7 節の 4 か所（wiki「タスクのツール」行・台帳と議事録の `登録先` 列・タスク登録の下書き）を書き換える。状態の正本は外部ツールになり、台帳は議事録作成時にその状態を写す
- **新規 skill 追加**: プロジェクト固有の skill は Claude Code なら `.claude/skills/<name>/`、Codex なら `.agents/skills/<name>/` に配置（両方で使うなら実体を片方に置き、もう片方は symlink）
- **`record-decision` / `retrospect-topic` の skill 化**: 運用ガイド 8 節の手順が固まり、複数プロジェクトで使い回したくなったら skill に切り出す

---

## テンプレートの更新を案件に取り込む・本体を直す

版ごとの変更点は [CHANGELOG.md](./CHANGELOG.md) にある。テンプレートのクローンで `git pull --tags` をしてから `template/sync-downstream.sh <案件のリポジトリのパス> --dry-run` を実行すると、取り込まれる内容を書き換えずに確認できる。取り込みの手順、直す順番、版の出し方は [template/MAINTENANCE.md](./template/MAINTENANCE.md) にある。

---

## 参考

- [Karpathy LLM-wiki gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)
- [llms.txt 規約](https://llmstxt.org/)
- [AGENTS.md 規約](https://agents.md/)

---

## ライセンス

[MIT](./LICENSE)
