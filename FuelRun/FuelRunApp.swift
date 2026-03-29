import SwiftUI
import SwiftData

@main
struct FuelRunApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            UserProfile.self,
            FoodItem.self,
            FuelLog.self,
            RunEntry.self
        ])
    }
}

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    var body: some View {
        Group {
            if let profile = profiles.first, profile.hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView()
            }
        }
        .task {
            if profiles.isEmpty {
                SampleData.populateIfNeeded(context: modelContext)
            }
        }
    }
}
