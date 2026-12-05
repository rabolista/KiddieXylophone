import Foundation

/// Traditional, public-domain children's tunes, written on the eight bars (0 = C ... 7 = high C).
struct Song: Identifiable, Hashable {
    let id: String
    let title: String
    let emoji: String
    let notes: [Int]
    /// Length of each note in beats (same count as `notes`).
    let beats: [Double]

    var difficulty: Int {
        switch notes.count {
        case ..<20: 1
        case ..<40: 2
        default: 3
        }
    }

    static let all: [Song] = [
        Song(id: "hotcross", title: "Hot Cross Buns", emoji: "🥐",
             notes: [2, 1, 0, 2, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 1, 0],
             beats: [1, 1, 2, 1, 1, 2, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 1, 1, 2]),
        Song(id: "mary", title: "Mary Had a Little Lamb", emoji: "🐑",
             notes: [2, 1, 0, 1, 2, 2, 2, 1, 1, 1, 2, 4, 4, 2, 1, 0, 1, 2, 2, 2, 2, 1, 1, 2, 1, 0],
             beats: [1, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4]),
        Song(id: "twinkle", title: "Twinkle Twinkle Little Star", emoji: "⭐️",
             notes: [0, 0, 4, 4, 5, 5, 4, 3, 3, 2, 2, 1, 1, 0,
                     4, 4, 3, 3, 2, 2, 1, 4, 4, 3, 3, 2, 2, 1,
                     0, 0, 4, 4, 5, 5, 4, 3, 3, 2, 2, 1, 1, 0],
             beats: [1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2,
                     1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2,
                     1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2]),
        Song(id: "row", title: "Row, Row, Row Your Boat", emoji: "🚣",
             notes: [0, 0, 0, 1, 2, 2, 1, 2, 3, 4, 7, 7, 7, 4, 4, 4, 2, 2, 2, 0, 0, 0, 4, 3, 2, 1, 0],
             beats: [1.5, 1.5, 1, 0.5, 1.5, 1, 0.5, 1, 0.5, 3, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 1, 0.5, 1, 0.5, 3]),
        Song(id: "london", title: "London Bridge", emoji: "🌉",
             notes: [4, 5, 4, 3, 2, 3, 4, 1, 2, 3, 2, 3, 4, 4, 5, 4, 3, 2, 3, 4, 1, 4, 2, 0],
             beats: [1.5, 0.5, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 2, 1.5, 0.5, 1, 1, 1, 1, 2, 2, 2, 1, 3]),
        Song(id: "ode", title: "Ode to Joy", emoji: "🎻",
             notes: [2, 2, 3, 4, 4, 3, 2, 1, 0, 0, 1, 2, 2, 1, 1,
                     2, 2, 3, 4, 4, 3, 2, 1, 0, 0, 1, 2, 1, 0, 0],
             beats: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.5, 0.5, 2,
                     1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.5, 0.5, 2]),
        Song(id: "jingle", title: "Jingle Bells", emoji: "🛷",
             notes: [2, 2, 2, 2, 2, 2, 2, 4, 0, 1, 2, 3, 3, 3, 3, 3, 2, 2, 2, 2, 1, 1, 2, 1, 4],
             beats: [1, 1, 2, 1, 1, 2, 1, 1, 1.5, 0.5, 4, 1, 1, 1.5, 0.5, 1, 1, 1, 0.5, 0.5, 1, 1, 1, 2, 2]),
        Song(id: "scale", title: "Up and Down the Rainbow", emoji: "🌈",
             notes: [0, 1, 2, 3, 4, 5, 6, 7, 7, 6, 5, 4, 3, 2, 1, 0],
             beats: [1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 2]),
    ]
}
