import SwiftUI
import SwiftData

@main
struct CoachLogApp: App {
    /// One shared on-device SwiftData store for the whole app.
    let modelContainer: ModelContainer

    init() {
        CoachLogApp.configureTabBarAppearance()
        do {
            let schema = Schema([
                Client.self,
                Exercise.self
                // Register future models here as they're added:
                // TrainingDay.self, ExerciseLog.self, ExerciseSet.self
            ])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    /// Called once at launch before any views are created, so UIKit appearance
    /// proxies are guaranteed to take effect on iOS 18's new TabView rendering path.
    private static func configureTabBarAppearance() {
        let bar = UITabBarAppearance()
        bar.configureWithOpaqueBackground()
        bar.backgroundColor = .white

        let item = UITabBarItemAppearance(style: .stacked)
        let font = UIFont.systemFont(ofSize: 10, weight: .medium)
        item.normal.titleTextAttributes   = [.font: font, .foregroundColor: UIColor(Theme.tabInactive)]
        item.selected.titleTextAttributes = [.font: font, .foregroundColor: UIColor(Theme.accent)]
        item.normal.iconColor             = UIColor(Theme.tabInactive)
        item.selected.iconColor           = UIColor(Theme.accent)

        bar.stackedLayoutAppearance = item
        UITabBar.appearance().standardAppearance     = bar
        UITabBar.appearance().scrollEdgeAppearance   = bar
        UITabBar.appearance().unselectedItemTintColor = UIColor(Theme.tabInactive)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(modelContainer)
    }
}
