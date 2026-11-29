import SwiftUI

@main
struct DandelionApp: App {
    @StateObject private var store = PasswordStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
        #if os(macOS)
        .windowResizability(.contentSize)
        .defaultSize(width: 720, height: 520)
        .windowStyle(.hiddenTitleBar)
        #endif
    }
}
