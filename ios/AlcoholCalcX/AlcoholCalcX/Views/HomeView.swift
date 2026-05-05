import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var viewModel = HomeViewModel()

    @State private var selectedActiveParty: Party?
    @State private var selectedHistoryParty: Party?

    private var activeParties: [Party] { store.parties.filter { $0.status == .active } }
    private var finishedParties: [Party] { store.parties.filter { $0.status == .finished } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("+ 新しい飲み会を開始") {
                        viewModel.isCreatePartyPresented = true
                    }
                }

                Section("開催中") {
                    if activeParties.isEmpty {
                        ContentUnavailableView(
                            "開催中の飲み会はありません",
                            systemImage: "person.3.sequence"
                        )
                    } else {
                        ForEach(activeParties) { party in
                            Button {
                                selectedActiveParty = party
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(party.name).font(.headline)
                                    Text(party.startedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                Section("履歴") {
                    if finishedParties.isEmpty {
                        ContentUnavailableView(
                            "履歴はまだありません",
                            systemImage: "clock.arrow.circlepath"
                        )
                    } else {
                        ForEach(finishedParties) { party in
                            Button {
                                selectedHistoryParty = party
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(party.name).font(.headline)
                                    Text(party.startedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("アルコール摂取量チェッカー")
            .sheet(isPresented: $viewModel.isCreatePartyPresented) {
                CreatePartySheet(viewModel: viewModel) { newParty in
                    selectedActiveParty = newParty
                }
            }
            .navigationDestination(item: $selectedActiveParty) { party in
                PartyDetailView(partyID: party.id)
            }
            .navigationDestination(item: $selectedHistoryParty) { party in
                HistoryDetailView(partyID: party.id)
            }
        }
    }
}

struct CreatePartySheet: View {
    @EnvironmentObject private var store: AppStore
    @ObservedObject var viewModel: HomeViewModel
    let onCreated: (Party) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("飲み会名", text: $viewModel.createPartyName)
            }
            .navigationTitle("新しい飲み会")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.isCreatePartyPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("作成") {
                        if let party = viewModel.createParty(in: store) {
                            onCreated(party)
                        }
                    }
                }
            }
        }
    }
}
