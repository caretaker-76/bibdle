import SwiftUI

/// A one-shot pop of confetti in the theme's colors, bursting out from the middle of the view
/// and then drifting down. Purely decorative: it ignores touches and is hidden from VoiceOver.
struct ConfettiView: View {
    /// How long the whole burst lasts; the caller removes the view after this.
    static let duration: Double = 2.6

    // State, not plain properties: the view struct is rebuilt whenever its parent redraws,
    // and plain properties would restart the burst with new pieces each time.
    @State private var start = Date()
    @State private var pieces: [Piece] = (0..<100).map { _ in Piece.random() }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSince(start)
                for piece in pieces {
                    draw(piece, at: t, in: &context, size: size)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .ignoresSafeArea()
    }

    private func draw(_ piece: Piece, at time: Double, in context: inout GraphicsContext, size: CGSize) {
        let t = time - piece.delay
        guard t > 0 else { return }

        // Shot out from the center at full speed, slowed by air drag, while gravity pulls it down.
        // With drag k, distance travelled is v·(1 − e^(−k·t))/k: fast at first, then easing off.
        let scale = min(size.width, size.height)
        let drag = 3.0
        let travel = (1 - exp(-drag * t)) / drag
        let gravity = scale * 0.6
        let x = size.width / 2 + cos(piece.angle) * piece.speed * scale * travel
            + sin(t * piece.swaySpeed) * 6 * min(t, 1)
        let y = size.height * 0.45 + sin(piece.angle) * piece.speed * scale * travel
            + 0.5 * gravity * t * t

        // Grow in quickly for the "pop", and fade out over the last 0.6 s.
        let grow = min(1, t / 0.12)
        let remaining = Self.duration - time
        let opacity = min(1, max(0, remaining / 0.6))

        var pieceContext = context
        pieceContext.opacity = opacity
        pieceContext.translateBy(x: x, y: y)
        pieceContext.rotate(by: .radians(piece.spin * t))
        // Squash one axis to fake a flat piece tumbling in 3D.
        pieceContext.scaleBy(x: grow, y: grow * cos(t * piece.flipSpeed))
        let rect = CGRect(x: -piece.width / 2, y: -piece.height / 2, width: piece.width, height: piece.height)
        pieceContext.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(piece.color))
    }

    private struct Piece {
        var angle: Double      // launch direction, radians (0 = right, −π/2 = straight up)
        var speed: Double      // launch speed, as a fraction of the view's shorter side per second
        var delay: Double
        var spin: Double
        var swaySpeed: Double
        var flipSpeed: Double
        var width: Double
        var height: Double
        var color: Color

        static let colors: [Color] = [Theme.accent, Theme.correct, Theme.close, Theme.wrong, Theme.accent]

        static func random() -> Piece {
            Piece(
                // A 270° fan centered straight up (screen y points down), leaving out the
                // downward quarter so the pop rises before it falls.
                angle: .random(in: (-1.25 * .pi)..<(0.25 * .pi)),
                speed: .random(in: 1.2...3.0),
                delay: .random(in: 0...0.06),
                spin: .random(in: -8...8),
                swaySpeed: .random(in: 2...5),
                flipSpeed: .random(in: 4...10),
                width: .random(in: 6...10),
                height: .random(in: 10...16),
                color: colors.randomElement()!
            )
        }
    }
}

#Preview {
    ConfettiView()
        .background(Theme.background)
}
