import SwiftUI

@main
struct TeacherHubApp: App {
    @StateObject private var store = TeacherStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .frame(minWidth: 1180, minHeight: 760)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
