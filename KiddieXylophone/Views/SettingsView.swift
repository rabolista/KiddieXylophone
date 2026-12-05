import SwiftUI

struct SettingsView: View {
    @Environment(XylophoneModel.self) private var model
    @Environment(ProgressStore.self) private var progress

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            Form {
                Section("Sound") {
                    Picker("Instrument", selection: $model.instrument) {
                        ForEach(Instrument.allCases) { Text("\($0.emoji) \($0.title)").tag($0) }
                    }
                }
                Section("Bar labels") {
                    Picker("Labels", selection: $model.labelStyle) {
                        ForEach(LabelStyle.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Progress") {
                    LabeledContent("Song stars", value: "\(progress.totalStars) of \(Song.all.count * 3)")
                    LabeledContent("Best Echo score", value: "\(progress.bestEcho)")
                    LabeledContent("Saved songs", value: "\(progress.recordings.count)")
                }
                Section("For grown-ups") {
                    Text("Kiddie Xylophone has no ads, no in-app purchases and no links out of the app. It collects no data: stars, scores and recordings stay on this device.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
