# 共通の運用ルール

このリポジトリは、プロジェクトの情報（議事録・決定事項・タスク・思考メモ・恒久ナレッジ・クライアント説明資料・AI 壁打ち成果物）をまとめて置く **コンテキスト・リポジトリ** です。人は通常の Markdown を直接書き、AI は `llms.txt`、`docs/wiki/index.md`、トピック別の索引（`docs/wiki/topics/` のトピックハブ）から関連ファイルをたどります。

このファイルには、どの案件にも共通で、毎回要る決まりだけを書きます。

- **案件固有の指示は `PROJECT.md`** にあります。作業の前に読み、このファイルやガイドの決まりと異なるときは `PROJECT.md` に従います。
- **案件の概要・ステークホルダー・進行は `docs/wiki/index.md`** にあります。
- **型と手順の正本は `docs/guide/` のガイド** です。議事録・タスク台帳・タスクファイル・決定ファイル・wiki 差分の型と依頼ごとの手順は `docs/guide/project-ops-guide.md`（運用ガイド）、分析案件で使うテーブル定義・指標の定義の型は `docs/guide/data-definition-guide.md`（データ定義のガイド）にあります。どこを読むかは「依頼と読む先」の表で選びます。
- タスクの一覧と状態は `tasks/index.md`（台帳）で管理し、既定では GitHub Issue などの外部のタスク管理ツールとは連携しません（つなぐ場合は運用ガイド 7 節）。

---

## ディレクトリの選び方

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
| 会議で出たアクション、会議外で出たタスク | `tasks/index.md`（台帳）。会議で出たものは議事録作成時に AI が追記する。会議外で出たものは AI が行の案（ID・タスク・担当・期限・出典）を見せ、承認されたものだけ追記する（人が自分で 1 行追記してもよい） |
| 台帳の 1 行に収まらない要件・仕様 | `tasks/yyyymmdd_<slug>.md`（AI と壁打ちして作る。運用ガイド 4-7） |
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

`docs/` と `tasks/` の MD ファイルは先頭に YAML frontmatter を置きます。HTML ファイルはファイル先頭に同じ内容を HTML コメントで埋め込みます（例は運用ガイド 8-4）。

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

- `tasks/index.md`（台帳）も `type: task` です。
- `docs/tables/`・`docs/metrics/` の YAML（`type: table`・`type: metric`）は frontmatter の無い YAML そのもので、このスキーマの外です（`type` の列挙にも lint の `VALID_TYPES` にも入れない。lint の対象外。型は `docs/guide/data-definition-guide.md`）。
- type・status・必須フィールドを変えるときは、`scripts/lint-frontmatter.ts` の `VALID_TYPES`・`VALID_STATUSES`・`REQUIRED_FIELDS` も直します。

---

## データの扱い

- 生データ・個人情報・ID（顧客番号など）・認証情報（パスワード・API キーなど）はコミットしない。議事録・`docs/memo/`・wiki にも転記しない（議事メモに混ざっていたら転記せずその旨を伝える）。参加者・担当者の名前は書いてよい。
- 受け取った資料の原本は `docs/references/` に置く（中身は git で追跡しない）。
- テーブル定義・指標の定義の YAML には、値・ID・件数を書かない（閾値と区分の切れ目は書いてよい。`docs/guide/data-definition-guide.md`）。
- 実数値は、`PROJECT.md` に定めが無ければ議事録・wiki に転記しない。置く範囲は案件ごとに `PROJECT.md` へ書く。
- コミット・共有の前に、生データや外に出せない数値が混ざっていないか確認する。

---

## Git 運用ルール

AI（Claude Code 等）がこのリポジトリでファイルを作成・編集するときのルールです。

### 基本原則

- **`main` で直接作業しない**。`main` は常に他ブランチからのマージ先として保つ
- **1 作業 = 1 ブランチ**（議事録作成、決定事項記録、wiki 更新、運用ルールの修正など、まとまった単位ごと）
- **コミットの区切りは skill 1 回の成果物**（`meeting-minutes` なら議事録・台帳・決定・`llms.txt`・wiki をまとめて 1 コミット）。同じセッションで続けてタスクファイルを作るとき、まだ push していなければ同じブランチ・同じ PR に含めてよい
- **確定は PR の差分確認とマージで行う**（セルフマージ可）。AI は PR の作成まで進め、マージは依頼されてから行う

### ブランチ命名規約

```
<type>/<yyyymmdd>-<short-slug>
```

- `<type>` は frontmatter の `type` に揃える。`chore` は AGENTS.md / PROJECT.md / README.md / scripts 等の運用ファイル更新用。
  - `minutes` / `decision` / `memo` / `wiki` / `task` / `deliverable` / `exploration` / `chore`
- `<yyyymmdd>` は作業開始日
- `<short-slug>` は ASCII kebab-case（ファイル命名規約と同じ）

例: `minutes/20260517-onboarding-kickoff`、`decision/20260520-tech-stack`、`chore/20260517-update-agents`

