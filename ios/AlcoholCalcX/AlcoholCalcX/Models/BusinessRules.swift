import Foundation

enum QuantityRules {
    static let minValue: Double = 0.5
    static let maxValue: Double = 99.0
    static let step: Double = 0.5

    static func normalize(_ value: Double) -> Double {
        let clamped = Swift.min(Swift.max(value, minValue), maxValue)
        let stepped = (clamped / step).rounded() * step
        return (stepped * 10).rounded() / 10
    }

    static func isValid(_ value: Double) -> Bool {
        value >= minValue && value <= maxValue && ((value * 10).truncatingRemainder(dividingBy: 5) == 0)
    }
}

enum AlcoholRules {
    static func grams(volumeMl: Double, abvPercent: Double, quantity: Double) -> Double {
        let raw = volumeMl * abvPercent * 0.8 / 100.0 * quantity
        return (raw * 10).rounded() / 10
    }
}

enum DefaultTemplates {
    static let all: [DrinkTemplate] = [
        DrinkTemplate(name: "ビール", volumeMl: 350, abvPercent: 5, displayOrder: 1),
        DrinkTemplate(name: "ビール", volumeMl: 500, abvPercent: 5, displayOrder: 2),
        DrinkTemplate(name: "チューハイ", volumeMl: 350, abvPercent: 7, displayOrder: 3),
        DrinkTemplate(name: "ハイボール", volumeMl: 300, abvPercent: 7, displayOrder: 4),
        DrinkTemplate(name: "日本酒", volumeMl: 180, abvPercent: 15, displayOrder: 5)
    ]
}
