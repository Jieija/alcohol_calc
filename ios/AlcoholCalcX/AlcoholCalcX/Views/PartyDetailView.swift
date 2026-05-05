import SwiftUI

struct PartyDetailView: View {
    @EnvironmentObject private var store: AppStore
    let partyID: UUID

    @State private var selectedPlayer: Player?
    @State private var selectedRecord: DrinkRecord?
    @State private var editingPlayer: Player?
    @State private var editingName = ""
    @State private var showFinishAlert = false

    private var party: Party? { store.parties.first(where: { $0.id == partyID }) }

    var body: some View {
        Group {
            if let party {
                List {
                    Section {
                        Button("+ プレイヤー追加") {
                            store.addPlayer(to: party)
                        }
                    }

                    ForEach(store.summaries(for: party)) { summary in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Button(summary.player.name) {
                                    editingPlayer = summary.player
                                    editingName = summary.player.name
                                }
                                .buttonStyle(.plain)
                                Spacer()
                                Text("累計 \(summary.totalAlcoholGrams, specifier: "%.1f")g")
                                    .foregroundStyle(AppColor.accent)
                            }

                            Text("記録 \(summary.recordCount)件")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Button("酒を登録") {
                                selectedPlayer = summary.player
                            }
                            .buttonStyle(.borderedProminent)

                            ForEach(summary.recentRecords) { record in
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
                .navigationTitle(party.name)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("終了") { showFinishAlert = true }
                            .foregroundStyle(AppColor.destructive)
                    }
                }
                .sheet(item: $selectedPlayer) { player in
                    DrinkEntryView(party: party, player: player)
                }
                .sheet(item: $selectedRecord) { record in
                    EditDrinkRecordSheet(record: record)
                }
                .alert("飲み会を終了しますか？", isPresented: $showFinishAlert) {
                    Button("キャンセル", role: .cancel) {}
                    Button("終了", role: .destructive) { store.finishParty(party) }
                }
                .alert("プレイヤー名編集", isPresented: Binding(
                    get: { editingPlayer != nil },
                    set: { if !$0 { editingPlayer = nil } }
                )) {
                    TextField("名前", text: $editingName)
                    Button("キャンセル", role: .cancel) { editingPlayer = nil }
                    Button("保存") {
                        if let editingPlayer { store.renamePlayer(editingPlayer, name: editingName) }
                        self.editingPlayer = nil
                    }
                }
            } else {
                Text("データが見つかりません")
            }
        }
    }
}
