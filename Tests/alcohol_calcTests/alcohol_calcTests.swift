import XCTest
@testable import alcohol_calc

final class AlcoholCalcTests: XCTestCase {
    func testPureAlcoholCalculation() {
        let grams = AlcoholCalculator.pureAlcoholGrams(volumeMl: 500, abvPercent: 5, quantity: 1)
        XCTAssertEqual(grams, 20.0)
    }

    func testQuantityValidationStep() {
        XCTAssertTrue(QuantityValidator.isValid(0.5))
        XCTAssertTrue(QuantityValidator.isValid(1.0))
        XCTAssertTrue(QuantityValidator.isValid(1.5))
        XCTAssertFalse(QuantityValidator.isValid(1.3))
    }

    func testQuantityNormalization() {
        XCTAssertEqual(QuantityValidator.normalized(0.1), 0.5)
        XCTAssertEqual(QuantityValidator.normalized(1.3), 1.5)
        XCTAssertEqual(QuantityValidator.normalized(150.0), 99.0)
    }

    func testPlayerAggregationAndSort() {
        let partyId = UUID()
        let templateId = UUID()

        let playerA = Player(partyId: partyId, name: "A", sortOrder: 2)
        let playerB = Player(partyId: partyId, name: "B", sortOrder: 1)

        let records = [
            DrinkRecord(
                partyId: partyId,
                playerId: playerA.id,
                templateId: templateId,
                templateSnapshotName: "ビール",
                volumeMlSnapshot: 500,
                abvPercentSnapshot: 5,
                quantity: 1
            ),
            DrinkRecord(
                partyId: partyId,
                playerId: playerB.id,
                templateId: templateId,
                templateSnapshotName: "ビール",
                volumeMlSnapshot: 350,
                abvPercentSnapshot: 5,
                quantity: 1
            )
        ]

        let summaries = PartyAggregator.summarize(
            partyId: partyId,
            players: [playerA, playerB],
            records: records
        )

        XCTAssertEqual(summaries.count, 2)
        XCTAssertEqual(summaries[0].player.name, "A")
        XCTAssertEqual(summaries[0].totalAlcoholGrams, 20.0)
        XCTAssertEqual(summaries[1].player.name, "B")
        XCTAssertEqual(summaries[1].totalAlcoholGrams, 14.0)
    }

    func testDefaultTemplates() {
        let templates = DefaultDrinkTemplates.build()
        XCTAssertEqual(templates.count, 5)
        XCTAssertEqual(templates[0].name, "ビール")
        XCTAssertEqual(templates[4].name, "日本酒")
    }
}
