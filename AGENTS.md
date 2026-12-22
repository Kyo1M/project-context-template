# {{PROJECT_NAME}} Context

このリポジトリは、{{PROJECT_NAME}} に関するプロジェクト情報（議事録・決定事項・タスク・思考メモ・恒久ナレッジ・クライアント説明資料・AI 壁打ち成果物）をまとめて置く **コンテキスト・リポジトリ** です。

人は通常の Markdown を直接書きます。AI はこの AGENTS.md と `llms.txt`、`docs/wiki/index.md`、トピック別の索引（`docs/wiki/topics/` のトピックハブ）から関連ファイルをたどります。

このファイルには運用ルールの要点だけを書きます。議事録・ネクストアクション表・タスク台帳・タスクファイル・決定ファイル・wiki 差分の **型の正本は `docs/guide/project-ops-guide.md`** です。`meeting-minutes` skill はそのガイドの型に従って動きます。タスクの一覧と状態はこのリポジトリの台帳で管理し、既定では GitHub Issue などの外部のタスク管理ツールとは連携しません（つなぐ場合は運用ガイド 7 節）。分析案件で使うテーブル定義・指標の定義の YAML の型の正本は `docs/guide/data-definition-guide.md` です。

---

## プロジェクト初期セットアップフロー

> このセクションは、テンプレからリポジトリが生成された直後の **初回セットアップ専用** です。セットアップ完了後はセクションごと削除してください（手順 5 で AI が提案します）。

### AI への起動条件

AI（Claude Code 等）は、以下のいずれかに該当する場合、ユーザーへ「初期セットアップを実施しましょうか？」と先に尋ねてください:

- `AGENTS.md` / `README.md` / `docs/wiki/index.md` / `llms.txt` / `tasks/index.md` / `docs/guide/project-ops-guide.md` / `docs/guide/data-definition-guide.md` の中に `{{PROJECT_NAME}}` `{{PROJECT_SUMMARY}}` `{{STAKEHOLDERS}}` `{{TODAY}}` 等のプレースホルダが残っている
- ユーザーが「セットアップしたい」「初期セットアップ」「setup」「初期化」等と発話

### セットアップ手順（AI が実行）

**1. ユーザーから以下を収集する**（まとめて or 順番に。資料があれば先に受け取り、読み取れた内容の確認から入る）:

| 項目 | 用途 |
|------|------|
| プロジェクト名 | `{{PROJECT_NAME}}` の置換値 |
| プロジェクト概要（1〜3 行） | `{{PROJECT_SUMMARY}}` の置換値 |
| 主要ステークホルダー | `{{STAKEHOLDERS}}` の置換値（ロール + 名前で箇条書き化） |
| 前提（対象範囲・対象外・重要な制約） | `docs/wiki/index.md`「前提」 |
| 進行（現状・課題・体制・スケジュール） | `docs/wiki/index.md`「進行」表 |
| 定例（曜日・参加者）、議事録を作る人 | `docs/wiki/index.md`「進行」表 |
| タスクのツール（任意。既定は `なし（台帳のみ）`。GitHub Issue・Linear などで管理するなら運用ガイド 7 節の書き換えも行う） | `docs/wiki/index.md`「進行」表 |
| 初期トピック（任意） | `docs/wiki/topics/<slug>.md` の作成対象 |

聞き取れなかった項目は空欄のまま残し、「未解決論点」に「〜を聞く」を 1 行置く（「要確認」の空行を作らない）。

**2. プレースホルダを置換する。** 対象ファイル:

- `AGENTS.md`（`{{PROJECT_NAME}}` `{{PROJECT_SUMMARY}}` `{{STAKEHOLDERS}}`。置換したら「プロジェクト概要」節の末尾の置換の注意書きを消す）
- `README.md`（タイトル等で参照していれば）
- `docs/wiki/index.md`（`{{PROJECT_NAME}}` `{{PROJECT_SUMMARY}}` `{{STAKEHOLDERS}}` `{{TODAY}}`。手順 1 の前提・進行の各行も埋める）
- `llms.txt`（`{{PROJECT_NAME}}` `{{PROJECT_SUMMARY}}`）
- `tasks/index.md`・`docs/guide/project-ops-guide.md`・`docs/guide/data-definition-guide.md`（`{{TODAY}}`）

`{{TODAY}}` は当日の `YYYY-MM-DD`。

**3. 初期トピックハブを作成（任意）。** 手順 1 で初期トピックが指定された場合のみ:

各 topic ごとに `docs/wiki/topics/<slug>.md` を作成。frontmatter:

```yaml
---
type: topic
slug: <slug>
title: <日本語タイトル>
summary: <1行サマリー>
date: <today>
status: active
topics: [<slug>]
tags: []
---
```

本文は以下の空テンプレ:

