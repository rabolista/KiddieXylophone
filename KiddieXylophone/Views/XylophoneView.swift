import SwiftUI

/// The eight rainbow bars. Tap a bar, or slide a finger across them for a glissando.
struct XylophoneView: View {
    @Environment(XylophoneModel.self) private var model
    /// A bar to pulse as a hint (used by play-along and the tutorial).
    var hint: Int? = nil
    var enabled: Bool = true
    /// Bars that are faded out and can't be played (e.g. Echo game easy mode).
    var dimmed: Set<Int> = []
    var onStrike: (Int) -> Void = { _ in }

    @State private var lastIndex: Int?
    @State private var pulse = false

    var body: some View {
        GeometryReader { geo in
            let count = Note.all.count
            let spacing = max(6, geo.size.width * 0.015)
            let barWidth = (geo.size.width - spacing * CGFloat(count - 1)) / CGFloat(count)

            HStack(alignment: .center, spacing: spacing) {
                ForEach(Note.all) { note in
                    bar(note, height: geo.size.height * (1.0 - CGFloat(note.id) * 0.065))
                        .frame(width: barWidth)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(rails(height: geo.size.height))
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard enabled else { return }
                        // A fresh touch always starts at zero translation: forget the previous bar
                        // so quick repeated taps on the same bar each play.
                        if value.translation == .zero { lastIndex = nil }
                        let index = Int(value.location.x / (barWidth + spacing))
                        guard (0..<count).contains(index), index != lastIndex, !dimmed.contains(index) else { return }
                        lastIndex = index
                        model.strike(index)
                        onStrike(index)
                    }
                    .onEnded { _ in lastIndex = nil }
            )
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) { pulse = true }
        }
    }

    private func bar(_ note: Note, height: CGFloat) -> some View {
        let isLit = model.lit.contains(note.id)
        let isHint = hint == note.id
        return RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [note.color.opacity(0.85), note.color, note.color.opacity(0.75)],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .overlay {
                VStack {
                    peg
                    Spacer()
                    if let label = model.label(for: note) {
                        Text(label)
                            .font(.system(size: 44, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.25), radius: 1, y: 1)
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                    }
                    Spacer()
                    peg
                }
                .padding(.vertical, 16)
                .padding(.horizontal, 4)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.white, lineWidth: isHint ? (pulse ? 6 : 2) : 0)
                    .shadow(color: .white, radius: isHint ? 8 : 0)
            }
            .brightness(isLit ? 0.25 : 0)
            .scaleEffect(isLit ? 0.94 : 1)
            .shadow(color: note.color.opacity(isLit ? 0.9 : 0.35), radius: isLit ? 16 : 5, y: isLit ? 0 : 4)
            .frame(height: height)
            .animation(.spring(response: 0.18, dampingFraction: 0.5), value: isLit)
            .opacity(dimmed.contains(note.id) ? 0.25 : (enabled ? 1 : 0.7))
            .accessibilityElement()
            .accessibilityLabel("\(note.name) bar")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { model.strike(note.id); onStrike(note.id) }
    }

    private var peg: some View {
        Circle()
            .fill(.white.opacity(0.85))
            .frame(width: 10, height: 10)
            .shadow(radius: 1)
    }

    private func rails(height: CGFloat) -> some View {
        VStack {
            Capsule().fill(Color.brown.opacity(0.55)).frame(height: 10)
                .rotationEffect(.degrees(2.5))
                .padding(.top, 22)
            Spacer()
            Capsule().fill(Color.brown.opacity(0.55)).frame(height: 10)
                .rotationEffect(.degrees(-2.5))
                .padding(.bottom, 22)
        }
        .padding(.horizontal, -8)
    }
}
