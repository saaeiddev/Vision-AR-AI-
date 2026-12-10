import SwiftUI

@main
struct VisionARApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environment(\.layoutDirection, model.isPersian ? .rightToLeft : .leftToRight)
                .preferredColorScheme(.dark)
        }
    }
}
