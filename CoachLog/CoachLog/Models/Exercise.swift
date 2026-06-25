import Foundation
import SwiftData

/// A gym exercise type in the coach's library (e.g. "Bench Press").
/// Joins `Client` as the second SwiftData model; future `ExerciseLog` /
/// `ExerciseSet` records will reference an `Exercise` via relationships.
@Model
final class Exercise {
    var name: String
    var muscleGroup: MuscleGroup
    var equipment: Equipment
    var category: ExerciseCategory
    var iconName: String        // SF Symbol name shown on the card
    var colorIndex: Int         // index into Theme.avatarPalette for the tint
    var createdAt: Date

    init(
        name: String = "",
        muscleGroup: MuscleGroup = .chest,
        equipment: Equipment = .barbell,
        category: ExerciseCategory = .push,
        iconName: String = "dumbbell.fill",
        colorIndex: Int = 0,
        createdAt: Date = .now
    ) {
        self.name = name
        self.muscleGroup = muscleGroup
        self.equipment = equipment
        self.category = category
        self.iconName = iconName
        self.colorIndex = colorIndex
        self.createdAt = createdAt
    }
}

extension Exercise {
    /// "Chest · Barbell" subtitle shown under the exercise name.
    var subtitle: String { "\(muscleGroup.label) · \(equipment.label)" }
}

// MARK: - Supporting enums

/// Push / Pull / Legs — drives the filter chips at the top of the screen.
enum ExerciseCategory: String, Codable, CaseIterable, Identifiable {
    case push = "Push"
    case pull = "Pull"
    case legs = "Legs"

    var id: String { rawValue }
    var label: String { rawValue }
}

/// Primary muscle group an exercise targets.
enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest     = "Chest"
    case back      = "Back"
    case shoulders = "Shoulders"
    case arms      = "Arms"
    case legs      = "Legs"
    case glutes    = "Glutes"
    case core      = "Core"
    case fullBody  = "Full Body"

    var id: String { rawValue }
    var label: String { rawValue }
}

/// Equipment an exercise uses.
enum Equipment: String, Codable, CaseIterable, Identifiable {
    case barbell    = "Barbell"
    case dumbbell   = "Dumbbell"
    case bodyweight = "Bodyweight"
    case machine    = "Machine"
    case cable      = "Cable"
    case kettlebell = "Kettlebell"
    case band       = "Band"

    var id: String { rawValue }
    var label: String { rawValue }
}