```markdown
# <日本語タイトル>

## 関連議事録
（後続の議事録 frontmatter で `topics: [<slug>]` を設定すると、このハブに追加されます）

## 決定事項
## 関連メモ
## クライアント説明資料
## 壁打ち / 探索
## タスク（要件ファイル）
## 未解決論点
```

**4. lint を実行して frontmatter が全て正常か確認する:**

```bash
npm install --prefix scripts   # 初回のみ
npm run lint --prefix scripts
```

エラーが出たら修正してから次へ。

**5. このセクション（`## プロジェクト初期セットアップフロー`）を `AGENTS.md` から削除する旨をユーザーに提案する。** 同意を得たら削除。

**6. 初回コミットを提案する:**

```bash
git add -A
git commit -m "Initialize project context for <PROJECT_NAME>"
git push
```

**7. ユーザーに案内する:**

> セットアップ完了です。最初の議事録は、会議の録音から作った文字起こし（`docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt`）と会議中の議事メモ（`docs/minutes/_drafts/yyyymmdd_<topic>-memo.md`）を置いて「議事録化して」と頼むと作れます。普段の運用は AGENTS.md の「推奨ワークフロー」と `docs/guide/project-ops-guide.md` を参照してください。分析案件なら、使うテーブルの定義を `table-definition` skill、指標の計算方法を `metric-definition` skill で整理すると、集計の前提（粒度・キー・注意点、式・分子と分母・束ね方）が YAML と wiki に残ります（型は `docs/guide/data-definition-guide.md`）。

### 手動セットアップ（AI を使わない場合）

上記 1〜2 を手作業で行う。対象プレースホルダは grep で検出可能:

```bash
grep -r "{{" --include="*.md" --include="*.txt" --include="*.html" .
```

---

## プロジェクト概要

> **{{PROJECT_NAME}}**
>
> {{PROJECT_SUMMARY}}

### ステークホルダー

{{STAKEHOLDERS}}

> 初期セットアップで `{{PROJECT_NAME}}` `{{PROJECT_SUMMARY}}` `{{STAKEHOLDERS}}` を実際の値に置換し、この注意書きを消してください。

