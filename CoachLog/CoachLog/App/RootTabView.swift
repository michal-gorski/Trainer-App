import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.modelContext) private var context
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // 1. The Screen Content
            Group {
                switch selectedTab {
                case 0: ClientsListView()
                case 1: ExercisesView()
                case 2: HistoryView()
                case 3: ProgressDashboardView()
                default: ClientsListView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // 2. Your Custom Floating Capsule Tab Bar
            HStack(spacing: 0) {
                tabItem(index: 0, title: "Clients", systemImage: "person.2")
                tabItem(index: 1, title: "Exercises", systemImage: "dumbbell")
                tabItem(index: 2, title: "History", systemImage: "clock")
                tabItem(index: 3, title: "Progress", systemImage: "chart.line.uptrend.xyaxis")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            )
            .padding(.horizontal, 24)
            .padding(.bottom, 20) // Floating spacing from bottom screen edge
        }
        // Prevents content from being completely hidden behind your custom floating bar
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: 60)
        }
        // Seed the built-in exercise library on first launch.
        .task {
            ExerciseLibrary.seedIfNeeded(context)
        }
    }
    
    // Helper View Builder for individual tabs
    @ViewBuilder
    private func tabItem(index: Int, title: String, systemImage: String) -> some View {
        let isSelected = selectedTab == index
        
        Button(action: { selectedTab = index }) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 22, weight: .medium))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            // Active vs Inactive Colors
            .foregroundColor(isSelected ? .blue : .gray.opacity(0.5)) // <- Exact light gray color control here!
            .padding(.vertical, 10)
            .background(
                Group {
                    if isSelected {
                        Capsule()
                            .fill(Color.gray.opacity(0.15)) // Gray selection bubble
                    }
                }
            )
        }
    }
}

