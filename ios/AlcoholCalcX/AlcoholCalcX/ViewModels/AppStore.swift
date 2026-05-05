import Foundation
import Combine

@MainActor
final class AppStore: ObservableObject {
    @Published var parties: [Party] = []
    @Published var players: [Player] = []
    @Published var records: [DrinkRecord] = []
    @Published var templates: [DrinkTemplate] = DefaultTemplates.all

    func createParty(name: String) -> Party {
        let party = Party(name: name)
        parties.insert(party, at: 0)
        return party
    }

    func addPlayer(to party: Party) {
        let existing = players.filter { $0.partyId == party.id }.map(\.name)
        var index = 1
        while existing.contains("プレイヤー\(index)") { index += 1 }
        players.append(Player(partyId: party.id, name: "プレイヤー\(index)", sortOrder: players.count + 1))
    }

    func renamePlayer(_ player: Player, name: String) {
        guard let idx = players.firstIndex(where: { $0.id == player.id }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        players[idx].name = trimmed
    }

    func finishParty(_ party: Party) {
        guard let idx = parties.firstIndex(where: { $0.id == party.id }) else { return }
        parties[idx].status = .finished
        parties[idx].endedAt = Date()
    }

    func addRecord(party: Party, player: Player, template: DrinkTemplate, quantity: Double) {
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
    }

    func records(for party: Party, player: Player? = nil) -> [DrinkRecord] {
        records
            .filter { $0.partyId == party.id && (player == nil || $0.playerId == player?.id) }
            .sorted { $0.recordedAt > $1.recordedAt }
    }

    func deleteRecord(_ record: DrinkRecord) {
        records.removeAll { $0.id == record.id }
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
}
