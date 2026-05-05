import Foundation
import Combine

@MainActor
final class AppStore: ObservableObject {
    @Published var parties: [Party] = []
    @Published var players: [Player] = []
    @Published var records: [DrinkRecord] = []
    @Published var templates: [DrinkTemplate] = DefaultTemplates.all

    private let storage = LocalStorage()

    init() {
        load()
    }

    func createParty(name: String) -> Party {
        let party = Party(name: name)
        parties.insert(party, at: 0)
        persist()
        return party
    }

    func addPlayer(to party: Party) {
        guard party.status == .active else { return }
        let existing = players.filter { $0.partyId == party.id }.map(\.name)
        var index = 1
        while existing.contains("プレイヤー\(index)") { index += 1 }
        let sortOrder = (players.filter { $0.partyId == party.id }.map(\.sortOrder).max() ?? 0) + 1
        players.append(Player(partyId: party.id, name: "プレイヤー\(index)", sortOrder: sortOrder))
        persist()
    }

    func renamePlayer(_ player: Player, name: String) {
        guard let party = parties.first(where: { $0.id == player.partyId }), party.status == .active else { return }
        guard let idx = players.firstIndex(where: { $0.id == player.id }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        players[idx].name = trimmed
        persist()
    }

    func finishParty(_ party: Party) {
        guard let idx = parties.firstIndex(where: { $0.id == party.id }) else { return }
        guard parties[idx].status == .active else { return }
        parties[idx].status = .finished
        parties[idx].endedAt = Date()
        persist()
    }

    func addRecord(party: Party, player: Player, template: DrinkTemplate, quantity: Double) {
        guard party.status == .active else { return }
        let normalized = QuantityRules.normalize(quantity)
        guard QuantityRules.isValid(normalized) else { return }
        records.append(
            DrinkRecord(
                partyId: party.id,
                playerId: player.id,
                templateId: template.id,
                templateSnapshotName: template.name,
                volumeMlSnapshot: template.volumeMl,
                abvPercentSnapshot: template.abvPercent,
                quantity: normalized
            )
        )
        persist()
    }

    func records(for party: Party, player: Player? = nil) -> [DrinkRecord] {
        records
            .filter { $0.partyId == party.id && (player == nil || $0.playerId == player?.id) }
            .sorted { $0.recordedAt > $1.recordedAt }
    }

    func deleteRecord(_ record: DrinkRecord) {
        records.removeAll { $0.id == record.id }
        persist()
    }

    func updateRecord(_ record: DrinkRecord, template: DrinkTemplate, quantity: Double) {
        guard let idx = records.firstIndex(where: { $0.id == record.id }) else { return }
        let normalized = QuantityRules.normalize(quantity)
        guard QuantityRules.isValid(normalized) else { return }
        records[idx].templateId = template.id
        records[idx].templateSnapshotName = template.name
        records[idx].volumeMlSnapshot = template.volumeMl
        records[idx].abvPercentSnapshot = template.abvPercent
        records[idx].quantity = normalized
        persist()
    }

    func summaries(for party: Party) -> [PlayerSummary] {
        players
            .filter { $0.partyId == party.id }
            .map { player in
                let playerRecords = records(for: party, player: player)
                let total = playerRecords.reduce(0.0) {
                    $0 + AlcoholRules.grams(
                        volumeMl: $1.volumeMlSnapshot,
                        abvPercent: $1.abvPercentSnapshot,
                        quantity: $1.quantity
                    )
                }
                return PlayerSummary(
                    player: player,
                    totalAlcoholGrams: (total * 10).rounded() / 10,
                    recordCount: playerRecords.count,
                    recentRecords: Array(playerRecords.prefix(2))
                )
            }
            .sorted {
                if $0.totalAlcoholGrams != $1.totalAlcoholGrams {
                    return $0.totalAlcoholGrams > $1.totalAlcoholGrams
                }
                if $0.recordCount != $1.recordCount {
                    return $0.recordCount > $1.recordCount
                }
                return $0.player.sortOrder < $1.player.sortOrder
            }
    }

    private func load() {
        if let state = storage.load() {
            self.parties = state.parties
            self.players = state.players
            self.records = state.records
            self.templates = state.templates.isEmpty ? DefaultTemplates.all : state.templates
        }
    }

    private func persist() {
        storage.save(
            PersistedState(
                parties: parties,
                players: players,
                records: records,
                templates: templates
            )
        )
    }
}

private struct PersistedState: Codable {
    let parties: [Party]
    let players: [Player]
    let records: [DrinkRecord]
    let templates: [DrinkTemplate]
}

private struct LocalStorage {
    private let key = "alcohol_calc.app_state.v1"

    func load() -> PersistedState? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(PersistedState.self, from: data)
    }

    func save(_ state: PersistedState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
