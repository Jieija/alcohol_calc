# alcohol_calc

アルコール摂取量チェッカー（iOS）向けの実装リポジトリです。

## 現在の状態

- Day 0 完了（GitHub連携、設計ドキュメント配置）
- M1 完了（ドメインモデル、計算ロジック、数量バリデーション）
- M2 完了（SwiftUI 4画面の骨格実装、基本遷移）

## MVP（確定）

- 飲み会を新規作成
- プレイヤー追加（同画面で即時追加）
- 酒テンプレート選択 + 数量入力（0.5刻み）で記録
- 純アルコール量を自動計算
- 飲み会履歴を保存
- 終了済み飲み会は「記録のみ編集可」

## 主要仕様

- 対応OS: iOS 17+
- 永続化: これからSwiftDataへ接続（現状はメモリ保持）
- 純アルコール量: `ml * 度数(%) * 0.8 / 100 * 数量`
- 数量入力: Stepper + 数字入力（0.5刻み）

## ディレクトリ構成

- `ios/AlcoholCalcX`: iOSアプリ本体（Xcodeプロジェクト）
- `Sources/alcohol_calc`: ロジック層のSwift Package
- `Tests/alcohol_calcTests`: ロジック層テスト
- `docs/`: 仕様書と実装計画

## ビルド確認（iOS）

Xcodeで `AlcoholCalcX.xcodeproj` を開き、iOS Simulator を実行先にして `⌘R`。

CLI例:

```bash
xcodebuild -project ios/AlcoholCalcX/AlcoholCalcX.xcodeproj \
  -scheme AlcoholCalcX \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

## テスト（ロジック層）

```bash
swift test
```

## 次の実装（M3）

- SwiftData接続
- 終了済みPartyの編集制約をデータ層でも強化
- 削除確認や入力エラーメッセージの整備
