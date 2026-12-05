import SwiftUI

/// The eight bars of the xylophone: one octave of C major, C5 to C6.
struct Note: Identifiable, Hashable {
    let id: Int
    let name: String
    let solfege: String
    let semitone: Int
    let color: Color

    var frequency: Double { 523.25 * pow(2, Double(semitone) / 12) }

    static let all: [Note] = [
        Note(id: 0, name: "C", solfege: "Do", semitone: 0, color: Color(red: 0.95, green: 0.26, blue: 0.30)),
        Note(id: 1, name: "D", solfege: "Re", semitone: 2, color: Color(red: 1.00, green: 0.55, blue: 0.15)),
        Note(id: 2, name: "E", solfege: "Mi", semitone: 4, color: Color(red: 1.00, green: 0.80, blue: 0.10)),
        Note(id: 3, name: "F", solfege: "Fa", semitone: 5, color: Color(red: 0.35, green: 0.80, blue: 0.30)),
        Note(id: 4, name: "G", solfege: "Sol", semitone: 7, color: Color(red: 0.15, green: 0.70, blue: 0.85)),
        Note(id: 5, name: "A", solfege: "La", semitone: 9, color: Color(red: 0.25, green: 0.45, blue: 0.95)),
        Note(id: 6, name: "B", solfege: "Ti", semitone: 11, color: Color(red: 0.55, green: 0.35, blue: 0.90)),
        Note(id: 7, name: "C", solfege: "Do", semitone: 12, color: Color(red: 0.90, green: 0.35, blue: 0.75)),
    ]
}

enum LabelStyle: String, CaseIterable, Identifiable {
    case letters, solfege, none
    var id: String { rawValue }
    var title: String {
        switch self {
        case .letters: "C D E"
        case .solfege: "Do Re Mi"
        case .none: "None"
        }
    }
}

/// Shared state: which instrument is selected and which bars are lit up right now.
@Observable
final class XylophoneModel {
    var instrument: Instrument {
        didSet { UserDefaults.standard.set(instrument.rawValue, forKey: "instrument") }
    }
    var labelStyle: LabelStyle {
        didSet { UserDefaults.standard.set(labelStyle.rawValue, forKey: "labelStyle") }
    }
    var lit: Set<Int> = []
    private var litTokens: [Int: Int] = [:]

    init() {
        instrument = Instrument(rawValue: UserDefaults.standard.string(forKey: "instrument") ?? "") ?? .xylophone
        labelStyle = LabelStyle(rawValue: UserDefaults.standard.string(forKey: "labelStyle") ?? "") ?? .letters
    }

    func label(for note: Note) -> String? {
        switch labelStyle {
        case .letters: note.name
        case .solfege: note.solfege
        case .none: nil
        }
    }

    /// Plays a bar and lights it briefly.
    func strike(_ index: Int, lightFor seconds: Double = 0.25) {
        ToneEngine.shared.play(frequency: Note.all[index].frequency, instrument: instrument)
        lit.insert(index)
        let token = (litTokens[index] ?? 0) + 1
        litTokens[index] = token
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(seconds))
            if litTokens[index] == token { lit.remove(index) }
        }
    }
}
