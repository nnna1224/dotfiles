---
name: dev-docs
description: ドキュメントを書く・整理するときに使う。各工程からも、影響する文書を更新するために呼ばれる。Docs as Code、形式の使い分け、Diátaxis、Single Source of Truth、ADR、RFC、C4 Model、テキストの図から選んだ原則で進める。
---

# 文書化

各工程から呼ぶ部品で、単独でも使える。
- 工程から呼ばれたとき：対象は今回の変更が影響する文書だけ。検証は呼び出し元の工程がまとめて行う。
- 単独で使うとき：指定された範囲を対象にし、最後まで進める。

## 使うスキル
| 場面 | スキル | 使えないときの最低限 |
|---|---|---|
| 最初 | `dev-principles`（工程名：`docs`、下の原則一覧を渡す） | 下の原則一覧を全部採用する |
| 作業の分担 | `dev-core-delegate` | 独立した単位ごとに文脈を区切って作業する |
| 最後 | `dev-core-review`（下の確認項目と採用した原則を渡す） | 確認項目と原則を読み直してから成果物を検証し、不合格を直す |

## 原則一覧
| ID | 原則 | やること |
|---|---|---|
| DOC-DAC | Docs as Code | 文書をコードと同じリポジトリで管理し、レビューを通す |
| DOC-FMT | 形式の使い分け | 静的な文書（仕様書・ADR・RFC・原則・構成図）は AsciiDoc、動的な文書（README・手順書・メモ・エージェント向け指示）は Markdown |
| DOC-DIA | Diátaxis | Tutorials / How-to / Reference / Explanation の 1 つに分類し、索引に載せる |
| DOC-SSOT | Single Source of Truth | 同じ情報を複数の場所に書かない。値の定義は 1 か所を正とし、文書からは参照する |
| DOC-ADR | ADR | 設計判断を Status / Context / Decision / Consequences / Alternatives で記録する |
| DOC-RFC | RFC | 実装前の提案を 背景・提案・代替案・未解決点 で書く |
| DOC-C4 | C4 Model | 構成図を Context / Container / Component で描く |
| DOC-MMD | テキストの図 | 図は Mermaid でテキストとして埋め込む |

## 担当
| 作業 | 担当 |
|---|---|
| 文書の作成・更新 | Codex |
| 検証（単独で使うとき） | `dev-core-review` の指定 |

## 手順
1. 原則を決める → 2. 文書ごとに分担して書く → 3. 検証（単独で使うとき。索引・重複・リンク切れ・コードとの食い違いは書いていない検証役が確認）

## 確認項目
- DOC-DAC：文書がリポジトリ内にある
- DOC-FMT：静的な文書が AsciiDoc、動的な文書が Markdown
- DOC-DIA：各文書が 1 区分に収まり、索引に載っている
- DOC-SSOT：情報の重複がない
- DOC-ADR / DOC-RFC：判断・提案に記録があり、置き換えた記録の Status を更新した
- DOC-C4 / DOC-MMD：図が実際の構成と一致し、テキストで書かれている
- 文書がコードの現状と一致している

## 報告
通過した確認項目、原則の遵守状況、変更の要約、採用しなかった・外れた原則とその理由、未解決の疑問だけを短く書く。
