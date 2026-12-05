import SwiftUI

struct SongsView: View {
    @Environment(ProgressStore.self) private var progress
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isWide: Bool { sizeClass == .regular }
    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: isWide ? 280 : 160), spacing: isWide ? 24 : 14)]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulBackground()
                ScrollView {
                    HStack {
                        Image(systemName: "star.fill").foregroundStyle(.yellow)
                        Text("\(progress.totalStars) of \(Song.all.count * 3) stars")
                            .font(.system(.headline, design: .rounded))
                    }
                    .padding(.top, 4)

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(Song.all) { song in
                            NavigationLink(value: song) {
                                card(song)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Songs")
            .navigationDestination(for: Song.self) { SongPlayView(song: $0) }
        }
    }

    private func card(_ song: Song) -> some View {
        VStack(spacing: isWide ? 14 : 8) {
            Text(song.emoji).font(.system(size: isWide ? 96 : 48))
            Text(song.title)
                .font(.system(isWide ? .title2 : .headline, design: .rounded, weight: .semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
            HStack {
                Text(String(repeating: "●", count: song.difficulty) + String(repeating: "○", count: 3 - song.difficulty))
                    .font(.caption2).foregroundStyle(.secondary)
                Spacer()
                StarsView(count: progress.stars[song.id] ?? 0, size: isWide ? 22 : 12)
            }
        }
        .padding(isWide ? 28 : 16)
        .frame(maxWidth: .infinity)
        .background(.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
    }
}

/// Listen to a song, then play it along with glowing hints. Earn up to three stars.
struct SongPlayView: View {
    let song: Song

    @Environment(XylophoneModel.self) private var model
    @Environment(ProgressStore.self) private var progress

    enum Phase { case ready, listening, playing, finished }

    @State private var phase: Phase = .ready
    @State private var position = 0
    @State private var mistakes = 0
    @State private var earned = 0
    @State private var demo: Task<Void, Never>?
    @State private var shake = 0

    var body: some View {
        ZStack {
            PlayfulBackground()
            VStack(spacing: 14) {
                header
                noteStrip
                XylophoneView(hint: phase == .playing ? song.notes[safe: position] : nil,
                              enabled: phase != .listening) { tapped(index: $0) }
                    .padding(.horizontal)
                    .modifier(Shake(amount: CGFloat(shake)))
                controls.frame(height: 56)
            }
            .padding(.vertical)

            if phase == .finished { celebration }
        }
        .navigationTitle(song.title)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { demo?.cancel() }
    }

    private var header: some View {
        HStack {
            Text(song.emoji).font(.largeTitle)
            VStack(alignment: .leading) {
                Text(statusText).font(.system(.headline, design: .rounded))
                ProgressView(value: Double(position), total: Double(song.notes.count))
                    .tint(.accentColor)
            }
            StarsView(count: progress.stars[song.id] ?? 0)
        }
        .padding(.horizontal)
    }

    private var statusText: String {
        switch phase {
        case .ready: "Listen first, or start playing!"
        case .listening: "Listen…"
        case .playing: "Tap the glowing bar • \(position)/\(song.notes.count)"
        case .finished: "You did it!"
        }
    }

    /// The next few notes as coloured dots, so kids can read ahead.
    private var noteStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(song.notes.enumerated()), id: \.offset) { i, n in
                        let note = Note.all[n]
                        Circle()
                            .fill(note.color.opacity(i < position ? 0.3 : 1))
                            .frame(width: i == position ? 30 : 22, height: i == position ? 30 : 22)
                            .overlay(Text(model.label(for: note) ?? "").font(.system(size: 10, weight: .bold)).foregroundStyle(.white))
                            .id(i)
                    }
                }
                .padding(.horizontal)
                .animation(.spring, value: position)
            }
            .frame(height: 34)
            .onChange(of: position) { _, new in
                withAnimation { proxy.scrollTo(max(0, new - 2), anchor: .leading) }
            }
        }
    }

    @ViewBuilder private var controls: some View {
        HStack(spacing: 14) {
            switch phase {
            case .ready, .finished:
                Button { listen() } label: { Label("Listen", systemImage: "ear") }
                    .buttonStyle(BigButtonStyle(color: .orange))
                Button { startPlaying() } label: { Label("Play", systemImage: "hand.tap.fill") }
                    .buttonStyle(BigButtonStyle(color: .green))
            case .listening:
                Button { demo?.cancel(); phase = .ready; position = 0 } label: { Label("Stop", systemImage: "stop.fill") }
                    .buttonStyle(BigButtonStyle(color: .gray))
            case .playing:
                Button { startPlaying() } label: { Label("Restart", systemImage: "arrow.counterclockwise") }
                    .buttonStyle(BigButtonStyle(color: .gray))
            }
        }
    }

    private var celebration: some View {
        VStack(spacing: 14) {
            Text("🎉").font(.system(size: 70))
            Text("Great playing!").font(.system(.largeTitle, design: .rounded, weight: .heavy))
            StarsView(count: earned, size: 40)
            Text(mistakes == 0 ? "Perfect, no mistakes!" : "\(mistakes) oops\(mistakes == 1 ? "" : "es")")
                .font(.system(.title3, design: .rounded))
            Button("Play again") { startPlaying() }
                .buttonStyle(BigButtonStyle(color: .green))
            Button("Close") { phase = .ready; position = 0 }
                .font(.system(.headline, design: .rounded))
        }
        .padding(30)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .transition(.scale.combined(with: .opacity))
    }

    private func listen() {
        demo?.cancel()
        phase = .listening
        position = 0
        demo = Task { @MainActor in
            let beat = 0.42
            for (i, n) in song.notes.enumerated() {
                if Task.isCancelled { return }
                position = i
                model.strike(n, lightFor: 0.3)
                try? await Task.sleep(for: .seconds(song.beats[i] * beat))
            }
            position = song.notes.count
            try? await Task.sleep(for: .seconds(0.4))
            if !Task.isCancelled { phase = .ready; position = 0 }
        }
    }

    private func startPlaying() {
        demo?.cancel()
        position = 0
        mistakes = 0
        withAnimation { phase = .playing }
    }

    private func tapped(index: Int) {
        guard phase == .playing, position < song.notes.count else { return }
        if index == song.notes[position] {
            position += 1
            if position == song.notes.count { finish() }
        } else {
            mistakes += 1
            withAnimation(.linear(duration: 0.3)) { shake += 1 }
        }
    }

    private func finish() {
        earned = mistakes == 0 ? 3 : (mistakes <= 3 ? 2 : 1)
        progress.record(stars: earned, for: song)
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.4))
            for n in [0, 2, 4, 7] {
                model.strike(n)
                try? await Task.sleep(for: .seconds(0.09))
            }
        }
        withAnimation(.spring) { phase = .finished }
    }
}

struct Shake: GeometryEffect {
    var amount: CGFloat
    var animatableData: CGFloat {
        get { amount }
        set { amount = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 8 * sin(amount * .pi * 4), y: 0))
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
