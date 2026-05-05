import SwiftUI

struct EditDrinkRecordSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let record: DrinkRecord

    @State private var selectedTemplate: DrinkTemplate?
    @State private var quantity: Double = 1.0

    var body: some View {
        NavigationStack {
            Form {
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
                }

                Section {
                    Button(role: .destructive) {
                        store.deleteRecord(record)
                        dismiss()
                    } label: {
                        Label("記録を削除", systemImage: "trash.fill")
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppColor.destructive)
                }
            }
            .navigationTitle("記録編集")
            .onAppear {
                quantity = record.quantity
                selectedTemplate = store.templates.first(where: { $0.id == record.templateId })
                    ?? store.templates.first
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        guard let selectedTemplate else { return }
                        store.updateRecord(record, template: selectedTemplate, quantity: quantity)
                        dismiss()
                    }
                }
            }
        }
    }
}
