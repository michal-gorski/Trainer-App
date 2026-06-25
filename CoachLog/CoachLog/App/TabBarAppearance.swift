import SwiftUI

// iOS 18's new tab bar renderer ignores UITabBar.appearance() for icon tint colours.
// This modifier walks the UIKit responder chain to find the live UITabBar instance
// and sets tintColor / unselectedItemTintColor directly on it.

extension View {
    func tabBarColors(
        selected: Color = Theme.accent,
        unselected: Color = Theme.tabInactive
    ) -> some View {
        modifier(TabBarColorModifier(selected: selected, unselected: unselected))
    }
}

private struct TabBarColorModifier: ViewModifier {
    let selected: Color
    let unselected: Color

    func body(content: Content) -> some View {
        content.background(
            TabBarAccessor(selected: UIColor(selected), unselected: UIColor(unselected))
        )
    }
}

private struct TabBarAccessor: UIViewRepresentable {
    let selected: UIColor
    let unselected: UIColor

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isHidden = true
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            guard let tabBar = uiView.nearestTabBar() else { return }
            tabBar.tintColor           = selected
            tabBar.unselectedItemTintColor = unselected
        }
    }
}

private extension UIView {
    /// Walks the UIKit responder chain to find the enclosing UITabBarController's tab bar.
    func nearestTabBar() -> UITabBar? {
        var responder: UIResponder? = self
        while let r = responder {
            if let tbc = r as? UITabBarController { return tbc.tabBar }
            responder = r.next
        }
        return nil
    }
}