### 作業フロー（AI が毎回実行）

1. **ブランチを確認する**（`git rev-parse --abbrev-ref HEAD`）。`main` 上なら、更新を取り込んでから新しいブランチを切る
   ```bash
   git pull --ff-only
   git checkout -b <type>/<yyyymmdd>-<slug>
   ```
2. **ファイルを作成・編集する**
3. **lint を実行する**（コンテンツファイルを変更した場合。初回は先に `npm ci --prefix scripts`）
   ```bash
   npm run lint --prefix scripts
   ```
4. **差分を確認して commit する**。`git status` と `git diff --cached` で、生データ・外に出せない数値・依頼と関係のない変更が混ざっていないことを AI が確認する。ユーザーへの確認は要らない
5. **push する**。ブランチごとに、最初の push の前に 1 回だけユーザーに確認する（`git push -u origin <branch>`）。以降の push は確認しない
6. **PR を作る**。マージは依頼されてから行う

### コミットメッセージ規約

- 1 行目（subject）: 60〜72 字以内の要約。日本語 / 英語どちらでも可。種別プレフィックス推奨（`[minutes]` / `[decision]` / `[task]` / `[wiki]` / `[chore]` 等）
- 2 行目: 空行
- 3 行目以降（body, 任意）: 変更理由・派生関係（`Derived-from: docs/minutes/...`）・補足

### 例外

- **初期セットアップ**（`docs/guide/setup-guide.md`）はリポジトリを作った直後の 1 回限りなので `main` 上で実行してよい。完了後は本ルールに従う
- **軽微な typo / 1 行修正** で、ユーザーが「`main` で直接修正して」とはっきり頼んだ場合のみ `main` 直接編集可

---

## AI との作業の進め方

- 依頼に関係するファイルだけを、索引（`llms.txt`・`docs/wiki/index.md`・トピックハブ）からたどって読む。一覧を見る目的でフォルダを順に開かない（トピックハブ・`llms.txt` の作り直しのように全体を読む依頼は除く）。AI はファイルを 1 つ開くたびに、それまでの会話をすべて読み直すため。
- 作業の区切り（コミット・PR まで済んだとき、作業の種類が変わるとき、会話が長くなったとき、同じ箇所の直しがまとまらないとき）では、引き継ぎ文（目的・読むファイルのパス・決まったこと・決まっていないこと・最初にやること。ファイルの中身は貼らずパスで書く）を添えて、新しい会話に切り替えるよう案内する。続けたいと言われたら、同じ理由では案内を繰り返さない。
- 資料・成果物の批評やレビューは、作った会話の経緯を持たない目で行う（別の会話か、成果物と元素材だけを渡したサブエージェント）。作った側の読み違いや判断を持ち込まないため。
- このファイル・ガイドと既存のファイル・コードが食い違うときは、既存の書き方に従う。ただし、ドキュメントのほうが新しい決定（日付付きの改訂・決定ファイル）と読めるときは、既存に合わせて書き換えず確認する。見つけた食い違いは、最後の返答ですべて挙げる。

---

## 依頼と読む先

依頼に当たる行の「読む先」の節から読み始め、その型と手順に従います。節の中で別の節を指していれば、その節も読みます。

| 依頼の例 | 使う skill | 読む先 |
|---|---|---|
| 「議事録化して」「メモを整えて」 | `meeting-minutes` | 運用ガイド 2 節・4 節（タスクを外部ツールで管理する案件は 7 節も） |
| 「これを決定として記録」「ADR にして」 | （無し） | 運用ガイド 4-4・8-1 |
| 「タスクを整理したい」「T-n を詳細化したい」「タスクに追加して」「いま開いているタスクは？」 | （無し） | 運用ガイド 3 節・4-3・4-7（タスクを外部ツールで管理する案件は 7 節も） |
| 「`<topic>` の経緯を振り返りたい」 | （無し） | 運用ガイド 8-2 |
| 「壁打ちしたい」「方針を考えたい」 | `grill-me`、`brainstorming` | 運用ガイド 8-3 |
| 「スライド作って」「説明資料を」 | `deck-outline` → `deck-critique` → `deck-pptx` | 運用ガイド 8-4 |
| 「トピックハブを更新して」 | （無し） | 運用ガイド 8-5 |
| 「llms.txt を更新して」 | （無し） | 運用ガイド 8-6 |
| 「テーブル定義を整理したい」「指標の定義を整理したい」 | `table-definition`、`metric-definition` | データ定義のガイド 1 章と 2 章・3 章。置き場が無ければ 4 章も読む |
| 「セットアップしたい」 | （無し） | `docs/guide/setup-guide.md` |
| 「テンプレートの更新を取り込みたい」 | （無し） | テンプレートのクローンの `template/MAINTENANCE.md` 4 章（クローンの場所が分からなければ聞く） |

skill が無い環境でも、「読む先」の節の型と手順に従えば同じ形で作れます。skill の出どころと入れ方は `docs/guide/setup-guide.md` 4 章にあります。
