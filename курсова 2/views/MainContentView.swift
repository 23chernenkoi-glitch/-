import SwiftUI

struct MainContentView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @StateObject private var favoritesManager = FavoritesManager()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ContentView(
                viewModel: viewModel,
                favoritesManager: favoritesManager
            )
            .tabItem {
                Label("Події", systemImage: "calendar")
            }
            .tag(0)
            
            FavoritesView(favoritesManager: favoritesManager)
                .tabItem {
                    Label("Улюблені", systemImage: "star.fill")
                }
                .tag(1)
        }
        .task {
            await viewModel.loadTodayEvents()
        }
    }
}

#Preview {
    MainContentView()
}
