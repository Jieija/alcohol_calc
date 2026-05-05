import SwiftUI

struct PartyDetailView: View {
    @EnvironmentObject private var store: AppStore
    let partyID: UUID

    @State private var selectedPlayer: Player?
    @State private var selectedRecord: DrinkRecord?
    @State private var editingPlayer: Player?
    @State private var editingName = ""
    @State private var showFinishDialog = false
    @State private var showFinalFinishAlert = false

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

                    let summaries = store.summaries(for: party)
                    if summaries.isEmpty {
                        ContentUnavailableView(
                            "プレイヤーがまだいません",
                            systemImage: "person.crop.circle.badge.plus",
                            description: Text("「+ プレイヤー追加」から登録してください。")
                        )
                    } else {
                        ForEach(summaries) { summary in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(summary.player.name)
                                        .font(.headline)
                                    Button {
                                        editingPlayer = summary.player
                                        editingName = summary.player.name
                                    } label: {
                                        Image(systemName: "pencil")
                                            .imageScale(.small)
                                            .padding(6)
                                    }
                                    .buttonStyle(.borderless)
                                    .accessibilityLabel("プレイヤー名を編集")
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
                }
                .navigationTitle(party.name)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(role: .destructive) {
                            showFinishDialog = true
                        } label: {
                            Label("終了", systemImage: "stop.circle.fill")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                }
                .sheet(item: $selectedPlayer) { player in
                    DrinkEntryView(party: party, player: player)
                }
                .sheet(item: $selectedRecord) { record in
                    EditDrinkRecordSheet(record: record)
                }
                .confirmationDialog("飲み会を終了", isPresented: $showFinishDialog, titleVisibility: .visible) {
                    Button("終了手続きへ", role: .destructive) { showFinalFinishAlert = true }
                    Button("キャンセル", role: .cancel) {}
                } message: {
                    Text("終了すると履歴に移動し、プレイヤー編集はできなくなります。")
                }
                .alert("本当に飲み会を終了しますか？", isPresented: $showFinalFinishAlert) {
                    Button("キャンセル", role: .cancel) {}
                    Button("終了を確定", role: .destructive) { store.finishParty(party) }
                } message: {
                    Text("この操作は取り消せません。記録の編集のみ可能になります。")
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
