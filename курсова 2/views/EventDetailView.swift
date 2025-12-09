import SwiftUI

struct EventDetailView: View {
    let event: HistoricalEvent
    @ObservedObject var favoritesManager: FavoritesManager
    @State private var isSharing = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Заголовок з роком
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(event.formattedYear)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(10)
                        
                        Spacer()
                        
                        // Кнопка улюбленого
                        Button(action: {
                            withAnimation {
                                favoritesManager.toggleFavorite(event)
                            }
                        }) {
                            Image(systemName: favoritesManager.isFavorite(event) ? "star.fill" : "star")
                                .font(.title2)
                                .foregroundColor(favoritesManager.isFavorite(event) ? .yellow : .gray)
                        }
                    }
                    
                    Text(event.displayDate)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)
                
                // Назва події
                VStack(alignment: .leading, spacing: 8) {
                    Text("Подія")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Text(event.title)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Divider()
                
                // Опис події
                VStack(alignment: .leading, spacing: 12) {
                    Text("Детальний опис")
                        .font(.headline)
                    
                    Text(event.description)
                        .font(.body)
                        .lineSpacing(6)
                        .foregroundColor(.primary)
                }
                
                // Кнопка поділитися
                Button(action: { isSharing = true }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Поділитися")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.top, 8)
                
                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isSharing) {
            ShareSheet(items: [
                """
                📅 \(event.title) (\(event.year))
                
                \(event.description)
                
                Дата: \(event.displayDate)
                """
            ])
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NavigationView {
        EventDetailView(
            event: HistoricalEvent(
                title: "Високадка на Місяці",
                date: "20/07",
                description: "20 липня 1969 року американський астронавт Нейл Армстронг став першою людиною, яка ступила на поверхню Місяця в рамках місії Apollo 11.",
                year: 1969
            ),
            favoritesManager: FavoritesManager()
        )
    }
}
