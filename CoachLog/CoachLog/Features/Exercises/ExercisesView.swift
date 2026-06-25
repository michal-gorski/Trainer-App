import SwiftUI
import SwiftData

/// The Exercises tab: a category-filtered grid of exercise tiles with
/// add (toolbar +), edit (tap), and delete (long-press menu).
struct ExercisesView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: \Exercise.name, order: .forward) private var exercises: [Exercise]

    @State private var selectedCategory: ExerciseCategory? = nil   // nil == "All"
    @State private var exerciseToEdit: Exercise?
    @State private var isPresentingAdd = false

    private let columns = [
        GridItem(.flexible(), spacing: Theme.Spacing.md),
        GridItem(.flexible(), spacing: Theme.Spacing.md)
    ]

    private var filteredExercises: [Exercise] {
        guard let selectedCategory else { return exercises }
        return exercises.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                filterBar

                LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                    ForEach(filteredExercises) { exercise in
                        Button {
                            exerciseToEdit = exercise
                        } label: {
                            ExerciseCardView(exercise: exercise)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                exerciseToEdit = exercise
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                delete(exercise)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 4)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .background(Theme.background)
            .navigationTitle("Exercises")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.headline)
                    }
                    .accessibilityLabel("Add exercise")
                }
            }
            .overlay {
                if filteredExercises.isEmpty {
                    ContentUnavailableView(
                        "No exercises",
                        systemImage: "dumbbell",
                        description: Text(selectedCategory == nil
                                          ? "Tap + to add your first exercise."
                                          : "No exercises in this category yet.")
                    )
                }
            }
            .sheet(item: $exerciseToEdit) { exercise in
                ExerciseEditView(exercise: exercise)
            }
            .sheet(isPresented: $isPresentingAdd) {
                ExerciseEditView()
            }
        }
    }

    // MARK: - Filter chips

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                chip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(ExerciseCategory.allCases) { category in
                    chip(title: category.label, isSelected: selectedCategory == category) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
        }
    }

    private func chip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? .white : Theme.textPrimary)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(isSelected ? Theme.accent : Theme.card)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }

    // MARK: - Actions

    private func delete(_ exercise: Exercise) {
        context.delete(exercise)
        try? context.save()
    }
}

#Preview {
    let container = try! ModelContainer(
        for: Exercise.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    ExerciseLibrary.builtIns().forEach { container.mainContext.insert($0) }
    return ExercisesView()
        .modelContainer(container)
}
