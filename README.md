# project-context-template

プロジェクトごとの情報（議事録・決定事項・タスク・思考メモ・恒久ナレッジ・クライアント説明資料・AI 壁打ち成果物）を一元管理するための **GitHub Template Repository**。

人間は普通の Markdown を直接書き、LLM は `AGENTS.md` / `llms.txt` / トピックハブから全体を一括把握できる **二層構造** で運用する。Karpathy の LLM-wiki 思想と llms.txt / AGENTS.md 規約を取り込んでいる。

---

## このテンプレの目的

- プロジェクトごとに同じ構造のコンテキスト・リポジトリを即座に立ち上げる
- 会議の録音（文字起こし）と議事メモ → 議事録 → タスク台帳 / 決定事項の派生を一貫した規約で記録し、タスクの一覧と状態を 1 か所（`tasks/index.md`）で持つ
- LLM が「これまでの経緯」「現在の決定」「未解決論点」を一括把握できる索引層を備える
- 過去の議論の振り返りと AI 壁打ちによる今後の方針検討を、同じリポジトリ内で完結させる

---

## 必要なもの

- `AGENTS.md` を読む AI コーディングエージェント（Claude Code・Codex など）
- lint を動かす場合は Node.js 20 以上
- 推奨 skill（任意）: `meeting-minutes` ほか（分析案件なら `table-definition`・`metric-definition` も）。無くても `AGENTS.md` と、そこが指すガイドの型だけで運用できる。一覧・出どころ・導入手順は `AGENTS.md` の「推奨 skill 一覧」

---

## 採用手順（Use this template）

### 1. テンプレからリポジトリを生成

1. GitHub の本リポジトリページで **「Use this template」** ボタンをクリック
2. 新規リポジトリ名: `{project}-context` を推奨（例: `acme-onboarding-context`）
3. ローカルに `git clone`

### 2. 初期セットアップ（AI に任せる）

clone したディレクトリで **Claude Code（または好みの AI コーディングエージェント）を起動** し、こう伝えるだけ:

> 「セットアップしたい」

AI は `AGENTS.md` の「プロジェクト初期セットアップフロー」セクションに従って:

1. プロジェクト名・概要・ステークホルダー・前提・進行・定例・初期トピックを対話的にヒアリング
2. `AGENTS.md` / `README.md` / `docs/wiki/index.md` / `llms.txt` / `tasks/index.md` / `docs/guide/` の 2 本のガイドのプレースホルダを置換
3. 初期トピックハブを作成（指定があれば）
4. `scripts/` の lint を実行して整合性を確認
5. セットアップ用セクションの削除を提案
6. 初回コミット + push を提案

`AGENTS.md` を読み込めるエージェントなら自動的にこのフローを実行できます（Claude Code / Cursor / Aider / Codex 等）。

#### 手動セットアップ（AI を使わない場合）

`{{` で始まるプレースホルダを grep で検出し、各値を置換するだけ:

```bash
grep -r "{{" --include="*.md" --include="*.txt" --include="*.html" .
```

詳細は `AGENTS.md` の「プロジェクト初期セットアップフロー > 手動セットアップ」を参照。

### 3. リポジトリ Settings（任意）

- Branch protection を main に設定し、`lint` Actions の green を必須化
- このテンプレ自体を再びテンプレ化したい場合のみ Settings → Template repository を有効化

### 4. 運用開始

最初の議事録は、会議を録音して作った文字起こし（`docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt`）と、会議中の議事メモ（`docs/minutes/_drafts/yyyymmdd_<topic>-memo.md`）を置いて始めるのがおすすめ。録音できない会議はメモだけでもよい。普段の運用は `AGENTS.md` の「推奨ワークフロー」と、型の正本 `docs/guide/project-ops-guide.md` を参照。

---

## ディレクトリ構造（早見表）

```
docs/
├── minutes/        議事録（_drafts/ に文字起こしと議事メモ。定例ごとのサブフォルダ可）
├── decisions/      決定事項（ADR。前提・定義・対象範囲・体制を変える重い決定だけ）
├── memo/           思考メモ
├── wiki/
│   ├── index.md    プロジェクトの「いま」（目的・前提・進行・主な決定・未解決論点）と歩き方
│   └── topics/     トピック横串ハブ
├── guide/
│   ├── project-ops-guide.md  運用ガイド（議事録・タスク台帳・決定・wiki の型の正本）
│   └── data-definition-guide.md  データ定義のガイド（テーブル定義・指標の定義の型の正本。分析案件だけ）
├── tables/         テーブル定義（1 論理テーブル 1 YAML。分析案件で初めて使うときに作る）
├── metrics/        指標の定義（1 指標 1 YAML。同上）
├── deliverables/   クライアント説明資料（スライドの pptx、レポート・ダッシュボードの HTML）
├── explorations/   AI 壁打ち成果物（HTML 主軸）
└── references/     受領資料の原本・md に変換する前の資料（中身は git で追跡しない）
tasks/
├── index.md        タスク台帳（タスクの一覧と状態の正本）
└── yyyymmdd_<slug>.md  分量のある要件・仕様（台帳の 1 行に収まらないものだけ）
llms.txt            LLM 向け全体索引
AGENTS.md           LLM 運用契約（契約と要点）
CLAUDE.md           AGENTS.md を参照する短いリダイレクト
```