---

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
│   ├── project-ops-guide.md  運用ガイド（議事録・タスク台帳・決定・wiki の型の正本）
│   └── data-definition-guide.md  データ定義のガイド（テーブル定義・指標の定義の型の正本。分析案件だけ）
├── tables/         テーブル定義（1 論理テーブル 1 YAML。分析案件で初めて使うときに作る）
├── metrics/        指標の定義（1 指標 1 YAML。同上）
├── deliverables/   クライアント向け説明資料（スライドの pptx、レポート・ダッシュボードの HTML）
├── explorations/   AI 壁打ち成果物・複数案比較・プロトタイプ（主に HTML）
└── references/     受領資料の原本・md に変換する前の資料（中身は git で追跡しない）
tasks/
├── index.md        タスク台帳（タスクの一覧と状態の正本）
└── yyyymmdd_<slug>.md  分量のある要件・仕様（1 タスク 1 ファイル。台帳の 1 行に収まらないものだけ）
llms.txt            LLM 向け全体索引（要約 + リンク集）
```

ディレクトリの選び方:

| 書きたいもの | 行き先 |
|--------------|--------|
| 会議の文字起こし・議事メモ | `docs/minutes/_drafts/`（中身は git で追跡しない。運用ガイド 2 節） |
| 整形された議事録 | `docs/minutes/`（定例が複数あれば `docs/minutes/<定例スラグ>/`） |
| 何かを決めた記録 | 議事録の「決定事項」。前提・定義・対象範囲・体制を変える決定だけ `docs/decisions/` |
| アイデア・問い・暫定的な思考 | `docs/memo/` |
| 恒久的に参照したいナレッジ | `docs/wiki/` |
| トピックごとの関連ファイルの索引（自動 or 手動） | `docs/wiki/topics/` |
| クライアントに見せる資料・スライド・レポート | `docs/deliverables/` |
| 複数案比較・インタラクティブ探索・壁打ち出力 | `docs/explorations/` |
| 受け取った資料の原本（PDF・スライド・文書、Notion などのコピー）、md に変換する前の資料 | `docs/references/`（lint 対象外。中身は `.gitignore` で除外し、手元にだけ置く。認証情報や個人名が入った資料が履歴に残らないようにするため。追跡したい案件は `.gitignore` の該当 2 行を消す）。要点は `docs/wiki/` などに md でまとめ、出典には元の置き場（Drive・Notion の名前やリンク）を書く。手元にしかないパスなので `derived_from`・`related` には入れない |
| 会議で出たアクション、会議外で出たタスク | `tasks/index.md`（台帳）。議事録作成時は AI が追記、会議外は人が 1 行追記する |
| 台帳の 1 行に収まらない要件・仕様 | `tasks/yyyymmdd_<slug>.md`（AI と壁打ちして作る。ワークフロー 3） |
| 分析で使うテーブルの定義、指標の計算方法（分析案件だけ） | `docs/tables/<slug>.yaml`・`docs/metrics/<slug>.yaml`（1 テーブル・1 指標 1 ファイル）。置き場は初めて使うときに追加する。型と追加するものは `docs/guide/data-definition-guide.md` |
| 設計書・実装計画（`brainstorming`・`writing-plans` skill の出力） | `docs/superpowers/`（superpowers の skill の既定の出力先。lint 対象外）。設計書に基づいて実装し、完了したら削除する（経緯は git 履歴と PR に残る） |

---

## 命名規約

すべてのコンテンツファイルは:

```
yyyymmdd_<kebab-case-slug>.{md,html}
```

- 日付プレフィックス: `yyyymmdd`（区切り無し 8 桁）。議事録・決定は会議日、タスクファイルは作成日
- セパレータ: `_`（日付とスラグの境界）
- スラグ: ASCII 英小文字 + 数字 + `-`（kebab-case）
- 日本語タイトルは frontmatter `title:` に記載する（ファイル名には入れない）
- 例外: `docs/wiki/index.md`・`docs/wiki/topics/<slug>.md`・`docs/guide/*.md`・`tasks/index.md`・`tasks/archive/<年>.md` は日付プレフィックス無し（長期的な集約ページのため）。`docs/tables/<slug>.yaml`・`docs/metrics/<slug>.yaml` も日付無し（`slug` は YAML の `name` と同じ）
- `docs/references/` は規約の対象外。受け取った日を頭に付け（`yyyymmdd_<元のファイル名>`）、元のファイル名は変えなくてよい。frontmatter も不要

例:
- `docs/minutes/20260517_onboarding-kickoff.md`
- `docs/decisions/20260520_tech-stack-nextjs.md`
- `tasks/20260528_onboarding-curriculum.md`
- `docs/deliverables/20260530_onboarding-report.html`

---

## frontmatter スキーマ

すべての MD ファイルは先頭に YAML frontmatter を置きます。HTML ファイルはファイル先頭に同じ内容を HTML コメントで埋め込みます。

### 共通必須フィールド

```yaml
---
type: minutes | decision | memo | wiki | task | deliverable | exploration | topic
title: 任意の日本語タイトル
date: "YYYY-MM-DD"   # 引用符付き（YAML が日付型に変換するのを防ぐ）
status: draft | active | superseded | archived | done | cancelled
topics: []           # トピックスラグの配列。docs/wiki/topics/<slug>.md と対応
tags: []             # 自由タグ
derived_from: []     # 派生元ファイルのリポジトリ相対パス（議事録 → 決定/タスク）
related: []          # 横の関連ファイル
---
```

`status` の使い分け: `minutes` は `draft` 始まり、`decision`・`wiki`・`task` は `active` 始まり。`superseded` は後の決定で置き換えた `decision`（古いファイルは消さない）と、置き換わった資料・タスク。`done` は台帳で完了にしたタスクのファイル（`meeting-minutes` skill が提案し、承認後に直す）。`cancelled` は見送ったタスクのファイル。

### HTML への埋め込み

```html
<!--
---
type: deliverable
title: オンボーディング機能 概要説明
date: "2026-05-30"
status: active
topics: [onboarding]
tags: []
derived_from: [docs/minutes/20260517_onboarding-kickoff.md]
related: []
audience: client
format: report
---
-->
<!DOCTYPE html>
...
```

### 種別ごとの追加フィールド

| type | 必須追加 | 任意追加 |
|------|----------|----------|
| `minutes` | `attendees: []`, `meeting_type: kickoff/review/sync/...` | `recording: path`, `transcript: path`（手元の `docs/minutes/_drafts/` の文字起こし。git で追跡しないので `derived_from` には入れない） |
| `decision` | — | `drivers: []`, `alternatives_considered: []`, `supersedes: []` |
| `task` | — | `assignee:`, `due:`, `priority: high/mid/low`, `parent_topic:`（担当・期限・状態の正本は `tasks/index.md`。ファイル側には書かなくてよい） |
| `memo` | — | `mood: explore/reflect/...` |
| `wiki` | `summary:` | `visual: path-to-html` |
| `topic` | `slug:`, `summary:` | `owner:` |
| `deliverable` | `audience: client/internal/...`, `format: slide/report/dashboard` | `source_prompt: path-or-inline` |
| `exploration` | `prompt: ...`, `outcome: open/promoted/discarded` | `promoted_to: path-to-decision` |

`tasks/index.md`（台帳）も `type: task` です。`docs/tables/`・`docs/metrics/` の YAML（`type: table`・`type: metric`）は frontmatter の無い YAML そのもので、このスキーマの外です（`type` の列挙にも lint の `VALID_TYPES` にも入れない。lint の対象外。型は `docs/guide/data-definition-guide.md`）。決定事項（ADR）本文は H2 で `## Context` `## Decision` `## Consequences` `## Alternatives Considered`（型は運用ガイド 4-4。別案がメモに無ければ `## Alternatives Considered` は省く）。

---

## データの扱い

- 生データ・個人情報・ID（顧客番号など）・認証情報（パスワード・API キーなど）はコミットしない。議事録・`docs/memo/`・wiki にも転記しない（議事メモに混ざっていたら転記せずその旨を伝える）。参加者・担当者の名前は書いてよい。
- 受け取った資料の原本は `docs/references/` に置く（中身は git で追跡しない）。
- テーブル定義・指標の定義の YAML には、値・ID・件数を書かない（閾値と区分の切れ目は書いてよい。`docs/guide/data-definition-guide.md`）。
- 実数値は、「プロジェクト固有の指示」に定めが無ければ議事録・wiki に転記しない。置く範囲は案件ごとにそこへ書く。
- コミット・共有の前に、生データや外に出せない数値が混ざっていないか確認する。

---

## Git 運用ルール

AI（Claude Code 等）がこのリポジトリでファイルを作成・編集するときのルールです。

### 基本原則

- **`main` で直接作業しない**。`main` は常に他ブランチからのマージ先として保つ
- **1 作業 = 1 ブランチ**（議事録作成、決定事項記録、wiki 更新、AGENTS 修正など、まとまった単位ごと）
- **コミットの区切りは skill 1 回の成果物**（`meeting-minutes` なら議事録・台帳・決定・`llms.txt`・wiki をまとめて 1 コミット）。同じセッションで続けてタスクファイルを作るとき、まだ push していなければ同じブランチ・同じ PR に含めてよい
- **議事録・台帳・決定・wiki の確定は PR の差分確認とマージで行う**（セルフマージ可）
- commit・push・マージ / PR の進め方（いつユーザーに確認するか）は下の「作業フロー」に従う

### ブランチ命名規約

```
<type>/<yyyymmdd>-<short-slug>
```

- `<type>` は frontmatter の `type` に揃える。`chore` は AGENTS.md / README.md / scripts 等の運用ファイル更新用。
  - `minutes` / `decision` / `memo` / `wiki` / `task` / `deliverable` / `exploration` / `chore`
- `<yyyymmdd>` は作業開始日
- `<short-slug>` は ASCII kebab-case（ファイル命名規約と同じ）

例:
- `minutes/20260517-onboarding-kickoff`
- `decision/20260520-tech-stack`
- `task/20260528-issue-batch`
- `chore/20260517-update-agents`

### 作業フロー（AI が毎回実行）

1. **ブランチ状態確認**
   ```bash
   git rev-parse --abbrev-ref HEAD
   ```
2. **`main` 上の場合**: `main` の更新を取り込んでから新ブランチへ
   ```bash
   git pull --ff-only
   git checkout -b <type>/<yyyymmdd>-<slug>
   ```
3. **作業実施**: ファイルの作成・編集
4. **lint 実行**（コンテンツファイルを変更した場合）:
   ```bash
   npm run lint --prefix scripts
   ```
5. **`git status` / `git diff --cached` を確認した上で、コミットメッセージ案をユーザーに提示**
   - 例: 「以下のメッセージで commit します。よろしいですか？\n\n`[minutes] Add onboarding kickoff (2026-05-17)`」
6. **ユーザー確認後に commit**
7. **push 提案**: 初回 commit は `git push -u origin <branch>`、以降の commit は区切りごとに `git push` を提案
8. **作業区切りでマージ / PR の希望を確認**: 「`main` に直接マージしますか？ それとも PR を作りますか？」を尋ね、依頼があるまで実行しない

### コミットメッセージ規約

- 1 行目（subject）: 60〜72 字以内の要約。日本語 / 英語どちらでも可。種別プレフィックス推奨（`[minutes]` / `[decision]` / `[task]` / `[wiki]` / `[chore]` 等）
- 2 行目: 空行
- 3 行目以降（body, 任意）: 変更理由・派生関係（`Derived-from: docs/minutes/...`）・補足

### 例外

- **初期セットアップ**（`プロジェクト初期セットアップフロー` セクション）はテンプレ生成直後の 1 回限りなので `main` 上で実行してよい。完了後は本ルールに従う
- **軽微な typo / 1 行修正** で、ユーザーが「`main` で直接修正して」とはっきり頼んだ場合のみ `main` 直接編集可

---

## AI との作業の進め方

- 依頼に関係するファイルだけを、索引（`llms.txt`・`docs/wiki/index.md`・トピックハブ）からたどって読む。一覧を見る目的でフォルダを順に開かない（トピックハブ・`llms.txt` の作り直しのように全体を読む依頼は除く）。AI はファイルを 1 つ開くたびに、それまでの会話をすべて読み直すため。
- 作業の区切り（コミット・PR まで済んだとき、作業の種類が変わるとき、会話が長くなったとき、同じ箇所の直しがまとまらないとき）では、引き継ぎ文（目的・読むファイルのパス・決まったこと・決まっていないこと・最初にやること。ファイルの中身は貼らずパスで書く）を添えて、新しい会話に切り替えるよう案内する。続けたいと言われたら、同じ理由では案内を繰り返さない。
- 資料・成果物の批評やレビューは、作った会話とは別の会話で行う（作った側の読み違いや判断を持ち込まないため）。

---

## 推奨ワークフロー

### 1. 議事録作成フロー

**会議中:**
- 会議を録音する。議事録の主な材料は、録音から作った文字起こし（会議ツールの自動文字起こし・AI 要約でよい）。会議が終わったら `docs/minutes/_drafts/yyyymmdd_<topic>-transcript.txt` 等で置く。
- 並行して `docs/minutes/_drafts/yyyymmdd_<topic>-memo.md` に要点をメモする。文字起こしに残りにくいこと（画面共有で見た資料や数字、その場の決定の念押し、自分の判断や気になった点、会議後の補足）を中心に書く。形式は自由（frontmatter は無くてよい。`_drafts/` は lint の対象外）。
- 録音できない会議はメモだけでよい。議事録はメモから作る。

**会議直後:**
- ユーザーが「議事録化して」「メモを整えて」と依頼したら、`meeting-minutes` skill を使用する。1 回の実行で、次の 5 つが出る。自動で反映するものと承認してから反映するものの区分は運用ガイド 2 節、型はすべて運用ガイド 4 節。
  - 議事録 `docs/minutes/yyyymmdd_<topic>.md`（文字起こしがあれば要点を文字起こしと照合してから、保存前に「保存前の確認」を 1 回だけ聞く。4-6）
  - タスク台帳 `tasks/index.md` への追記と、会議で報告された着手・完了の反映
  - 決定ファイルの案（前提・定義・対象範囲・体制を変える重い決定だけ。理由付き）
  - `llms.txt` の追記（Recent Minutes・Decisions）
  - `docs/wiki/index.md` の差分案（直近更新・進行・主な決定・未解決論点・用語）

**派生の判断:**
- タスクは台帳の行として残す（1 件 1 ファイルにしない）。分量のある要件・仕様が要るときだけ `tasks/yyyymmdd_<slug>.md` を作る（ワークフロー 3）。
- 議事録・台帳・決定・`llms.txt`・wiki をまとめて 1 コミットにし、PR で確定する。

### 2. 決定事項記録（record-decision 相当）

ユーザーが「これを決定として記録」「ADR にして」と依頼した場合、または議事録作成で重い決定と判定された場合:

1. `llms.txt` の「Decisions」（全件）と突き合わせ、同じ決定が既にあれば新規ファイルにせず「既存の決定ファイル `<パス>` の再確認」と伝える。内容が変わる決定なら、既存ファイルを `status: superseded` にして新しいファイルを作る
2. ファイル `docs/decisions/yyyymmdd_<slug>.md` を作成（型は運用ガイド 4-4。本文は `## Context` `## Decision` `## Consequences` `## Alternatives Considered`、`derived_from` に元議事録）
3. `docs/wiki/index.md`「主な決定」表に 1 行（日付・決定・効く先・出典）を差分案として出し、承認後に追記
4. `llms.txt` の「Decisions」に 1 行追記
5. 関連するトピックハブ（`docs/wiki/topics/<slug>.md`）に追記する（後述「トピックハブ更新」）

### 3. タスク管理（台帳・タスクファイル）

タスクの一覧と状態は `tasks/index.md`（台帳）で管理し、議事録のネクストアクション表は会議当日の記録として以後書き換えない。型は運用ガイド 3 節・4-3・4-7。wiki「進行」表の「タスクのツール」行が `なし（台帳のみ）` 以外の案件（GitHub Issue・Linear などで管理する案件）は、状態の正本が外部ツールになる。読み替えは運用ガイド 7 節。

| 場面 | やること |
|---|---|
| 会議で出たアクション | `meeting-minutes` skill が台帳に追記する（上記 1） |
| 会議外（チャット・壁打ち）で出たタスク | 人が台帳の進行中節に 1 行追記する（ID は通し番号の次、出典 `チャット`／`壁打ち`＋日付） |
| 着手・完了・見送り | 担当者が台帳の状態を直す（着手で `進行中`、完了は完了日を書いて完了節へ、見送りはタスク名の末尾に「（見送り）」を付けて完了節へ）。会議で報告されたものは議事録作成時にも AI が提案する |
| 「タスクを整理したい」「T-n を詳細化したい」「子タスクに分けたい」 | 下の手順で `tasks/yyyymmdd_<slug>.md` を作る |
| 「いま開いているタスクは？」 | 台帳の進行中節を読む |

タスクファイルを作る手順（AI が担当者と壁打ちする）:

1. 台帳の該当行・出典の議事録（そのテーマの「議事内容」）・`docs/wiki/index.md` の進行表を読む。同じテーマのタスクファイルが既にあれば、新規に作らず更新として進める。
2. 運用ガイド 4-7 の節（目的・背景・やること・完了条件・判断の観点・制約・未確定事項）を 1 問ずつ聞いて固める。根拠を添えた提案はしてよいが、未合意の「やること」「完了条件」を確定させない。議事録・会話に無い担当・期限・事実を作らない。
3. ファイルの全文を見せて承認を取ってから保存し、台帳の該当行の「詳細」列にリンクを追加する（行が無ければ進行中節に 1 行追記する）。
4. 「やること」を子タスクとして台帳に載せるかを聞き、載せる項目は子の行（親はこのファイルを指す行）を追加して、項目の末尾に `（T-n）` を付ける。

### 4. 振り返り（retrospect-topic 相当）

ユーザーが「`<topic>` について振り返りたい」「`<topic>` の経緯を教えて」と依頼した場合:

1. `docs/wiki/topics/<slug>.md` を起点に読み込む（無ければトピックハブ更新を先に行う）
2. ハブから参照されている関連ファイルを **時系列で** 読み込む（議事録 → 決定 → メモ → 成果物）。台帳の該当行も読む
3. 出力構成:
   ```markdown
   ## 経緯（時系列）
   - yyyy-mm-dd: 議事録 X（要点1行）
   - yyyy-mm-dd: 決定 Y（要点1行）

   ## これまでの主要な決定
   - ...

   ## 未解決論点
   - ...

   ## 次に壁打ちすべき論点候補
   - ...
   ```
4. 出力先（オプション）: `docs/explorations/yyyymmdd_<topic>-retrospective.html` として HTML 保存。会話内表示のみでも可。
5. 「未解決論点 X について壁打ちしますか？」と続けて尋ねる。

### 5. AI 壁打ち（brainstorming / grill-me）

ユーザーが「`<topic>` について壁打ちしたい」「方針を考えたい」と依頼した場合:

1. 前提を疑う深掘りなら `grill-me` skill、設計まで進めるなら `brainstorming` skill を起動
2. 関連ファイルを読む: `docs/wiki/index.md` + `docs/wiki/topics/<slug>.md` + 直近の関連議事録 / メモ
3. 探索結果は `docs/explorations/yyyymmdd_<slug>-brainstorm.{md,html}` に保存
   - frontmatter:
     ```yaml
     type: exploration
     prompt: <ユーザーの依頼概要>
     outcome: open    # 後で promoted / discarded に更新
     ```
4. 方針が定まったら「2. 決定事項記録」に進み、`exploration` の frontmatter を `outcome: promoted` + `promoted_to: docs/decisions/...` に更新する。壁打ちで出たタスクは台帳に 1 行追記する（出典 `壁打ち`＋日付）。

### 6. クライアント説明資料作成

ユーザーが「`<topic>` のスライド作って」「クライアント説明資料を」と依頼した場合:

1. 関連ファイルを読む: 関連議事録 / 決定事項 / wiki
2. `deck-outline` skill で構成 md を固め、`deck-critique` skill で批評してから、`deck-pptx` skill で pptx を組む。できた pptx も `deck-critique` で批評する（批評は作った会話とは別の会話で行う）
3. 出力: 構成 md は `docs/explorations/`（構成 md が正本）、pptx は `docs/deliverables/`（名前は deck-pptx の既定。git で追跡するかはプロジェクトで決める）
4. レポート・ダッシュボードを HTML で作るときは `docs/deliverables/yyyymmdd_<slug>-report.html` / `-dashboard.html` に置く
   - frontmatter（HTML コメント内）:
     ```yaml
     type: deliverable
     audience: client
     format: report    # ダッシュボードは dashboard
     derived_from: [docs/decisions/..., docs/minutes/...]
     source_prompt: <生成プロンプトの要約>
     ```
5. HTML は手で直さず、元の md を直して作り直し、見た目をレビューする。

### 7. トピックハブ更新

`docs/wiki/topics/<slug>.md` は、1 つのトピックに関わる議事録・決定・メモ・資料・タスクへのリンクを、種別をまたいでまとめたトピック別の索引（トピックハブ）。

ユーザーが「トピックハブを更新して」と依頼した場合、または新規ファイル commit 時に LLM が必要と判断した場合:

1. リポジトリ内の全ファイルから、frontmatter の `topics:` に `<slug>` を含むものを探す
2. `docs/wiki/topics/<slug>.md` を以下の構造で（再）生成:
   ```markdown
   ---
   type: topic
   slug: <slug>
   title: <日本語タイトル>
   summary: <1行サマリー>
   date: <最終更新日>
   status: active
   topics: [<slug>]
   tags: []
   ---

   # <日本語タイトル>

   ## 関連議事録
   - [yyyy-mm-dd <title>](../../minutes/yyyymmdd_xxx.md)
   - ...

   ## 決定事項
   - [yyyy-mm-dd <title>](../../decisions/yyyymmdd_xxx.md)
   - ...

   ## 関連メモ
   - ...

   ## クライアント説明資料
   - ...

   ## 壁打ち / 探索
   - ...

   ## タスク（要件ファイル）
   - ...

   ## 未解決論点
   - ...
   ```
3. `status: superseded` / `done` / `cancelled` のものは末尾の「過去」セクションへ移動する。

### 8. llms.txt 更新

`llms.txt` はリポジトリ全体の LLM 向け索引（[llmstxt.org](https://llmstxt.org/) 規約）。議事録作成時は `meeting-minutes` skill が追記する。ユーザーが「llms.txt を更新して」と依頼した場合:

1. リポジトリ内の全コンテンツファイルを探す
2. 種別ごとにファイルパス + 1〜2行サマリー（title + 要点）をまとめる
3. `llms.txt` を以下の構造で生成:
   ```
   # <PROJECT_NAME> Context

   <PROJECT_SUMMARY>

   ## 運用ルール
   - [AGENTS.md](./AGENTS.md): ...
   - [docs/guide/project-ops-guide.md](./docs/guide/project-ops-guide.md): ...

   ## Wiki
   - [docs/wiki/index.md](./docs/wiki/index.md): <summary>

   ## Data（docs/tables/ があるときだけ）
   - [docs/tables/<slug>.yaml](./docs/tables/<slug>.yaml): <title>（<粒度>）

   ## Metrics（docs/metrics/ があるときだけ）
   - [docs/metrics/<slug>.yaml](./docs/metrics/<slug>.yaml): <title>（<1 行の式>）

   ## Topics
   - [docs/wiki/topics/xxx.md](./docs/wiki/topics/xxx.md): <title>（<summary>）

   ## Decisions（全件）
   - [docs/decisions/yyyymmdd_xxx.md](./docs/decisions/yyyymmdd_xxx.md): <決定の要旨>

   ## Recent Minutes（直近 5 件程度）
   - [docs/minutes/yyyymmdd_xxx.md](./docs/minutes/yyyymmdd_xxx.md): <会議名と要点>

   ## Deliverables
   - ...

   ## Open Tasks
   - [tasks/index.md](./tasks/index.md): タスク台帳（個別列挙しない）
   ```

### 9. テーブル定義・指標の定義（分析案件だけ）

ユーザーが「テーブル定義を整理したい」「定義書を取り込んで」「指標の定義を整理したい」「この指標の計算方法を残したい」と依頼した場合は、`table-definition`・`metric-definition` skill を使う。skill が無いときは `docs/guide/data-definition-guide.md` を読み、2 章（テーブル）・3 章（指標）の「作る流れ」に従う。置き場が無ければ、同じガイドの 4 章のものを承認後に追加する。

---

## 推奨 skill 一覧

このリポジトリの運用で使うと便利な skill とトリガーです。どの skill も、この AGENTS.md と「型の正本」列のガイドから置き場と型を読んで動きます。

**skill が無くても運用できます。** AI はこの AGENTS.md の推奨ワークフローと「型の正本」列のガイドに従って、議事録・台帳の追記・決定ファイル・wiki 差分・テーブル定義と指標の定義の YAML を同じ形で作ります。skill を入れると、手順（保存前の確認、承認してから反映するものの区別など）がぶれにくくなります。

| 区分 | skill | トリガー例 | 用途 | 型の正本 | 出どころ |
|------|-------|-----------|------|----------|----------|
| 中心 | `meeting-minutes` | 「議事録化して」「メモを整えて」 | `_drafts/` → 議事録 + 台帳追記 + 決定案 + `llms.txt` + wiki 差分（ワークフロー 1） | `docs/guide/project-ops-guide.md` 4 節 | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 中心 | `grill-me` | 「壁打ちしたい」「論点を整理したい」「プランを精査して」 | 前提を疑う批判的壁打ち。論点整理 md を残す（ワークフロー 5） | — | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 分析 | `table-definition` | 「テーブル定義を整理したい」「定義書を取り込んで」 | 分析案件だけ。使うテーブルを 1 論理テーブル 1 YAML（`docs/tables/`）と wiki「データ」表に整理する。置き場は初回実行時に承認後に追加 | `docs/guide/data-definition-guide.md` 2 章 | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 分析 | `metric-definition` | 「指標の定義を整理したい」「この指標の計算方法を残したい」 | 分析案件だけ。指標の式・分子と分母・母集団・束ね方を 1 指標 1 YAML（`docs/metrics/`）と wiki「用語」表に整理する。置き場は初回実行時に承認後に追加 | `docs/guide/data-definition-guide.md` 3 章 | [Kyo1M/skills](https://github.com/Kyo1M/skills) |
| 設計・実装 | `brainstorming` | 「設計を固めたい」「方針を考えたい」 | 対話で要件と設計を固め `docs/superpowers/specs/` に設計書（ワークフロー 5。実装が完了したら削除） | — | [obra/superpowers](https://github.com/obra/superpowers) |
| 設計・実装 | `writing-plans` | 「実装プランを書いて」 | 設計書から実装計画を作る | — | [obra/superpowers](https://github.com/obra/superpowers) |
| 資料作成（任意） | `deck-outline` → `deck-critique` → `deck-pptx` | 「スライド作って」「説明資料を」「資料をレビューして」 | 構成 md → 批評 → pptx（ワークフロー 6）。デザインは作者のデザインシステムなので、使う場合は自分の型に差し替える | — | [Kyo1M/skills](https://github.com/Kyo1M/skills) |

Kyo1M/skills の skill は [skills CLI](https://github.com/vercel-labs/skills) で入れられます（入れ先のエージェントは対話で選ぶ）。superpowers は元のリポジトリの導入手順に従ってください。

```bash
npx skills add Kyo1M/skills --list                     # 入っている skill の一覧
npx skills add Kyo1M/skills --skill meeting-minutes    # 1 つ選んで入れる
```

手で入れる場合は、skill のディレクトリ（`SKILL.md` を含むフォルダ）を Claude Code なら `~/.claude/skills/`、Codex なら `~/.agents/skills/` に置きます。

このリポジトリだけで使う skill は、Claude Code なら `.claude/skills/<name>/`、Codex なら `.agents/skills/<name>/` に置きます（両方で使うなら実体を片方に置き、もう片方は symlink にする）。

`record-decision` / `retrospect-topic` / トピックハブ更新 / `llms.txt` 更新はこの AGENTS.md の手順で運用します。手順が固まった段階で skill に切り出すことを検討します。

---

## 正本と転写先の同期ルール

同じ内容を意図して複数箇所に置くものは、正本を先に直してから転写先に写します。

| 正本 | 転写先 | 同期するとき |
|------|--------|--------------|
| `docs/guide/project-ops-guide.md` 3・4・7 節（タスクの管理方法・議事録の構成・ネクストアクション表・台帳・決定の判定・wiki 差分の範囲・保存前の確認・タスクファイルの型） | 本ファイル「推奨ワークフロー」1〜3 の要約／`tasks/index.md` の凡例／`llms.txt`・`README.md` の説明 | 列・ID・状態の値・番号の規則・判定基準を変えたとき |
| `docs/guide/data-definition-guide.md`（テーブル定義・指標の定義の型・wiki と `llms.txt` の行・初めて使うときに追加するもの） | 本ファイル「ディレクトリの選び方」・命名規約・frontmatter スキーマ・「データの扱い」の要約（テンプレート本体を直すときだけ、[Kyo1M/skills](https://github.com/Kyo1M/skills) の `table-definition/references/table-schema.md`・`metric-definition/references/metric-schema.md` にも写す） | 項目・値の選択肢・書かないもの・一覧の列を変えたとき |
| 本ファイル「frontmatter スキーマ」 | `scripts/lint-frontmatter.ts` の `VALID_TYPES`・`VALID_STATUSES`・`REQUIRED_FIELDS` | type・status・必須フィールドを変えたとき |
| 本ファイル「ディレクトリ構造」 | `README.md` の早見表／`docs/wiki/index.md`「歩き方」 | ディレクトリを増減したとき |

この AGENTS.md・ガイドと既存のファイル・コードが食い違うときは、既存の書き方に従います。ただし、ドキュメントのほうが新しい決定（日付付きの改訂・決定ファイル）と読めるときは、既存に合わせて書き換えず確認します。見つけた食い違いは、最後の返答ですべて挙げます。

---

## プロジェクト固有の指示

（このセクションに、各プロジェクト固有の用語・原則・注意事項・人物リスト・外部リソース等を追記してください）

<!-- e.g.
- 用語: 「顧客」は B2B の法人顧客を指す。エンドユーザーは「ユーザー」と表記
- 原則: 価格に関する決定は PM が判断する
- 外部リソース: 設計図は Figma の <URL>、契約書は Drive の <URL>
-->

---

## 参考

- [Karpathy LLM-wiki gist](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f): LLM 用知識ベースの考え方の起点
- [llms.txt 規約](https://llmstxt.org/): LLM 用全体索引のフォーマット
- [AGENTS.md 規約](https://agents.md/): AI エージェント向けの運用ルールの標準
