---
type: wiki
title: セットアップガイド（初回の手順・推奨 skill・案件用 README のひな形）
date: "2026-12-23"
status: active
topics: []
tags: [guide]
summary: テンプレートから作ったリポジトリの初回セットアップの手順と、推奨 skill の出どころ・入れ方、案件用 README のひな形
---

# セットアップガイド

テンプレートからリポジトリを作った直後に、1 回だけ行う手順です。「セットアップしたい」と頼まれたら、AI は 1 章の項目を聞き取り、2 章の手順を順に行います。セットアップのあとも、このファイルは残します（4 章の skill の入れ方を後から見るため）。

| 知りたいこと | 読む章 |
|---|---|
| 何を用意しておけばよいか | 1 章 |
| AI に任せる手順 | 2 章 |
| 手で行う手順 | 3 章 |
| 推奨 skill の出どころと入れ方 | 4 章 |
| 案件用の README に何を書くか | 5 章 |

## 1. セットアップで聞くこと

資料（提案書・キックオフの資料など）があれば先に受け取り、読み取れた内容の確認から入ります。項目はまとめて聞いても、順に聞いても構いません。

| 項目 | 書く場所 |
|------|------|
| プロジェクト名 | `{{PROJECT_NAME}}` |
| プロジェクト概要（1〜3 行） | `{{PROJECT_SUMMARY}}` |
| 主要ステークホルダー（ロールと名前） | `{{STAKEHOLDERS}}`（箇条書き） |
| 前提（対象範囲・対象外・重要な制約） | `docs/wiki/index.md`「前提」 |
| 進行（現状・課題・体制・スケジュール） | `docs/wiki/index.md`「進行」表 |
| 定例（曜日・参加者）、議事録を作る人 | `docs/wiki/index.md`「進行」表 |
| タスクのツール（任意。既定は `なし（台帳のみ）`） | `docs/wiki/index.md`「進行」表 |
| 案件固有の指示（実数値を議事録・wiki に置いてよい範囲、共通の決まりの読み替え、呼び方、連絡の経路と外部の資料の置き場。無ければ「なし」と書く） | `PROJECT.md` |
| 初期トピック（任意） | `docs/wiki/topics/<slug>.md` |

聞き取れなかった項目は空欄のまま残し、`docs/wiki/index.md` の「未解決論点」に「〜を聞く」を 1 行置きます（「要確認」の空行を作らない）。任意の項目は、無ければ何も置きません。

## 2. AI が行う手順

始める前に、手順 8 のプレースホルダの検索を行います。何も出なければセットアップ済みなので、手順は行わず、その旨を伝えます（案件が追記した `README.md` を上書きしないため）。

1. **聞き取る。** 1 章の項目を聞く。
2. **プレースホルダを置き換える。** `{{TODAY}}` は当日の `YYYY-MM-DD`。

   | ファイル | 置き換えるもの |
   |---|---|
   | `docs/wiki/index.md` | `{{PROJECT_NAME}}`・`{{PROJECT_SUMMARY}}`・`{{STAKEHOLDERS}}`・`{{TODAY}}` |
   | `llms.txt` | `{{PROJECT_NAME}}`・`{{PROJECT_SUMMARY}}` |
   | `tasks/index.md` | `{{TODAY}}` |

