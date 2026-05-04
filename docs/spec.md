# 仕様サマリ（実装用）

## 画面

- HomeView
- PartyDetailView
- DrinkEntryView
- HistoryDetailView

## 補助UI

- CreatePartySheet
- EditPlayerNameSheet
- EditDrinkRecordSheet
- 確認アラート（削除、終了）

## ルール

- プレイヤー追加専用画面は作らない
- `+`でプレイヤーを即時追加（`プレイヤーN`）
- 終了済みPartyは「記録のみ編集可」
- 数量は0.5刻み（0.5〜99.0）

## 計算式

- 純アルコール量(g) = 飲酒量(ml) × アルコール度数(%) × 0.8 ÷ 100 × 数量

## 並び順

1. 純アルコール量 降順
2. 飲酒記録数 降順
3. プレイヤー作成順 昇順
