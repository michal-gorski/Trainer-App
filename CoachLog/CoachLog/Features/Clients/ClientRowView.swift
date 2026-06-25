import SwiftUI

/// A single client row: avatar + name + "34 · 82 kg · Male" summary.
struct ClientRowView: View {
    let client: Client

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            AvatarView(name: client.name, photoData: client.photoData, size: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(client.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(client.summaryLine)
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
