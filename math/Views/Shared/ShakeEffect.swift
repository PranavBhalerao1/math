//
//  ShakeEffect.swift
//  math
//
//  Wrong-answer shake built with `.keyframeAnimator`, as requested. Driven by
//  an incrementing trigger so each wrong submission replays the animation.
//

import SwiftUI

// MARK: - Shake Modifier

private struct ShakeModifier: ViewModifier {
    var trigger: Int

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: 0.0, trigger: trigger) { view, offset in
            view.offset(x: offset)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(-12, duration: 0.06)
                CubicKeyframe(12, duration: 0.06)
                CubicKeyframe(-9, duration: 0.06)
                CubicKeyframe(9, duration: 0.06)
                CubicKeyframe(-5, duration: 0.06)
                CubicKeyframe(0, duration: 0.06)
            }
        }
    }
}

extension View {
    /// Replays a horizontal shake whenever `trigger` changes.
    func shake(trigger: Int) -> some View {
        modifier(ShakeModifier(trigger: trigger))
    }
}
