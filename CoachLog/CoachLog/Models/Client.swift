import Foundation
import SwiftData

/// A personal-training client. This is the first SwiftData model in the app;
/// Exercise / TrainingDay / ExerciseLog / ExerciseSet will join it later and
/// link back to Client via relationships.
@Model
final class Client {
    var name: String
    var age: Int
    var gender: Gender
    var weight: Double          // stored in kilograms
    var photoData: Data?        // optional profile photo (JPEG/PNG bytes)
    var createdAt: Date

    init(
        name: String = "",
        age: Int = 30,
        gender: Gender = .male,
        weight: Double = 70,
        photoData: Data? = nil,
        createdAt: Date = .now
    ) {
        self.name = name
        self.age = age
        self.gender = gender
        self.weight = weight
        self.photoData = photoData
        self.createdAt = createdAt
    }
}

extension Client {
    /// "JC"-style initials used by the avatar.
    var initials: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
        let result = String(letters).uppercased()
        return result.isEmpty ? "?" : result
    }

    /// "34 · 82 kg · Male" subtitle shown in the client list.
    var summaryLine: String {
        let w = weight.formatted(.number.precision(.fractionLength(0...1)))
        return "\(age) · \(w) kg · \(gender.label)"
    }
}
