---
name: dev-workflow
description: ソフトウェア開発の依頼（新規開発・機能追加・改修）を、要件整理から文書化まで通して進めるときに使う。工程スキル dev-1〜dev-5 を順に呼び出して束ねる。
---

# 開発の全体の流れ

このスキルは **流れだけ** を持つ。各工程の中身は工程スキルに任せる。

## 構成
```
dev-workflow                 全体の流れ
├─ dev-1-requirements        要件の整理
├─ dev-2-architecture        構成の設計
├─ dev-3-coding              実装 ── dev-simplify
├─ dev-4-testing             テスト
└─ dev-5-docs                文書化
   各工程が使う：dev-principles（原則）
                 dev-core-delegate / dev-core-audit / dev-core-review（内部用）
```

## 流れ
```mermaid
stateDiagram-v2
  [*] --> Requirements
  Requirements --> Architecture: 検証を通過
  Architecture --> Coding: 検証を通過
  Coding --> Testing: 検証を通過
  Testing --> Docs: 検証を通過
  Testing --> Coding: 実装の不備
  Docs --> [*]: 検証を通過
```

## 手順
1. 依頼に必要な工程を決める（不要な工程は飛ばす。例：小さな修正なら 3 → 4 だけ）。決めた工程と理由をユーザーに短く伝える。
2. 工程ごとに、その工程スキルを **新しいサブエージェント** に実行させる（`dev-core-delegate`）。メインは工程の成果物の場所と報告だけを受け取る。
3. 各工程が検証を通過してから次へ進む。不合格なら同じ工程をやり直させる。
4. 全工程の報告をまとめて、短く報告する。

## 工程スキルが使えないとき
その工程は通常どおり進め、「追加したものの理由を確認する」「作業していない視点で、確認項目と採用した原則を検証する」の 2 点は必ず行う。
