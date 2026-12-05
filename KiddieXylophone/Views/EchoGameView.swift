import SwiftUI

/// A memory game: the xylophone plays a growing tune, the child plays it back.
struct EchoGameView: View {
    @Environment(XylophoneModel.self) private var model
    @Environment(ProgressStore.self) private var progress

    enum Phase { case idle, showing, yourTurn, gameOver }
    enum Level: String, CaseIterable, Identifiable {
        case easy, normal
        var id: String { rawValue }
        var title: String { self == .easy ? "Easy (4 bars)" : "Normal (8 bars)" }
        var bars: [Int] { self == .easy ? [0, 2, 4, 7] : Array(0..<8) }
    }

    @State private var phase: Phase = .idle
    @State private var sequence: [Int] = []
    @State private var inputIndex = 0
    @State private var level: Level = .easy
    @State private var task: Task<Void, Never>?
    @State private var message = "Listen, then play it back!"

    private var score: Int { max(0, sequence.count - (phase == .gameOver ? 1 : 0)) }

    var body: some View {
        NavigationStack {
            ZStack {
                PlayfulBackground()
                VStack(spacing: 14) {
                    scoreboard
                    Text(message)
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .multilineTextAlignment(.center)
                        .contentTransition(.numericText())
                        .animation(.default, value: message)
                    XylophoneView(enabled: phase != .showing,
                                  dimmed: phase == .idle ? [] : Set(0..<8).subtracting(level.bars)) { tapped($0) }
                        .padding(.horizontal)
                    controls.frame(height: 56)
                }
                .padding(.vertical)
            }
            .navigationTitle("Echo Game")
            .navigationBarTitleDisplayMode(.inline)
            .onDisappear { task?.cancel() }
        }
    }

    private var scoreboard: some View {
        HStack(spacing: 24) {
            VStack {
                Text("\(phase == .idle ? 0 : score)").font(.system(size: 34, weight: .heavy, design: .rounded))
                Text("Score").font(.caption).foregroundStyle(.secondary)
            }
            VStack {
                Text("\(progress.bestEcho)").font(.system(size: 34, weight: .heavy, design: .rounded))
                Text("Best").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 24).padding(.vertical, 8)
        .background(.white, in: Capsule())
    }

    @ViewBuilder private var controls: some View {
        switch phase {
        case .idle, .gameOver:
            HStack(spacing: 12) {
                Picker("Level", selection: $level) {
                    ForEach(Level.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.menu)
                .background(.white, in: Capsule())
                Button { start() } label: {
                    Label(phase == .idle ? "Start" : "Try again", systemImage: "play.fill")
                }
                .buttonStyle(BigButtonStyle(color: .green))
            }
        case .showing, .yourTurn:
            Button { task?.cancel(); phase = .idle; sequence = []; message = "Listen, then play it back!" } label: {
                Label("Stop", systemImage: "stop.fill")
            }
            .buttonStyle(BigButtonStyle(color: .gray))
        }
    }

    private func start() {
        sequence = []
        nextRound()
    }

    private func nextRound() {
        sequence.append(level.bars.randomElement()!)
        inputIndex = 0
        phase = .showing
        message = "Listen…"
        task?.cancel()
        task = Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.7))
            let gap = max(0.3, 0.6 - Double(sequence.count) * 0.02)
            for n in sequence {
                if Task.isCancelled { return }
                model.strike(n, lightFor: gap * 0.8)
                try? await Task.sleep(for: .seconds(gap))
            }
            if Task.isCancelled { return }
            phase = .yourTurn
            message = "Your turn! (\(sequence.count) note\(sequence.count == 1 ? "" : "s"))"
        }
    }

    private func tapped(_ index: Int) {
        guard phase == .yourTurn else { return }
        if index == sequence[inputIndex] {
            inputIndex += 1
            if inputIndex == sequence.count {
                phase = .showing
                message = ["Great!", "Awesome!", "You got it!", "Super!"].randomElement()!
                task = Task { @MainActor in
                    try? await Task.sleep(for: .seconds(0.8))
                    if !Task.isCancelled { nextRound() }
                }
            }
        } else {
            phase = .gameOver
            progress.record(echoScore: sequence.count - 1)
            message = "Oops! You remembered \(sequence.count - 1) note\(sequence.count - 1 == 1 ? "" : "s")."
        }
    }
}
