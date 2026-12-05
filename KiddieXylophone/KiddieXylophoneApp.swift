import SwiftUI

@main
struct KiddieXylophoneApp: App {
    @State private var model = XylophoneModel()
    @State private var progress = ProgressStore()

    init() {
        ToneEngine.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(progress)
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            Tab("Play", systemImage: "pianokeys") { FreePlayView() }
            Tab("Songs", systemImage: "music.note.list") { SongsView() }
            Tab("Echo", systemImage: "brain.head.profile") { EchoGameView() }
            Tab("Settings", systemImage: "gearshape") { SettingsView() }
        }
    }
}
