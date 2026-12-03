import SwiftUI

@main
struct StudioRetouchMobileApp: App {
    var body: some Scene {
        WindowGroup {
            EditorView()
                .preferredColorScheme(.dark)
        }
    }
}
