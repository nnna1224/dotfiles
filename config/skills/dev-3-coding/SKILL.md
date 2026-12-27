---
name: dev-3-coding
description: 工程 3。コードを書く・直すときに使う。関数型、Functional Core / Imperative Shell、型駆動、不正状態を型で排除、Railway-Oriented Programming などから選んだ原則で実装し、作業後に必ず原則を守ったままコードを簡潔にする。
---

# 工程 3：実装

## 使うスキル
| 場面 | スキル | 使えないときの最低限 |
|---|---|---|
| 最初 | `dev-principles`（工程名：`coding`、下の原則一覧を渡す） | 下の原則一覧を全部採用する |
| 作業の分担 | `dev-core-delegate` | 独立した単位ごとに文脈を区切って作業する |
| 実装の後（必須） | `dev-simplify`（採用した原則を渡す） | 原則を壊さない範囲で、未使用・重複・不要な抽象を消し、テストを再実行する |
| 作業の後 | `dev-core-audit` | 追加した要素ごとに理由を 1 文で書き、書けないものを消す |
| 最後 | `dev-core-review`（下の確認項目と採用した原則を渡す） | 確認項目と原則を読み直してから成果物を検証し、不合格を直す |

## 原則一覧
| ID | 原則 | やること |
|---|---|---|
| COD-FP | 関数型 | 純粋関数と不変データで書く |
| COD-PROC | 手続き型の許容範囲 | 手続き型は外界との境界（入出力・スクリプト・起動処理）でのみ使う |
| COD-FCIS | Functional Core, Imperative Shell | ドメインとユースケースは純粋関数。副作用は最も外側の殻に置く |
| COD-TDD | Type-Driven Development | 先に型（データ・状態・エラー）を設計し、実装は型に従う |
| COD-MIS | Make Illegal States Unrepresentable | 検証済みの値は smart constructor でしか作れない型に。状態は直和型で表す |
| COD-ROP | Railway-Oriented Programming | 失敗しうる処理は Result / Either を andThen / bind でつなぐ。例外や null で制御しない |
| COD-IH | Information Hiding | 公開は必要最小限。内部表現は隠す |
| COD-FL | Fluent interface | 組み立てや設定を、チェーンやパイプラインでつなげて読める API にする |

## 手順
1. 原則を決める → 2. 単位ごとに分担して実装し、テストを通す → 3. 簡潔化（実装したものとは別の新しいセッションに任せる）→ 4. 監査 → 5. 検証

## 確認項目
- COD-FP / COD-PROC：手続き的なコードが境界にだけある
- COD-FCIS：副作用が殻にだけあり、コアが純粋
- COD-TDD：状態・エラーが型として表されている
- COD-MIS：不正な状態を作れる型が残っていない
- COD-ROP：失敗しうる処理が Result 等で表されている
- COD-IH：公開範囲が最小で、内部表現が漏れていない
- COD-FL：組み立ての API がつなげて読める
- 簡潔化を実施し、テストが通っている。簡潔化で原則を壊していない

## 報告
通過した確認項目、原則の遵守状況、変更の要約、採用しなかった・外れた原則とその理由、未解決の疑問だけを短く書く。
