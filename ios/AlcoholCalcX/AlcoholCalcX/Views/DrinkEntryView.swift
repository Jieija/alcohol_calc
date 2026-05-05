import SwiftUI

struct DrinkEntryView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let party: Party
    let player: Player

    @State private var selectedTemplate: DrinkTemplate?
    @State private var quantity: Double = 1.0

    var body: some View {
        NavigationStack {
            Form {
                Section("対象プレイヤー") {
                    Text(player.name)
                }

                Section("テンプレート") {
                    ForEach(store.templates.sorted { $0.displayOrder < $1.displayOrder }) { template in
                        Button {
                            selectedTemplate = template
                        } label: {
                            HStack {
                                Text(template.name)
                                Spacer()
                                Text("\(Int(template.volumeMl))ml / \(template.abvPercent, specifier: "%.0f")%")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section("数量") {
                    QuantityInputView(quantity: $quantity)
                    if let selectedTemplate {
                        let grams = AlcoholRules.grams(
                            volumeMl: selectedTemplate.volumeMl,
                            abvPercent: selectedTemplate.abvPercent,
                            quantity: quantity
                        )
                        Text("純アルコール量: \(grams, specifier: "%.1f")g")
                            .font(.headline)
                            .foregroundStyle(AppColor.accent)
                    }
                }
            }
            .navigationTitle("酒を登録")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("登録") {
                        guard let selectedTemplate else { return }
                        store.addRecord(party: party, player: player, template: selectedTemplate, quantity: quantity)
                        dismiss()
                    }
                    .disabled(selectedTemplate == nil)
                }
            }
        }
    }
}