3. **前提と進行を書く。** 聞き取った内容を `docs/wiki/index.md` の「前提」と「進行」表に書く。タスクのツールが `なし（台帳のみ）` 以外なら、`docs/guide/project-ops-guide.md` 7 節の書き換えも行い、手順 5 で作る README のタスクの行も「状態は外部ツールで直す」に合わせる。
4. **案件固有の指示を書く。** `PROJECT.md` の各節の（ ）の説明を、聞き取った内容に置き換える。無いと分かった節は「なし」と書き、まだ決まっていない節は空欄にして、1 章のとおり「未解決論点」に 1 行置く（説明や例を残すと、案件の決まりと読み違えるため）。
5. **README を差し替える。** `README.md` を、5 章のひな形から作った案件用の版に置き換える。
6. **テンプレート本体だけのファイルを消す。** `template/`、`LICENSE`、`.github/workflows/template.yml` を消す。`.template-version` は消さない（作った時点のテンプレートの版の記録で、更新を取り込むときに使う）。
7. **初期トピックハブを作る。** 指定があれば、`docs/guide/project-ops-guide.md` 8-5 の型で `docs/wiki/topics/<slug>.md` を作り、同じ節の手順 4 のとおり `llms.txt` と wiki に 1 行ずつ載せる。各節は見出しだけにし、型にある例のリンクの行は消す（中身が無いので、8-5 の承認は取らなくてよい）。
8. **確認する。** 次の 2 つを行い、問題があれば直してから次へ進む。
   - プレースホルダが残っていないこと（何も出なければよい）
     ```bash
     grep -n '{{' PROJECT.md README.md llms.txt docs/wiki/index.md tasks/index.md
     ```
   - lint が通ること
     ```bash
     npm ci --prefix scripts
     npm run lint --prefix scripts
     ```
9. **初回コミットをする。** `main` 上で行ってよい。
   ```bash
   git add -A
   git status
   git diff --cached
   ```
   生データ・外に出せない数値・関係のないファイルが混ざっていないことを確認してから commit する。
   ```bash
   git commit -m "Initialize project context for <プロジェクト名>"
   ```
   push は、ユーザーに確認してから `git push` で行う。
10. **最初の議事録の作り方を案内する。**

    > セットアップ完了です。最初の議事録は、会議の録音から作った文字起こし（`docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt`）と会議中の議事メモ（`docs/minutes/_drafts/yyyymmdd_<topic>-memo.md`）を置いて「議事録化して」と頼むと作れます。普段の頼み方は `README.md` と AGENTS.md の「依頼と読む先」の表、型と手順は `docs/guide/project-ops-guide.md` を参照してください。分析案件なら、使うテーブルの定義を `table-definition` skill、指標の計算方法を `metric-definition` skill で整理すると、集計の前提（粒度・キー・注意点、式・分子と分母・束ね方）が YAML と wiki に残ります（型は `docs/guide/data-definition-guide.md`）。
    >
    > GitHub の Settings では、main の保護（`lint` が通ることをマージの条件にする）と、「Automatically delete head branches」（マージしたブランチの自動削除）を設定しておくと便利です（任意）。

## 3. 手で行う場合

2 章の手順 2〜9 を手で行います。置き換えるプレースホルダは、次の検索で見つかります（リポジトリ全体を検索すると、このガイドの説明にも当たるため、5 ファイルに限ります）。

```bash
grep -n '{{' PROJECT.md README.md llms.txt docs/wiki/index.md tasks/index.md
```

## 4. 推奨 skill と入れ方

このリポジトリの運用で使うと便利な skill です。どの skill も、AGENTS.md と「型の正本」列のガイドから置き場と型を読んで動きます。

**skill が無くても運用できます。** AI は AGENTS.md の「依頼と読む先」の表が指すガイドに従って、議事録・台帳の追記・決定ファイル・wiki 差分・テーブル定義と指標の定義の YAML を同じ形で作ります。skill を入れると、手順（保存前の確認、承認してから反映するものの区別など）がぶれにくくなります。

