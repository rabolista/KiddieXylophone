import SwiftUI

/// Free play, with a recorder so kids can save and replay their own tunes.
struct FreePlayView: View {
    @Environment(XylophoneModel.self) private var model
    @Environment(ProgressStore.self) private var progress

    @State private var isRecording = false
    @State private var recordStart = Date()
    @State private var hits: [Recording.Hit] = []
    @State private var showSave = false
    @State private var newName = ""
    @State private var playingID: UUID?
    @State private var playback: Task<Void, Never>?
    @State private var showRecordings = false

    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulBackground()
                VStack(spacing: 12) {
                    InstrumentPicker()
                    XylophoneView { index in
                        guard isRecording else { return }
                        hits.append(.init(note: index, time: Date().timeIntervalSince(recordStart)))
                    }
                    .padding(.horizontal)
                    recorderBar
                }
                .padding(.vertical)
            }
            .navigationTitle("Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showRecordings = true } label: {
                        Label("My Songs", systemImage: "music.note.list")
                    }
                }
            }
            .sheet(isPresented: $showRecordings) { recordingsSheet }
            .alert("Name your song", isPresented: $showSave) {
                TextField("My song", text: $newName)
                Button("Save") { saveRecording() }
                Button("Throw away", role: .destructive) { hits = [] }
            }
        }
    }

    private var recorderBar: some View {
        HStack(spacing: 16) {
            if isRecording {
                TimelineView(.periodic(from: .now, by: 0.5)) { ctx in
                    Label("\(Int(ctx.date.timeIntervalSince(recordStart)))s  •  \(hits.count) notes",
                          systemImage: "record.circle")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(.red)
                        .symbolEffect(.pulse)
                }
                Button("Stop") { stopRecording() }
                    .buttonStyle(BigButtonStyle(color: .gray))
            } else {
                Button {
                    hits = []
                    recordStart = .now
                    isRecording = true
                } label: {
                    Label("Record", systemImage: "record.circle.fill")
                }
                .buttonStyle(BigButtonStyle(color: .red))

                if let latest = progress.recordings.first {
                    Button {
                        play(latest)
                    } label: {
                        Label(playingID == latest.id ? "Stop" : "Play last", systemImage: playingID == latest.id ? "stop.fill" : "play.fill")
                    }
                    .buttonStyle(BigButtonStyle(color: .green))
                }
            }
        }
        .frame(height: 56)
    }

    private var recordingsSheet: some View {
        NavigationStack {
            List {
                if progress.recordings.isEmpty {
                    ContentUnavailableView("No songs yet", systemImage: "music.mic",
                                           description: Text("Tap Record, play some bars, then tap Stop."))
                }
                ForEach(progress.recordings) { rec in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(rec.name).font(.headline)
                            Text("\(rec.hits.count) notes • \(Int(rec.duration.rounded()))s • \(Instrument(rawValue: rec.instrument)?.title ?? "")")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button { play(rec) } label: {
                            Image(systemName: playingID == rec.id ? "stop.circle.fill" : "play.circle.fill")
                                .font(.title)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.tint)
                    }
                }
                .onDelete { progress.delete(at: $0) }
            }
            .navigationTitle("My Songs")
            .toolbar { EditButton() }
        }
        .presentationDetents([.medium, .large])
    }

    private func stopRecording() {
        isRecording = false
        guard !hits.isEmpty else { return }
        newName = "Song \(progress.recordings.count + 1)"
        showSave = true
    }

    private func saveRecording() {
        let start = hits.first?.time ?? 0
        let normalized = hits.map { Recording.Hit(note: $0.note, time: $0.time - start) }
        let name = newName.trimmingCharacters(in: .whitespaces)
        progress.save(Recording(name: name.isEmpty ? "My song" : name,
                                instrument: model.instrument.rawValue, hits: normalized))
        hits = []
    }

    private func play(_ rec: Recording) {
        playback?.cancel()
        if playingID == rec.id { playingID = nil; return }
        playingID = rec.id
        let saved = model.instrument
        if let inst = Instrument(rawValue: rec.instrument) { model.instrument = inst }
        playback = Task { @MainActor in
            let start = Date()
            for hit in rec.hits {
                let wait = hit.time - Date().timeIntervalSince(start)
                if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
                if Task.isCancelled { break }
                model.strike(hit.note)
            }
            try? await Task.sleep(for: .seconds(0.5))
            model.instrument = saved
            if playingID == rec.id { playingID = nil }
        }
    }
}
