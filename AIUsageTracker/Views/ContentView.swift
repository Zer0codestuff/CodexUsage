import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = AIUsageTrackerViewModel()

    var body: some View {
        TabView {
            DashboardView(refresher: viewModel.refresher)
                .tabItem { Label("Dashboard", systemImage: "gauge.with.dots.needle.33percent") }
            SettingsView(viewModel: viewModel)
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .task {
            viewModel.startPeriodicRefresh()
        }
        .onOpenURL { url in
            Task { await viewModel.handleOpenURL(url) }
        }
    }
}

#Preview {
    ContentView()
}
