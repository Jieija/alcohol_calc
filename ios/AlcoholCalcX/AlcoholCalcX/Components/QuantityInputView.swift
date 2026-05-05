import SwiftUI

struct QuantityInputView: View {
    @Binding var quantity: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Button("-") { quantity = QuantityRules.normalize(quantity - QuantityRules.step) }
                    .buttonStyle(.bordered)
                Text(String(format: "%.1f", quantity))
                    .font(.title2.bold())
                    .frame(minWidth: 70)
                Button("+") { quantity = QuantityRules.normalize(quantity + QuantityRules.step) }
                    .buttonStyle(.bordered)
            }

            TextField("0.5単位で入力", value: $quantity, format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .onChange(of: quantity) { _, newValue in
                    quantity = QuantityRules.normalize(newValue)
                }
        }
    }
}
