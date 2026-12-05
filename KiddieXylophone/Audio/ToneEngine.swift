import AVFoundation
import os

/// The sound of each instrument, made from a few sine partials with a decaying envelope.
/// Everything is synthesized live, so the app needs no audio files.
enum Instrument: String, CaseIterable, Identifiable {
    case xylophone, marimba, bells, musicBox

    var id: String { rawValue }

    var title: String {
        switch self {
        case .xylophone: "Xylophone"
        case .marimba: "Marimba"
        case .bells: "Bells"
        case .musicBox: "Music Box"
        }
    }

    var emoji: String {
        switch self {
        case .xylophone: "🎵"
        case .marimba: "🥁"
        case .bells: "🔔"
        case .musicBox: "🎁"
        }
    }

    /// (frequency ratio, amplitude) pairs.
    var partials: [(Double, Double)] {
        switch self {
        case .xylophone: [(1, 1), (3.0, 0.35), (6.0, 0.12)]
        case .marimba: [(1, 1), (4.0, 0.22), (9.9, 0.05)]
        case .bells: [(1, 1), (2.76, 0.55), (5.4, 0.35), (8.93, 0.2)]
        case .musicBox: [(1, 1), (2.0, 0.3), (3.0, 0.15), (4.0, 0.08)]
        }
    }

    /// Seconds for the sound to fade to about 1/1000 of its start.
    var decay: Double {
        switch self {
        case .xylophone: 0.7
        case .marimba: 1.1
        case .bells: 2.6
        case .musicBox: 1.4
        }
    }

    var octaveShift: Double {
        self == .musicBox ? 2 : 1
    }
}

private struct Voice {
    var phases: [Double]
    var increments: [Double]
    var amps: [Double]
    var gain: Double
    var decayPerSample: Double
    var attackSamples: Int
    var age: Int = 0
}

/// A small polyphonic synthesizer built on AVAudioEngine.
final class ToneEngine {
    static let shared = ToneEngine()

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode!
    private var voices: [Voice] = []
    private let lock = OSAllocatedUnfairLock()
    private var sampleRate: Double = 44_100
    private var started = false

    private init() {
        sourceNode = AVAudioSourceNode { [unowned self] _, _, frameCount, audioBufferList in
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
            lock.lock()
            defer { lock.unlock() }
            for frame in 0..<Int(frameCount) {
                var sample = 0.0
                for v in voices.indices {
                    var s = 0.0
                    for p in voices[v].phases.indices {
                        s += sin(voices[v].phases[p]) * voices[v].amps[p]
                        voices[v].phases[p] += voices[v].increments[p]
                        if voices[v].phases[p] > 2 * .pi { voices[v].phases[p] -= 2 * .pi }
                    }
                    let attack = min(1, Double(voices[v].age) / Double(voices[v].attackSamples))
                    sample += s * voices[v].gain * attack
                    voices[v].gain *= voices[v].decayPerSample
                    voices[v].age += 1
                }
                let out = Float(tanh(sample * 0.9) * 0.8)
                for buffer in buffers {
                    buffer.mData?.assumingMemoryBound(to: Float.self)[frame] = out
                }
            }
            voices.removeAll { $0.gain < 0.0005 }
            return noErr
        }
    }

    func start() {
        guard !started else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            sampleRate = session.sampleRate > 0 ? session.sampleRate : 44_100
            let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)
            engine.attach(sourceNode)
            engine.connect(sourceNode, to: engine.mainMixerNode, format: format)
            try engine.start()
            started = true
        } catch {
            print("Audio start failed: \(error)")
        }
    }

    func play(frequency: Double, instrument: Instrument, volume: Double = 0.45) {
        if !started { start() }
        let freq = frequency * instrument.octaveShift
        let partials = instrument.partials.filter { freq * $0.0 < sampleRate / 2.2 }
        let total = partials.reduce(0) { $0 + $1.1 }
        let voice = Voice(
            phases: partials.map { _ in 0 },
            increments: partials.map { 2 * .pi * freq * $0.0 / sampleRate },
            amps: partials.map { $0.1 / total },
            gain: volume,
            decayPerSample: pow(0.001, 1 / (instrument.decay * sampleRate)),
            attackSamples: max(1, Int(0.003 * sampleRate))
        )
        lock.lock()
        if voices.count > 12 { voices.removeFirst() }
        voices.append(voice)
        lock.unlock()
    }
}
