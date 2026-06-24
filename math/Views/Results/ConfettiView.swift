//
//  ConfettiView.swift
//  math
//
//  Confetti celebration on quiz completion, built with a `TimelineView` +
//  `Canvas` particle system (as requested). Particles are generated once with
//  randomized kinematics and advanced by elapsed time; the view auto-stops
//  after the burst.
//

import SwiftUI

// MARK: - Particle

private struct ConfettiParticle {
    let x: Double            // horizontal start fraction (0...1)
    let delay: Double        // seconds before this particle launches
    let xVelocity: Double    // horizontal drift (points/sec)
    let yVelocity: Double    // initial upward velocity (points/sec, negative = up)
    let rotationSpeed: Double
    let size: Double
    let color: Color
    let isCircle: Bool
}

// MARK: - Confetti View

struct ConfettiView: View {
    /// Total lifetime of the effect in seconds.
    var duration: Double = 2.6

    private let gravity: Double = 520
    private let particles: [ConfettiParticle]

    @State private var startDate = Date()

    init(duration: Double = 2.6) {
        self.duration = duration
        self.particles = ConfettiView.makeParticles()
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSince(startDate)
                draw(in: context, size: size, t: t)
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: Drawing

    private func draw(in context: GraphicsContext, size: CGSize, t: Double) {
        for (index, particle) in particles.enumerated() {
            let localTime = t - particle.delay
            guard localTime >= 0, localTime <= duration else { continue }

            // Kinematics: position from velocity + gravity.
            let px = particle.x * size.width + particle.xVelocity * localTime
            let py = -20 + particle.yVelocity * localTime + 0.5 * gravity * localTime * localTime
            guard py < size.height + 40 else { continue }

            let rotation = Angle.degrees(particle.rotationSpeed * localTime)
            let fade = max(0, 1 - localTime / duration)

            var transform = context
            transform.translateBy(x: px, y: py)
            transform.rotate(by: rotation)
            transform.opacity = fade

            let rect = CGRect(x: -particle.size / 2, y: -particle.size / 2,
                              width: particle.size, height: particle.size * 0.6)
            let path = particle.isCircle ? Path(ellipseIn: rect) : Path(roundedRect: rect, cornerRadius: 1)
            transform.fill(path, with: .color(particle.color))
            _ = index
        }
    }

    // MARK: Particle generation

    private static func makeParticles() -> [ConfettiParticle] {
        let palette: [Color] = [
            Theme.accent, Theme.accentStrong, Theme.warning,
            Color(red: 0.49, green: 0.83, blue: 0.99),
            Color(red: 0.66, green: 0.55, blue: 0.98),
            .white
        ]
        return (0..<120).map { _ in
            ConfettiParticle(
                x: Double.random(in: 0.1...0.9),
                delay: Double.random(in: 0...0.5),
                xVelocity: Double.random(in: -140...140),
                yVelocity: Double.random(in: -360 ... -140),
                rotationSpeed: Double.random(in: -260...260),
                size: Double.random(in: 6...12),
                color: palette.randomElement() ?? Theme.accent,
                isCircle: Bool.random()
            )
        }
    }
}
