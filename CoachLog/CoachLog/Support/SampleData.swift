import Foundation
import SwiftData

/// Seed data used by SwiftUI previews. Not inserted in the real app.
enum SampleData {
    @MainActor
    static func populate(_ context: ModelContext) {
        let clients = [
            Client(name: "James Carter",  age: 34, gender: .male,   weight: 82),
            Client(name: "Sara Mitchell", age: 28, gender: .female, weight: 61),
            Client(name: "David Kim",     age: 41, gender: .male,   weight: 88),
            Client(name: "Lucia Rossi",   age: 36, gender: .female, weight: 64)
        ]
        clients.forEach { context.insert($0) }
    }
}
