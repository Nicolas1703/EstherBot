import SwiftUI

@main
struct TensionApp: App {
    @StateObject private var health = HealthStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(health)
                .task { await health.requestAuthorization() }
        }
    }
}
