import Foundation

enum PartyStatus: String, Codable {
    case active
    case finished
}

struct Party: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var startedAt: Date
    var endedAt: Date?
    var status: PartyStatus

    init(id: UUID = UUID(), name: String, startedAt: Date = Date(), endedAt: Date? = nil, status: PartyStatus = .active) {
        self.id = id
        self.name = name
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.status = status
    }
}

struct Player: Identifiable, Codable, Equatable {
    let id: UUID
    let partyId: UUID
    var name: String
    var sortOrder: Int

    init(id: UUID = UUID(), partyId: UUID, name: String, sortOrder: Int) {
        self.id = id
        self.partyId = partyId
        self.name = name
        self.sortOrder = sortOrder
    }
}

struct DrinkTemplate: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var volumeMl: Double
    var abvPercent: Double
    var displayOrder: Int

    init(id: UUID = UUID(), name: String, volumeMl: Double, abvPercent: Double, displayOrder: Int) {
        self.id = id
        self.name = name
        self.volumeMl = volumeMl
        self.abvPercent = abvPercent
        self.displayOrder = displayOrder
    }

    var displayName: String {
        "\(name) \(Int(volumeMl))ml \(String(format: "%.0f", abvPercent))%"
    }
}

struct DrinkRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let partyId: UUID
    let playerId: UUID
    var templateId: UUID
    var templateSnapshotName: String
    var volumeMlSnapshot: Double
    var abvPercentSnapshot: Double
    var quantity: Double
    var recordedAt: Date

    init(
        id: UUID = UUID(),
        partyId: UUID,
        playerId: UUID,
        templateId: UUID,
        templateSnapshotName: String,
        volumeMlSnapshot: Double,
        abvPercentSnapshot: Double,
        quantity: Double,
        recordedAt: Date = Date()
    ) {
        self.id = id
        self.partyId = partyId
        self.playerId = playerId
        self.templateId = templateId
        self.templateSnapshotName = templateSnapshotName
        self.volumeMlSnapshot = volumeMlSnapshot
        self.abvPercentSnapshot = abvPercentSnapshot
        self.quantity = quantity
        self.recordedAt = recordedAt
    }
}

struct PlayerSummary: Identifiable {
    var id: UUID { player.id }
    let player: Player
    let totalAlcoholGrams: Double
    let recordCount: Int
    let recentRecords: [DrinkRecord]
}
