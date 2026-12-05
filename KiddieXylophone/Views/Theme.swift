import SwiftUI

/// A soft, playful background used across the app.
struct PlayfulBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Color(red: 1.0, green: 0.97, blue: 0.88), Color(red: 0.88, green: 0.94, blue: 1.0)],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct BigButtonStyle: ButtonStyle {
    var color: Color = .accentColor

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.title3, design: .rounded, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(color, in: Capsule())
            .shadow(color: color.opacity(0.4), radius: 6, y: 3)
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

struct StarsView: View {
    let count: Int
    var size: CGFloat = 16

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { i in
                Image(systemName: i < count ? "star.fill" : "star")
                    .foregroundStyle(i < count ? .yellow : .gray.opacity(0.4))
                    .font(.system(size: size, weight: .bold))
            }
        }
        .accessibilityLabel("\(count) of 3 stars")
    }
}

/// Instrument chooser shown at the top of play screens.
struct InstrumentPicker: View {
    @Environment(XylophoneModel.self) private var model

    var body: some View {
        @Bindable var model = model
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Instrument.allCases) { inst in
                    Button {
                        model.instrument = inst
                        ToneEngine.shared.play(frequency: Note.all[4].frequency, instrument: inst)
                    } label: {
                        Text("\(inst.emoji) \(inst.title)")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(model.instrument == inst ? Color.accentColor : Color.white,
                                        in: Capsule())
                            .foregroundStyle(model.instrument == inst ? .white : .primary)
                            .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }
}
