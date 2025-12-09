import SwiftUI

struct FavoritesView: View {
    @ObservedObject var favoritesManager: FavoritesManager
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            Group {
                if favoritesManager.favorites.isEmpty {
                    EmptyFavoritesView()
                } else {
                    FavoritesList(favoritesManager: favoritesManager)
                }
            }
            .navigationTitle("Улюблені")
            .toolbar {
                if !favoritesManager.favorites.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
            .alert("Очистити улюблені?", isPresented: $showingDeleteAlert) {
                Button("Скасувати", role: .cancel) {}
                Button("Очистити", role: .destructive) {
                    withAnimation {
                        favoritesManager.clearAllFavorites()
                    }
                }
            } message: {
                Text("Всі улюблені події будуть видалені. Цю дію неможливо скасувати.")
            }
        }
    }
}

// MARK: - Empty Favorites View
struct EmptyFavoritesView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "star.slash")
                .font(.system(size: 70))
                .foregroundColor(.gray)
            
            Text("Немає улюблених подій")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("Додайте події в улюблені, щоб побачити їх тут")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding()
    }
}

// MARK: - Favorites List
struct FavoritesList: View {
    @ObservedObject var favoritesManager: FavoritesManager
    
    var body: some View {
        List {
            ForEach(favoritesManager.favorites) { event in
                NavigationLink(destination: EventDetailView(
                    event: event,
                    favoritesManager: favoritesManager
                )) {
                    EventCardView(
                        event: event,
                        isFavorite: true
                    ) {
                        withAnimation {
                            favoritesManager.toggleFavorite(event)
                        }
                    }
                }
            }
            .onDelete { indexSet in
                indexSet.forEach { index in
                    let event = favoritesManager.favorites[index]
                    withAnimation {
                        favoritesManager.toggleFavorite(event)
                    }
                }
            }
        }
        .listStyle(.plain)
    }
}

#Preview {
    FavoritesView(favoritesManager: FavoritesManager())
}
