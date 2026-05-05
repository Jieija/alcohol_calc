import SwiftUI

struct HistoryDetailView: View {
    @EnvironmentObject private var store: AppStore
    let partyID: UUID

    @State private var selectedRecord: DrinkRecord?

    private var party: Party? { store.parties.first(where: { $0.id == partyID }) }

    var body: some View {
        Group {
            if let party {
                List {
                    Section {
                        Text("終了済み: 記録のみ編集可能")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    let summaries = store.summaries(for: party)
                    if summaries.isEmpty {
                        ContentUnavailableView(
                            "履歴データがありません",
                            systemImage: "tray"
                        )
                    } else {
                        ForEach(summaries) { summary in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(summary.player.name)
                                    Spacer()
                                    Text("\(summary.totalAlcoholGrams, specifier: "%.1f")g")
                                        .foregroundStyle(AppColor.accent)
                                }
                                Text("記録 \(summary.recordCount)件")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                ForEach(store.records(for: party, player: summary.player)) { record in
                                    Button {
                                        selectedRecord = record
                                    } label: {
                                        Text("・\(record.templateSnapshotName) x\(record.quantity, specifier: "%.1f")")
                                            .font(.caption)
                                    }
                                }
                            }
                        }
                    }
                }
                .navigationTitle(party.name)
                .sheet(item: $selectedRecord) { record in
                    EditDrinkRecordSheet(record: record)
                }
            } else {
                Text("データが見つかりません")
            }
        }
    }
}
