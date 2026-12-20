---
name: dev-2-architecture
description: 工程 2。システムやモジュールの構成を決める・変えるときに使う。Modular Monolith、Microservices、階層的な統合、Vertical Slice、SOLID、C4 Model、ADR、RFC から選んだ原則で進める。
---

# 工程 2：構成の設計

## 使うスキル
| 場面 | スキル | 使えないときの最低限 |
|---|---|---|
| 最初 | `dev-principles`（工程名：`architecture`、下の原則一覧を渡す） | 下の原則一覧を全部採用する |
| 作業の分担 | `dev-core-delegate` | 独立した単位ごとに文脈を区切って作業する |
| 作業の後 | `dev-core-audit` | 追加した要素ごとに理由を 1 文で書き、書けないものを消す |
| 最後 | `dev-core-review`（下の確認項目と採用した原則を渡す） | 確認項目と原則を読み直してから成果物を検証し、不合格を直す |

## 原則一覧
| ID | 原則 | やること |
|---|---|---|
| ARC-MM | Modular Monolith | デプロイ単位は 1 つ。モジュール境界をディレクトリ・公開範囲・静的検査で守る |
| ARC-MS | Microservices | 独立してデプロイできる単位に分け、公開された契約だけで通信し、データを共有しない |
| ARC-HC | 階層的な統合 | 小さな独立単位を、上位の単位が呼び出して束ねる。上位は流れだけを持ち、処理は下位に任せる |
| ARC-VS | Vertical Slice | 機能単位で縦に切る。外部に見せるのは公開 API 1 つ。依存は Ui → Application → Domain の一方向 |
| ARC-SOLID | SOLID（参考） | 単一責任と差し替え可能な抽象。抽象は差し替える要件があるときだけ作る |
| ARC-C4 | C4 Model | Context / Container / Component を Mermaid で描く |
| ARC-ADR | ADR | 決定を Status / Context / Decision / Consequences / Alternatives で記録する |
| ARC-RFC | RFC | 大きな変更は実装前に 背景・提案・代替案・未解決点 で合意を取る |

ARC-MM と ARC-MS が両方採用されたら、どちらを主にするか（または階層ごとの使い分けか）をユーザーに確認する。

## 手順
1. 原則を決める → 2. 構成案を分担して作る（代替案は案ごとに別のサブエージェント、比較はメイン）→ 3. 図・記録を残す → 4. 監査 → 5. 検証

## 確認項目
- ARC-MM：公開範囲の外からモジュール内部を参照していない
- ARC-MS：単位同士がデータを共有せず、契約だけで通信している
- ARC-HC：上位が処理を持たず、下位を呼び出す流れだけを持つ
- ARC-VS：循環依存がなく、Domain が外部や UI に依存していない
- ARC-SOLID：呼び出し元や実装が 1 つしかない抽象がない（あれば理由がある）
- ARC-C4：図が実際の構成と一致している
- ARC-ADR：決定ごとに記録があり、置き換えた記録の Status を更新した
- ARC-RFC：大きな変更に事前の合意がある

## 報告
通過した確認項目、原則の遵守状況、変更の要約、採用しなかった・外れた原則とその理由、未解決の疑問だけを短く書く。
