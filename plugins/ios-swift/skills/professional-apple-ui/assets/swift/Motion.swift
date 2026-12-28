import SwiftUI

// The app's motion, in one place. Copied from Forgeloom's professional-apple-ui
// skill. Needs iOS 17 / macOS 14. `AppTheme.bounce` comes from the style.
// Every modifier here already has its Reduce Motion version.

/// Motion tokens. A literal duration or curve in a view is a bug, like a literal color.
nonisolated enum Motion {
    /// Finger or pointer down and up.
    static let press = Animation.spring(duration: 0.22, bounce: AppTheme.bounce)
    /// A value, color or status changes in place.
    static let state = Animation.easeInOut(duration: 0.25)
    /// Something moves, grows, or is inserted or removed.
    static let move = Animation.spring(duration: 0.42, bounce: AppTheme.bounce)
    /// Content arrives on a screen.
    static let enter = Animation.spring(duration: 0.6, bounce: AppTheme.bounce)
    /// Delay between siblings that arrive together.
    static let stagger = 0.05
}

extension AnyTransition {
    /// One thing takes another's place (a phrase, a placeholder): the old one leaves before the new
    /// one shows, so the two are never read on top of each other. Fades only, fine with Reduce Motion.
    static var swap: AnyTransition {
        .asymmetric(
            insertion: .opacity.animation(.easeOut(duration: 0.2).delay(0.1)),
            removal: .opacity.animation(.easeIn(duration: 0.1))
        )
    }
}

extension View {
    /// Content arrives when the screen opens: `.entrance(0)` on the first block, `1` on the next…
    /// For the few blocks visible at launch; long lists use `scrollReveal()`.
    func entrance(_ index: Int = 0) -> some View {
        modifier(Entrance(index: index))
    }

    /// Content settles into place as it scrolls into view.
    func scrollReveal() -> some View {
        modifier(ScrollReveal())
    }

    /// Lifts a tappable card under the pointer (macOS, iPad). No effect on touch.
    func hoverLift() -> some View {
        modifier(HoverLift())
    }

    /// A short keyframed pop when something good finishes. Change `trigger` to play it.
    func celebrate<T: Equatable & Sendable>(trigger: T) -> some View {
        modifier(Celebrate(trigger: trigger))
    }

    /// A short keyframed shake when input is rejected. Always next to a message that says why.
    func shake<T: Equatable & Sendable>(trigger: T) -> some View {
        modifier(Shake(trigger: trigger))
    }
}

/// Makes a whole card tappable: `Button { … } label: { … }.buttonStyle(.pressableCard)`.
struct PressableCardStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PressableCardStyle {
    static var pressableCard: PressableCardStyle { PressableCardStyle() }
}

private struct Entrance: ViewModifier {
    let index: Int
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 18)
            .scaleEffect(shown || reduceMotion ? 1 : 0.98)
            .onAppear {
                let delay = reduceMotion ? 0 : Double(min(index, 8)) * Motion.stagger
                withAnimation((reduceMotion ? Motion.state : Motion.enter).delay(delay)) { shown = true }
            }
    }
}

private struct ScrollReveal: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let still = reduceMotion
        content.scrollTransition(.animated(Motion.move)) { view, phase in
            // Only the edge content arrives from: leaving at the top stays solid and readable.
            let arriving = phase == .bottomTrailing
            return view
                .opacity(arriving ? 0 : 1)
                .offset(y: arriving && !still ? 24 : 0)
                .scaleEffect(arriving && !still ? 0.97 : 1)
        }
    }
}

private struct HoverLift: ViewModifier {
    @State private var hovering = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .offset(y: hovering && !reduceMotion ? -3 : 0)
            .shadow(color: hovering ? AppTheme.cardShadow : .clear, radius: 14, y: 10)
            .animation(Motion.move, value: hovering)
            .onHover { hovering = $0 }
    }
}

private struct Celebrate<T: Equatable & Sendable>: ViewModifier {
    let trigger: T
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.keyframeAnimator(initialValue: Pop(), trigger: trigger) { view, pop in
                view.scaleEffect(pop.scale).rotationEffect(.degrees(pop.angle))
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    CubicKeyframe(0.9, duration: 0.1)
                    SpringKeyframe(1.14, duration: 0.22, spring: .snappy)
                    SpringKeyframe(1, duration: 0.4, spring: .bouncy)
                }
                KeyframeTrack(\.angle) {
                    CubicKeyframe(-5, duration: 0.14)
                    CubicKeyframe(4, duration: 0.16)
                    SpringKeyframe(0, duration: 0.42, spring: .bouncy)
                }
            }
        }
    }

    private struct Pop { var scale = 1.0; var angle = 0.0 }
}

private struct Shake<T: Equatable & Sendable>: ViewModifier {
    let trigger: T
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.keyframeAnimator(initialValue: 0.0, trigger: trigger) { view, x in
                view.offset(x: x)
            } keyframes: { _ in
                KeyframeTrack {
                    CubicKeyframe(-8, duration: 0.07)
                    CubicKeyframe(7, duration: 0.09)
                    CubicKeyframe(-4, duration: 0.08)
                    SpringKeyframe(0, duration: 0.25, spring: .snappy)
                }
            }
        }
    }
}
