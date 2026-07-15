import SwiftUI

@main
struct CrosswordAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    await CrosswordDataStore.shared.refresh()
                }
        }
    }
}
