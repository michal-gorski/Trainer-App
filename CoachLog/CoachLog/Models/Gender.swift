import Foundation

/// Client gender. String-backed so it stores cleanly as a SwiftData attribute.
enum Gender: String, Codable, CaseIterable, Identifiable {
    case male = "Male"
    case female = "Female"
    case other = "Other"

    var id: String { rawValue }
    var label: String { rawValue }
}
