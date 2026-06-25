import SwiftUI

/// Placeholder used by the not-yet-built tabs.
struct ComingSoonView: View {
    let title: String
    var body: some View {
        ContentUnavailableView(
            "\(title) coming soon",
            systemImage: "hammer",
            description: Text("This screen is part of the scaffold and is next on the build list.")
        )
        .navigationTitle(title)
    }
}
