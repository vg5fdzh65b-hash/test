import AVFoundation
import Observation

/// Reads journey texts aloud with the device's own voice. Nothing is sent off the device,
/// and the text stays visible while it is spoken.
@MainActor
@Observable
final class SpeechReader: NSObject {
    static let shared = SpeechReader()

    /// The item currently being read, for example a journey step or the Psalm card.
    private(set) var speakingID: String?
    /// UTF-16 range of the word being spoken inside `spokenText`.
    private(set) var spokenRange: NSRange?
    private(set) var spokenText = ""

    private let synthesizer = AVSpeechSynthesizer()
    private var currentUtterance: ObjectIdentifier?

    override private init() {
        super.init()
        synthesizer.delegate = self
    }

    func isSpeaking(_ id: String) -> Bool {
        speakingID == id
    }

    func toggle(id: String, text: String, pace: ReadingPace) {
        if speakingID == id {
            stop()
        } else {
            speak(id: id, text: text, pace: pace)
        }
    }

    func speak(id: String, text: String, pace: ReadingPace) {
        synthesizer.stopSpeaking(at: .immediate)
        activateAudioSession()

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = Self.preferredVoice()
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * pace.rateMultiplier
        utterance.preUtteranceDelay = 0.15
        utterance.postUtteranceDelay = 0.2

        currentUtterance = ObjectIdentifier(utterance)
        speakingID = id
        spokenText = text
        spokenRange = nil
        synthesizer.speak(utterance)
    }

    func stop() {
        currentUtterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        finish()
    }

    private func finish() {
        speakingID = nil
        spokenRange = nil
        spokenText = ""
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func activateAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
    }

    /// Prefers an enhanced or premium voice the person has already downloaded.
    static func preferredVoice() -> AVSpeechSynthesisVoice? {
        let language = Bundle.main.preferredLocalizations.first ?? "de"
        let code = language.hasPrefix("de") ? "de-DE" : "en-US"
        let voices = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language == code && !$0.voiceTraits.contains(.isNoveltyVoice)
        }
        return voices.max { $0.quality.rawValue < $1.quality.rawValue }
            ?? AVSpeechSynthesisVoice(language: code)
    }

    fileprivate func didSpeak(range: NSRange, utterance: ObjectIdentifier) {
        guard utterance == currentUtterance else { return }
        spokenRange = range
    }

    fileprivate func didEnd(utterance: ObjectIdentifier) {
        guard utterance == currentUtterance else { return }
        currentUtterance = nil
        finish()
    }
}

extension SpeechReader: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        willSpeakRangeOfSpeechString characterRange: NSRange,
        utterance: AVSpeechUtterance
    ) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.didSpeak(range: characterRange, utterance: id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.didEnd(utterance: id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.didEnd(utterance: id) }
    }
}
