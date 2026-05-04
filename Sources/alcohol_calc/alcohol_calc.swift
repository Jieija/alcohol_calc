import Foundation

public enum PartyStatus: String, Codable, Sendable {
    case active
    case finished
}

public struct Party: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var startedAt: Date
    public var endedAt: Date?
    public var status: PartyStatus
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        startedAt: Date = Date(),
        endedAt: Date? = nil,
        status: PartyStatus = .active,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct Player: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let partyId: UUID
    public var name: String
    public var sortOrder: Int
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        partyId: UUID,
        name: String,
        sortOrder: Int,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.partyId = partyId
        self.name = name
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct DrinkTemplate: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var volumeMl: Double
    public var abvPercent: Double
    public var displayOrder: Int
    public var isDefault: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        volumeMl: Double,
        abvPercent: Double,
        displayOrder: Int,
        isDefault: Bool = true
    ) {
        self.id = id
        self.name = name
        self.volumeMl = volumeMl
        self.abvPercent = abvPercent
        self.displayOrder = displayOrder
        self.isDefault = isDefault
    }
}

public struct DrinkRecord: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let partyId: UUID
    public let playerId: UUID
    public let templateId: UUID
    public var templateSnapshotName: String
    public var volumeMlSnapshot: Double
    public var abvPercentSnapshot: Double
    public var quantity: Double
    public var recordedAt: Date
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        partyId: UUID,
        playerId: UUID,
        templateId: UUID,
        templateSnapshotName: String,
        volumeMlSnapshot: Double,
        abvPercentSnapshot: Double,
        quantity: Double,
        recordedAt: Date = Date(),
        createdAt: Date = Date(),
        updatedAt: Date = Date()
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
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct PlayerSummary: Equatable, Sendable {
    public let player: Player
    public let totalAlcoholGrams: Double
    public let recordCount: Int

    public init(player: Player, totalAlcoholGrams: Double, recordCount: Int) {
        self.player = player
        self.totalAlcoholGrams = totalAlcoholGrams
        self.recordCount = recordCount
    }
}

public enum AlcoholCalculator {
    private static let alcoholDensity = 0.8

    public static func pureAlcoholGrams(volumeMl: Double, abvPercent: Double, quantity: Double) -> Double {
        let value = volumeMl * abvPercent * alcoholDensity / 100 * quantity
        return (value * 10).rounded() / 10
    }
}

public enum QuantityValidator {
    public static let minValue: Double = 0.5
    public static let maxValue: Double = 99.0
    public static let step: Double = 0.5

    public static func isValid(_ value: Double) -> Bool {
        guard value >= minValue, value <= maxValue else { return false }
        let multiplied = value * 10
        return multiplied.truncatingRemainder(dividingBy: 5) == 0
    }

    public static func normalized(_ value: Double) -> Double {
        let clamped = Swift.min(Swift.max(value, minValue), maxValue)
        let stepped = (clamped / step).rounded() * step
        return (stepped * 10).rounded() / 10
    }
}

public enum PartyAggregator {
    public static func summarize(
        partyId: UUID,
        players: [Player],
        records: [DrinkRecord]
    ) -> [PlayerSummary] {
        let recordsByPlayer = Dictionary(grouping: records.filter { $0.partyId == partyId }, by: { $0.playerId })

        return players
            .filter { $0.partyId == partyId }
            .map { player in
                let playerRecords = recordsByPlayer[player.id, default: []]
                let total = playerRecords.reduce(0.0) { partial, record in
                    partial + AlcoholCalculator.pureAlcoholGrams(
                        volumeMl: record.volumeMlSnapshot,
                        abvPercent: record.abvPercentSnapshot,
                        quantity: record.quantity
                    )
                }
                return PlayerSummary(
                    player: player,
                    totalAlcoholGrams: (total * 10).rounded() / 10,
                    recordCount: playerRecords.count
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

public enum DefaultDrinkTemplates {
    public static func build() -> [DrinkTemplate] {
        [
            DrinkTemplate(name: "ビール", volumeMl: 350, abvPercent: 5, displayOrder: 1),
            DrinkTemplate(name: "ビール", volumeMl: 500, abvPercent: 5, displayOrder: 2),
            DrinkTemplate(name: "チューハイ", volumeMl: 350, abvPercent: 7, displayOrder: 3),
            DrinkTemplate(name: "ハイボール", volumeMl: 300, abvPercent: 7, displayOrder: 4),
            DrinkTemplate(name: "日本酒", volumeMl: 180, abvPercent: 15, displayOrder: 5)
        ]
    }
}
