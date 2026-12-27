import SwiftUI

extension View {
    func loadOnce(
        id: some Equatable,
        isLoaded: @escaping @MainActor () -> Bool,
        load: @escaping @MainActor () async -> Void) -> some View
    {
        self.modifier(LoadOnce(id: id, isLoaded: isLoaded, load: load))
    }
}

private struct LoadOnce<ID: Equatable>: ViewModifier {
    let id: ID
    let isLoaded: @MainActor () -> Bool
    let load: @MainActor () async -> Void
    @State private var startedID: ID?

    func body(content: Content) -> some View {
        content.task(id: self.id) {
            guard self.startedID != self.id || !self.isLoaded() else { return }
            self.startedID = self.id
            await self.load()
        }
    }
}
