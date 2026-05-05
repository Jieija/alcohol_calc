import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var createPartyName = ""
    @Published var isCreatePartyPresented = false

    func createParty(in store: AppStore) -> Party? {
        let trimmed = createPartyName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        createPartyName = ""
        isCreatePartyPresented = false
        return store.createParty(name: trimmed)
    }
}