| 区分 | skill | トリガー例 | 用途 | 型の正本 | 出どころ |
|------|-------|-----------|------|----------|----------|
| 中心 | `meeting-minutes` | 「議事録化して」「メモを整えて」 | `_drafts/` → 議事録 + 台帳追記 + 決定案 + `llms.txt` + wiki 差分 | `docs/guide/project-ops-guide.md` 2 節・4 節 | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 中心 | `grill-me` | 「壁打ちしたい」「論点を整理したい」「プランを精査して」 | 前提を疑う批判的壁打ち。論点整理 md を残す（手順は運用ガイド 8-3） | — | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 分析 | `table-definition` | 「テーブル定義を整理したい」「定義書を取り込んで」 | 分析案件だけ。使うテーブルを 1 論理テーブル 1 YAML（`docs/tables/`）と wiki「データ」表に整理する。置き場は初回実行時に承認後に追加 | `docs/guide/data-definition-guide.md` 2 章 | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 分析 | `metric-definition` | 「指標の定義を整理したい」「この指標の計算方法を残したい」 | 分析案件だけ。指標の式・分子と分母・母集団・束ね方を 1 指標 1 YAML（`docs/metrics/`）と wiki「用語」表に整理する。置き場は初回実行時に承認後に追加 | `docs/guide/data-definition-guide.md` 3 章 | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 設計・実装 | `brainstorming` | 「設計を固めたい」「方針を考えたい」 | 対話で要件と設計を固め `docs/superpowers/specs/` に設計書を作る（手順は運用ガイド 8-3。実装が完了したら削除） | — | [obra/superpowers](https://github.com/obra/superpowers) |
| 設計・実装 | `writing-plans` | 「実装プランを書いて」 | 設計書から実装計画を作る | — | [obra/superpowers](https://github.com/obra/superpowers) |
| 資料作成（任意） | `deck-outline` → `deck-critique` → `deck-pptx` | 「スライド作って」「説明資料を」「資料をレビューして」 | 構成 md → 批評 → pptx（手順は運用ガイド 8-4）。デザインは作者のデザインシステムなので、使う場合は自分の型に差し替える | — | [Kyo1M/skills](https://github.com/Kyo1M/skills) |

Kyo1M/skills の skill は [skills CLI](https://github.com/vercel-labs/skills) で入れられます（入れ先のエージェントは対話で選ぶ）。superpowers は元のリポジトリの導入手順に従ってください。

```bash
npx skills add Kyo1M/skills --list                     # 入っている skill の一覧
npx skills add Kyo1M/skills --skill meeting-minutes    # 1 つ選んで入れる
```

手で入れる場合は、skill のディレクトリ（`SKILL.md` を含むフォルダ）を Claude Code なら `~/.claude/skills/`、Codex なら `~/.agents/skills/` に置きます。

このリポジトリだけで使う skill は、Claude Code なら `.claude/skills/<name>/`、Codex なら `.agents/skills/<name>/` に置きます（両方で使うなら実体を片方に置き、もう片方は symlink にする）。

決定の記録・振り返り・トピックハブの更新・`llms.txt` の更新には skill が無く、運用ガイド 8 節の手順で行います。手順が固まった段階で skill に切り出すことを検討します。

## 5. 案件用 README のひな形

2 章の手順 5 で、次の内容を `README.md` に書き、`{{PROJECT_NAME}}` と `{{PROJECT_SUMMARY}}` を置き換えます。

````markdown
# {{PROJECT_NAME}}

{{PROJECT_SUMMARY}}

このリポジトリには、プロジェクトの情報（議事録・決定事項・タスク・思考メモ・恒久ナレッジ・クライアント説明資料・AI 壁打ち成果物）をまとめて置いています。

## 主なファイル

- [docs/wiki/index.md](./docs/wiki/index.md): プロジェクトの「いま」（目的・前提・進行・主な決定・未解決論点・直近更新）と歩き方。初めて読む人はここから
- [tasks/index.md](./tasks/index.md): タスク台帳（タスクの一覧と状態）
- [AGENTS.md](./AGENTS.md): AI 向けの共通の運用ルール
- [PROJECT.md](./PROJECT.md): この案件だけの指示と、共通の決まりの読み替え
- [docs/guide/project-ops-guide.md](./docs/guide/project-ops-guide.md): 運用ガイド（議事録・タスク台帳・決定・wiki の型と、依頼ごとの手順）

## ディレクトリ構造

```
docs/
├── minutes/        議事録（_drafts/ に文字起こしと議事メモ。定例ごとのサブフォルダ可）
├── decisions/      決定事項（ADR 形式。前提・定義・対象範囲・体制を変える重い決定だけ）
├── memo/           思考メモ・走り書き
├── wiki/
│   ├── index.md    プロジェクトの「いま」（目的・前提・進行・主な決定・未解決論点・直近更新）と歩き方
│   └── topics/     トピック別の索引（トピックハブ。種別をまたいで関連ファイルへのリンクをまとめる）
├── guide/
│   ├── project-ops-guide.md  運用ガイド（議事録・タスク台帳・決定・wiki の型と、依頼ごとの手順の正本）
│   ├── data-definition-guide.md  データ定義のガイド（テーブル定義・指標の定義の型の正本。分析案件だけ）
│   └── setup-guide.md  セットアップガイド（初回の手順、推奨 skill と入れ方）
├── tables/         テーブル定義（1 論理テーブル 1 YAML。分析案件で初めて使うときに作る）
├── metrics/        指標の定義（1 指標 1 YAML。同上）
├── deliverables/   クライアント向け説明資料（スライドの pptx、レポート・ダッシュボードの HTML）
├── explorations/   AI 壁打ち成果物・複数案比較・プロトタイプ（主に HTML）
└── references/     受領資料の原本・md に変換する前の資料（中身は git で追跡しない）
tasks/
├── index.md        タスク台帳（タスクの一覧と状態の正本）
└── yyyymmdd_<slug>.md  分量のある要件・仕様（1 タスク 1 ファイル。台帳の 1 行に収まらないものだけ）
scripts/            frontmatter の lint
llms.txt            LLM 向け全体索引（要約 + リンク集）
AGENTS.md           AI 向けの共通の運用ルール
PROJECT.md          この案件だけの指示
CLAUDE.md           AGENTS.md と PROJECT.md を読み込む短いファイル
CHANGELOG.md        テンプレートの版ごとの変更点（ここでは編集しない）
.template-version   取り込んだテンプレートの版（手で書き換えない）
```

## 日常の頼み方

| 状況 | やること |
|------|----------|
| 会議中 | 会議を録音し、要点・決定・気になった点を `docs/minutes/_drafts/yyyymmdd_<topic>-memo.md` にメモ |
| 会議後 | 録音の文字起こしを `docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt` として置き、AI に「議事録化して」と依頼 → `minutes/` に議事録、`tasks/index.md` に追記（会議で報告された着手・完了も反映）、重い決定だけ `decisions/` の案、`llms.txt` への追記、wiki の差分案 |
| タスクを整理・分解したい時 | AI に「T-n を整理したい」と依頼 → 壁打ちで `tasks/yyyymmdd_<slug>.md` に要件・やること・完了条件、台帳の「詳細」列にリンク |
| タスクに着手した・終えた時 | `tasks/index.md` の状態を直す（完了は完了日を書いて完了節へ） |
| 会議外でタスクが出た時 | AI に「タスクに追加して」と依頼 → AI が見せる行の案を承認すると、`tasks/index.md` の進行中節に入る（自分で 1 行追記してもよい。出典は `チャット`／`壁打ち`＋日付） |
| 分析で使うテーブル・指標の定義を残したい時 | AI に「テーブル定義を整理したい」「指標の定義を整理したい」と依頼 → `docs/tables/`・`docs/metrics/` に 1 テーブル・1 指標 1 YAML、wiki の「データ」表・「用語」表に 1 行 |
| 前提・定義・対象範囲・体制を変える決定をした時 | AI に「ADR にして」と依頼 → `decisions/` にファイル生成、wiki「主な決定」表に 1 行 |
| 過去を振り返りたい時 | AI に「`<topic>` の経緯を振り返りたい」と依頼 |
| 方針を考えたい時 | AI に「`<topic>` を壁打ちしたい」と依頼 → `explorations/` に md か HTML で保存 |
| クライアント資料を作りたい時 | AI に「`<topic>` のスライド作って」と依頼 → 構成 md を固めてから `deliverables/` に pptx を組む |

AI は作業ごとにブランチを切り、差分を確認して commit し、最初の push の前に 1 回だけ確認してから PR を作ります。マージは依頼してから行います（詳細は AGENTS.md の「Git 運用ルール」）。

## lint

frontmatter とファイル名を検査します（Node.js 20 以上）。PR では GitHub Actions が、lint とリポジトリ内のリンク切れの検査を自動で行います。

```bash
npm ci --prefix scripts    # 初回のみ
npm run lint --prefix scripts
```
````
