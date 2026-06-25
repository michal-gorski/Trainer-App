import SwiftUI

/// Icon + colour picker used inside the exercise editor. Binds directly to the
/// SF Symbol name and the palette colour index being edited.
struct IconPickerView: View {
    @Binding var iconName: String
    @Binding var colorIndex: Int

    /// Curated SF Symbols that read well as small gym icons.
    static let icons: [String] = [
        "dumbbell.fill",
        "figure.strengthtraining.traditional",
        "figure.strengthtraining.functional",
        "figure.core.training",
        "figure.cross.training",
        "figure.flexibility",
        "figure.mixed.cardio",
        "figure.climbing",
        "figure.run",
        "figure.walk",
        "bolt.fill",
        "flame.fill",
        "heart.fill",
        "scalemass.fill",
        "stopwatch.fill",
        "trophy.fill"
    ]

    private var tint: Color { Theme.iconColor(at: colorIndex) }

    private let iconColumns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: 6
    )

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            // Colour swatches
            HStack(spacing: 12) {
                ForEach(Theme.avatarPalette.indices, id: \.self) { index in
                    Circle()
                        .fill(Theme.iconColor(at: index))
                        .frame(width: 30, height: 30)
                        .overlay(
                            Circle()
                                .stroke(Color.primary.opacity(colorIndex == index ? 0.9 : 0),
                                        lineWidth: 2)
                                .padding(-3)
                        )
                        .onTapGesture { colorIndex = index }
                        .accessibilityLabel("Colour \(index + 1)")
                        .accessibilityAddTraits(colorIndex == index ? .isSelected : [])
                }
                Spacer(minLength: 0)
            }

            // Icon grid
            LazyVGrid(columns: iconColumns, spacing: 12) {
                ForEach(Self.icons, id: \.self) { symbol in
                    let isSelected = iconName == symbol
                    Button {
                        iconName = symbol
                    } label: {
                        Image(systemName: symbol)
                            .font(.system(size: 20, weight: .semibold))
                            .frame(width: 46, height: 46)
                            .foregroundStyle(isSelected ? Color.white : tint)
                            .background(isSelected ? tint : tint.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(symbol)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}

#Preview {
    struct Wrapper: View {
        @State var icon = "dumbbell.fill"
        @State var color = 0
        var body: some View {
            IconPickerView(iconName: $icon, colorIndex: $color)
                .padding()
        }
    }
    return Wrapper()
}
