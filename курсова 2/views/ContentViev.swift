import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: HistoryViewModel
    @ObservedObject var favoritesManager: FavoritesManager
    @State private var showingDatePicker = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Селектор дати
                DateSelectorView(
                    selectedDate: $viewModel.selectedDate,
                    showingDatePicker: $showingDatePicker
                ) {
                    Task {
                        await viewModel.loadEvents(for: viewModel.selectedDate)
                    }
                }
                
                // Список подій
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Завантаження подій...")
                        .progressViewStyle(.circular)
                    Spacer()
                } else if let error = viewModel.errorMessage {
                    ErrorView(message: error) {
                        Task {
                            await viewModel.refresh()
                        }
                    }
                } else if viewModel.events.isEmpty {
                    EmptyStateView()
                } else {
                    EventListView(
                        events: viewModel.events,
                        favoritesManager: favoritesManager
                    )
                }
            }
            .navigationTitle("Історичні Події")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await viewModel.refresh()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        }
    }
}

// MARK: - Date Selector View
struct DateSelectorView: View {
    @Binding var selectedDate: Date
    @Binding var showingDatePicker: Bool
    let onDateChanged: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: {
                withAnimation {
                    showingDatePicker.toggle()
                }
            }) {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                    Text(selectedDate.formatted(date: .long, time: .omitted))
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                        .rotationEffect(.degrees(showingDatePicker ? 180 : 0))
                        .animation(.easeInOut, value: showingDatePicker)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            }
            .padding(.horizontal)
            
            if showingDatePicker {
                DatePicker(
                    "",
                    selection: $selectedDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding(.horizontal)
                .onChange(of: selectedDate) { _ in
                    onDateChanged()
                    withAnimation {
                        showingDatePicker = false
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.vertical)
    }
}

// MARK: - Event List View
struct EventListView: View {
    let events: [HistoricalEvent]
    @ObservedObject var favoritesManager: FavoritesManager
    
    var body: some View {
        List(events) { event in
            NavigationLink(destination: EventDetailView(
                event: event,
                favoritesManager: favoritesManager
            )) {
                EventCardView(
                    event: event,
                    isFavorite: favoritesManager.isFavorite(event)
                ) {
                    favoritesManager.toggleFavorite(event)
                }
            }
        }
        .listStyle(.plain)
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("Немає подій для цієї дати")
                .font(.headline)
                .foregroundColor(.gray)
            Text("Спробуйте вибрати іншу дату")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    let retry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            Text("Помилка")
                .font(.title2)
                .fontWeight(.bold)
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            Button(action: retry) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Спробувати знову")
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding()
    }
}

#Preview {
    ContentView(
        viewModel: HistoryViewModel(),
        favoritesManager: FavoritesManager()
    )
}
