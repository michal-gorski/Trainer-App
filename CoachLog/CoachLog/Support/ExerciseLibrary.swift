import Foundation
import SwiftData

/// The exercises every new install starts with, plus the one-time seeding
/// logic that inserts them when the store is empty.
enum ExerciseLibrary {

    /// 10 common barbell/dumbbell/bodyweight movements spread across Push / Pull / Legs.
    static func builtIns() -> [Exercise] {
        [
            // Push
            Exercise(name: "Bench Press",            muscleGroup: .chest,     equipment: .barbell,    category: .push, iconName: "dumbbell.fill",                          colorIndex: 0),
            Exercise(name: "Overhead Press",         muscleGroup: .shoulders, equipment: .barbell,    category: .push, iconName: "figure.strengthtraining.traditional",    colorIndex: 4),
            Exercise(name: "Incline Dumbbell Press", muscleGroup: .chest,     equipment: .dumbbell,   category: .push, iconName: "dumbbell.fill",                          colorIndex: 0),
            Exercise(name: "Triceps Pushdown",       muscleGroup: .arms,      equipment: .cable,      category: .push, iconName: "figure.strengthtraining.functional",     colorIndex: 2),
            // Pull
            Exercise(name: "Deadlift",               muscleGroup: .back,      equipment: .barbell,    category: .pull, iconName: "figure.strengthtraining.traditional",    colorIndex: 2),
            Exercise(name: "Pull-up",                muscleGroup: .back,      equipment: .bodyweight, category: .pull, iconName: "figure.climbing",                        colorIndex: 3),
            Exercise(name: "Barbell Row",            muscleGroup: .back,      equipment: .barbell,    category: .pull, iconName: "dumbbell.fill",                          colorIndex: 5),
            Exercise(name: "Dumbbell Curl",          muscleGroup: .arms,      equipment: .dumbbell,   category: .pull, iconName: "dumbbell.fill",                          colorIndex: 4),
            // Legs
            Exercise(name: "Back Squat",             muscleGroup: .legs,      equipment: .barbell,    category: .legs, iconName: "figure.strengthtraining.traditional",    colorIndex: 1),
            Exercise(name: "Romanian Deadlift",      muscleGroup: .legs,      equipment: .barbell,    category: .legs, iconName: "figure.flexibility",                     colorIndex: 1)
        ]
    }

    /// Inserts the built-in library the first time the app runs (when no
    /// exercises exist yet). Safe to call on every launch — it's a no-op
    /// once the store is populated.
    @MainActor
    static func seedIfNeeded(_ context: ModelContext) {
        let existing = (try? context.fetchCount(FetchDescriptor<Exercise>())) ?? 0
        guard existing == 0 else { return }
        builtIns().forEach { context.insert($0) }
        try? context.save()
    }
}
