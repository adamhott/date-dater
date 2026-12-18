import SwiftUI

@main
struct VesperApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(model)
                .tint(Theme.violet)
                .preferredColorScheme(.dark)
        }
    }
}
