import Foundation

/// Stars earned per song, best Echo score and saved recordings, kept on device only.
@Observable
final class ProgressStore {
    private(set) var stars: [String: Int]
    private(set) var bestEcho: Int
    private(set) var recordings: [Recording]

    private let defaults = UserDefaults.standard

    init() {
        // Used only when capturing App Store screenshots (launch argument -demoData).
        if ProcessInfo.processInfo.arguments.contains("-demoData") {
            defaults.set(["hotcross": 3, "mary": 3, "twinkle": 2, "row": 1, "scale": 3], forKey: "stars")
            defaults.set(7, forKey: "bestEcho")
        }
        stars = (defaults.dictionary(forKey: "stars") as? [String: Int]) ?? [:]
        bestEcho = defaults.integer(forKey: "bestEcho")
        if let data = defaults.data(forKey: "recordings"),
           let saved = try? JSONDecoder().decode([Recording].self, from: data) {
            recordings = saved
        } else {
            recordings = []
        }
    }

    var totalStars: Int { stars.values.reduce(0, +) }

    func record(stars count: Int, for song: Song) {
        guard count > (stars[song.id] ?? 0) else { return }
        stars[song.id] = count
        defaults.set(stars, forKey: "stars")
    }

    func record(echoScore: Int) {
        guard echoScore > bestEcho else { return }
        bestEcho = echoScore
        defaults.set(bestEcho, forKey: "bestEcho")
    }

    func save(_ recording: Recording) {
        recordings.insert(recording, at: 0)
        persistRecordings()
    }

    func delete(at offsets: IndexSet) {
        recordings.remove(atOffsets: offsets)
        persistRecordings()
    }

    func rename(_ recording: Recording, to name: String) {
        guard let i = recordings.firstIndex(where: { $0.id == recording.id }) else { return }
        recordings[i].name = name
        persistRecordings()
    }

    private func persistRecordings() {
        if let data = try? JSONEncoder().encode(recordings) {
            defaults.set(data, forKey: "recordings")
        }
    }
}

struct Recording: Identifiable, Codable, Hashable {
    struct Hit: Codable, Hashable {
        let note: Int
        let time: Double
    }

    var id = UUID()
    var name: String
    var date = Date()
    var instrument: String
    var hits: [Hit]

    var duration: Double { hits.last?.time ?? 0 }
}
