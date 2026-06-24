//
//  SoundService.swift
//  math
//
//  Short feedback tones for correct/wrong/complete. The web app ships no audio
//  assets (FEATURE_SUMMARY §11), so rather than bundle binary `.mp3`/`.caf`
//  files this service synthesizes tiny PCM tones at runtime with AVAudioEngine.
//
//  NOTE: Synthesizing avoids committing binary blobs to the repo while still
//  delivering the requested sound feedback. The session category is `.ambient`
//  so the iOS silent switch is respected (no sound when muted), matching the
//  task's requirement.
//

import Foundation
import AVFoundation

// MARK: - Sound Service

@MainActor
final class SoundService {

    static let shared = SoundService()

    /// Whether sound is enabled (driven by user settings).
    var isEnabled = true

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let sampleRate: Double = 44_100
    private var isConfigured = false

    private init() {}

    // MARK: Setup

    /// Configures the audio session (`.ambient` respects the silent switch) and
    /// wires the player node into the engine. Called lazily on first playback.
    private func configureIfNeeded() {
        guard !isConfigured else { return }
        isConfigured = true

        #if os(iOS)
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // NOTE: If the session can't be configured we silently degrade —
            // sound is non-essential feedback.
        }
        #endif

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)
        engine.attach(player)
        if let format {
            engine.connect(player, to: engine.mainMixerNode, format: format)
        }

        do {
            try engine.start()
        } catch {
            isConfigured = false
        }
    }

    // MARK: Tone synthesis

    /// Builds a short sine tone with a quick attack/decay envelope.
    private func makeTone(frequency: Double, duration: Double, volume: Float = 0.35) -> AVAudioPCMBuffer? {
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else { return nil }
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return nil }
        buffer.frameLength = frameCount

        guard let channel = buffer.floatChannelData?[0] else { return nil }
        let attack = Double(frameCount) * 0.1
        let release = Double(frameCount) * 0.4

        for frame in 0..<Int(frameCount) {
            let position = Double(frame)
            let sample = sin(2.0 * Double.pi * frequency * position / sampleRate)

            // Simple linear attack/release envelope to avoid clicks.
            var envelope = 1.0
            if position < attack {
                envelope = position / attack
            } else if position > Double(frameCount) - release {
                envelope = max(0, (Double(frameCount) - position) / release)
            }

            channel[frame] = Float(sample * envelope) * volume
        }
        return buffer
    }

    private func play(_ buffer: AVAudioPCMBuffer?) {
        guard isEnabled, let buffer else { return }
        configureIfNeeded()
        guard engine.isRunning else { return }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        player.play()
    }

    // MARK: Events

    /// Bright rising tone for a correct answer.
    func correct() {
        play(makeTone(frequency: 880, duration: 0.09))
    }

    /// Low short tone for a wrong submission.
    func wrong() {
        play(makeTone(frequency: 220, duration: 0.13))
    }

    /// Pleasant tone for finishing a session.
    func complete() {
        play(makeTone(frequency: 660, duration: 0.18, volume: 0.4))
    }
}