詳細と「どこに何を書くか」のフローチャートは `AGENTS.md` 参照。

---

## 命名規約（早見表）

```
yyyymmdd_<kebab-case-slug>.{md,html}
```

- `20260517_onboarding-kickoff.md`
- `20260530_pricing-model-decision.md`
- `20260601_onboarding-overview.html`

日本語タイトルは frontmatter `title:` に記載する（ファイル名は ASCII のみ）。

---

## frontmatter 規約（早見表）

すべての MD / HTML ファイルは先頭に以下の YAML を持つ:

```yaml
---
type: minutes | decision | memo | wiki | task | deliverable | exploration | topic
title: <日本語タイトル>
date: YYYY-MM-DD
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
| 会議後 | 録音の文字起こしを `docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt` として置き、Claude に「議事録化して」と依頼（`meeting-minutes` skill）→ `minutes/` に議事録、`tasks/index.md` に追記（会議で報告された着手・完了も反映）、重い決定だけ `decisions/` の案、`llms.txt`・wiki の差分案 |
| タスクを整理・分解したい時 | Claude に「T-n を整理したい」と依頼 → 壁打ちで `tasks/yyyymmdd_<slug>.md` に要件・やること・完了条件、台帳の「詳細」列にリンク |
| タスクに着手した・終えた時 | `tasks/index.md` の状態を直す（完了は完了日を書いて完了節へ） |
| 会議外でタスクが出た時 | `tasks/index.md` の進行中節に 1 行足す（出典 `チャット`／`壁打ち`＋日付） |
| 分析で使うテーブル・指標の定義を残したい時 | Claude に「テーブル定義を整理したい」「指標の定義を整理したい」と依頼（`table-definition`・`metric-definition` skill）→ `docs/tables/`・`docs/metrics/` に 1 テーブル・1 指標 1 YAML、wiki の「データ」表・「用語」表に 1 行。型は `docs/guide/data-definition-guide.md` |
| 何かを決めた時 | Claude に「ADR 化して」と依頼 → `decisions/` にファイル生成、wiki「主な決定」表に 1 行 |
| 過去を振り返りたい時 | Claude に「`<topic>` の経緯を振り返って」と依頼 |
| 方針を考えたい時 | Claude に「`<topic>` を壁打ちしたい」と依頼 → `explorations/` に HTML 出力 |
| クライアント資料を作りたい時 | Claude に「`<topic>` のスライド作って」と依頼 → 構成 md を固めてから `deliverables/` に pptx を組む |

#### Git ワークフロー

`main` 直接ではなくブランチで作業します。AI に何かを依頼すると、自動でブランチを切り（`<type>/<yyyymmdd>-<slug>` 形式）、コミットメッセージ案を提示 → ユーザー確認 → commit + push の流れで進めます。詳細は `AGENTS.md` の「Git 運用ルール」セクション参照。

---

## 自動化（CI）

- **frontmatter lint** — `scripts/lint-frontmatter.ts` が必須フィールド・type 列挙値・ファイル名規約を検証
- **dead link 検出** — `lychee-action` が MD/HTML 内のリンク切れを検出

PR でいずれかが落ちた場合は frontmatter を修正してから再 push。

---

## カスタマイズ

- **タスク管理**: 一覧と状態は `tasks/index.md`（台帳）、分量のある要件は `tasks/yyyymmdd_<slug>.md` で持つ。持ち方は `docs/guide/project-ops-guide.md` 3 節
- **外部のタスク管理ツールにつなぐ**: 既定では連携しない。GitHub Issue・Linear などで管理したい案件は、運用ガイド 7 節の 4 か所（wiki「タスクのツール」行・台帳と議事録の `登録先` 列・タスク登録の下書き）を書き換える。状態の正本は外部ツールになり、台帳は議事録作成時にその状態を写す
- **新規 skill 追加**: プロジェクト固有の skill は Claude Code なら `.claude/skills/<name>/`、Codex なら `.agents/skills/<name>/` に配置（両方で使うなら実体を片方に置き、もう片方は symlink）
- **`record-decision` / `retrospect-topic` の skill 化**: AGENTS.md の prose 指示が安定化し、複数プロジェクトで再利用したくなったら skill に昇格

---

## 参考

- [Karpathy LLM-wiki gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)
- [llms.txt 規約](https://llmstxt.org/)
- [AGENTS.md 規約](https://agents.md/)

---

## ライセンス

[MIT](./LICENSE)
