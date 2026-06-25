import SwiftUI

/// Circular avatar. Shows the client's photo if present, otherwise coloured initials.
struct AvatarView: View {
    let name: String
    var photoData: Data? = nil
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Theme.avatarColor(for: name).opacity(0.16)
                    .overlay(
                        Text(initials)
                            .font(.system(size: size * 0.36, weight: .semibold))
                            .foregroundStyle(Theme.avatarColor(for: name))
                    )
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }

    private var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap { $0.first }
        let result = String(letters).uppercased()
        return result.isEmpty ? "?" : result
    }
}
