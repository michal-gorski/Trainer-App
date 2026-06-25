import SwiftUI
import SwiftData

/// Add / edit / delete an exercise. Presented as a sheet.
/// Pass `nil` (or use `ExerciseEditView()`) to create a new exercise.
struct ExerciseEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let exercise: Exercise?

    // Local edit buffer so Cancel discards cleanly and Save writes explicitly.
    @State private var name: String
    @State private var muscleGroup: MuscleGroup
    @State private var equipment: Equipment
    @State private var category: ExerciseCategory
    @State private var iconName: String
    @State private var colorIndex: Int
    @State private var showDeleteConfirm = false

    init(exercise: Exercise? = nil) {
        self.exercise = exercise
        _name        = State(initialValue: exercise?.name ?? "")
        _muscleGroup = State(initialValue: exercise?.muscleGroup ?? .chest)
        _equipment   = State(initialValue: exercise?.equipment ?? .barbell)
        _category    = State(initialValue: exercise?.category ?? .push)
        _iconName    = State(initialValue: exercise?.iconName ?? "dumbbell.fill")
        _colorIndex  = State(initialValue: exercise?.colorIndex ?? 0)
    }

    private var isEditing: Bool { exercise != nil }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var tint: Color { Theme.iconColor(at: colorIndex) }

    var body: some View {
        NavigationStack {
            Form {
                // Live preview header
                Section {
                    VStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(tint.opacity(0.16))
                            .frame(width: 72, height: 72)
                            .overlay(
                                Image(systemName: iconName)
                                    .font(.system(size: 32, weight: .semibold))
                                    .foregroundStyle(tint)
                            )
                        Text(name.isEmpty ? "New Exercise" : name)
                            .font(.headline)
                            .foregroundStyle(Theme.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .listRowBackground(Color.clear)
                }

                Section("Details") {
                    LabeledTextField(label: "Name", text: $name,
                                     placeholder: "Exercise name",
                                     autocapitalization: .words)

                    Picker("Muscle", selection: $muscleGroup) {
                        ForEach(MuscleGroup.allCases) { Text($0.label).tag($0) }
                    }
                    Picker("Equipment", selection: $equipment) {
                        ForEach(Equipment.allCases) { Text($0.label).tag($0) }
                    }
                }

                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(ExerciseCategory.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section("Icon") {
                    IconPickerView(iconName: $iconName, colorIndex: $colorIndex)
                        .padding(.vertical, 4)
                }

                if isEditing {
                    Section {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Text("Delete exercise").frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(isEditing ? "Edit Exercise" : "New Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: save) {
                    Text("Save changes")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .background(isValid ? Theme.accent : Theme.accent.opacity(0.4))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button))
                .padding(.horizontal)
                .padding(.bottom, 8)
                .disabled(!isValid)
            }
            .confirmationDialog("Delete this exercise?",
                                isPresented: $showDeleteConfirm,
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) { deleteExercise() }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - Actions

    private func save() {
        guard isValid else { return }
        let trimmedName = name.trimmingCharacters(in: .whitespaces)

        if let exercise {                     // editing
            exercise.name = trimmedName
            exercise.muscleGroup = muscleGroup
            exercise.equipment = equipment
            exercise.category = category
            exercise.iconName = iconName
            exercise.colorIndex = colorIndex
        } else {                              // creating
            context.insert(
                Exercise(name: trimmedName,
                         muscleGroup: muscleGroup,
                         equipment: equipment,
                         category: category,
                         iconName: iconName,
                         colorIndex: colorIndex)
            )
        }
        try? context.save()
        dismiss()
    }

    private func deleteExercise() {
        if let exercise {
            context.delete(exercise)
            try? context.save()
        }
        dismiss()
    }
}

#Preview("Edit") {
    let container = try! ModelContainer(
        for: Exercise.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let sample = Exercise(name: "Bench Press", muscleGroup: .chest,
                          equipment: .barbell, category: .push)
    container.mainContext.insert(sample)
    return ExerciseEditView(exercise: sample)
        .modelContainer(container)
}

#Preview("Add") {
    let container = try! ModelContainer(
        for: Exercise.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    return ExerciseEditView()
        .modelContainer(container)
}
