import Foundation
import AVFoundation
import UIKit
import Combine

/// 音频引擎：离线神经语音旁白 + 原创音效 + 系统语音兜底。
final class AudioEngine: NSObject, ObservableObject, AVAudioPlayerDelegate {
    private var voicePlayer: AVAudioPlayer?
    private var sfxPlayers: [AVAudioPlayer] = []
    private let synth = AVSpeechSynthesizer()
    private var configured = false

    /// 首次使用时配置音频会话：即使 iPad 静音键打开，学习语音也能播放。
    func configure() {
        guard !configured else { return }
        configured = true
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
    }

    private func ensureActive() {
        configure()
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    // MARK: - 音效

    func playSFX(_ name: String, enabled: Bool = true, volume: Float = 1.0) {
        guard enabled else { return }
        ensureActive()
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a") else { return }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = volume
            player.delegate = self
            player.prepareToPlay()
            player.play()
            sfxPlayers.append(player)
            if sfxPlayers.count > 10 {
                sfxPlayers.removeFirst(sfxPlayers.count - 10)
            }
        } catch {
            // 音效失败不阻断学习流程
        }
    }

    func stopEffects() {
        sfxPlayers.forEach { $0.stop() }
        sfxPlayers.removeAll()
    }

    // MARK: - 旁白

    func speak(key: String, fallback: String, enabled: Bool) {
        guard enabled else { return }
        ensureActive()
        stopVoice()

        if let url = Bundle.main.url(forResource: key, withExtension: "mp3"),
           let player = try? AVAudioPlayer(contentsOf: url) {
            voicePlayer = player
            player.prepareToPlay()
            player.play()
            return
        }

        // 极端情况下音频文件缺失：退回系统语音，保证仍有声音
        let utterance = AVSpeechUtterance(string: fallback)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.46
        utterance.pitchMultiplier = 1.05
        synth.speak(utterance)
    }

    func stopVoice() {
        voicePlayer?.stop()
        voicePlayer = nil
        if synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }
    }

    func stopAll() {
        stopVoice()
        stopEffects()
    }

    // MARK: - AVAudioPlayerDelegate

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        sfxPlayers.removeAll { $0 === player }
    }
}
