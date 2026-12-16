import SwiftUI

// Second Brain — one app with all your apps inside it.
// Local-first: all data lives on the device (UserDefaults / JSON files).
// No cloud account, no server upload unless the user turns sync on in Settings.
@main
struct SecondBrainApp: App {
    @StateObject private var store = BrainStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onAppear {
                    // Ask for local notifications once, for reminders like "Touch grass".
                    NotificationManager.shared.requestPermission()
                }
        }
    }
}
