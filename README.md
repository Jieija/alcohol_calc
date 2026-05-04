# alcohol_calc

アルコール摂取量チェッカー（iOS）向けの実装リポジトリです。

## 現在の状態

- Day 0 完了（ローカルGit初期化、設計ドキュメント配置）
- M1 着手（ドメインモデル、計算ロジック、数量バリデーション、テスト）
- iOSアプリUI実装は未着手（Xcode本体が必要）

## MVP（確定）

- 飲み会を新規作成
- プレイヤー追加（同画面で即時追加）
- 酒テンプレート選択 + 数量入力（0.5刻み）で記録
- 純アルコール量を自動計算
- 飲み会履歴を保存
- 終了済み飲み会は「記録のみ編集可」

## 主要仕様

- 対応OS: iOS 17+
- 永続化: SwiftData
- 純アルコール量: `ml * 度数(%) * 0.8 / 100 * 数量`

## ローカル確認

```bash
swift test
```

## 次の実装

- SwiftUI画面実装（Home / PartyDetail / DrinkEntry / HistoryDetail）
- sheet / alert 遷移
- SwiftData接続
