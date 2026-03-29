import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(0)

            FoodTrackingView()
                .tabItem {
                    Label("Food", systemImage: "fork.knife")
                }
                .tag(1)

            RunInputView()
                .tabItem {
                    Label("Run", systemImage: "figure.run")
                }
                .tag(2)

            CarbAdviceView()
                .tabItem {
                    Label("Advice", systemImage: "brain.head.profile")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(4)
        }
        .tint(Color.frPrimary)
    }
}

#Preview {
    ContentView()
        .modelContainer(SampleData.previewContainer)
}
