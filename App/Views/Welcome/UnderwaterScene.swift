import SwiftUI

/// A decorative view down the water column, from the sunlit surface to the reef.
/// Drawn in code, so it needs no image files. It holds still when Reduce Motion is on.
struct UnderwaterScene: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                drawWater(in: context, size: size)
                drawLight(in: context, size: size, time: time)
                // Very large text fills the screen, so keep the space behind it clear.
                if !dynamicTypeSize.isAccessibilitySize {
                    drawDepthScale(in: context, size: size)
                    drawFish(in: context, size: size, time: time)
                }
                drawBubbles(in: context, size: size, time: time)
                drawReef(in: context, size: size, time: time)
            }
        }
    }

    private func drawWater(in context: GraphicsContext, size: CGSize) {
        let water = Gradient(colors: [
            Color(red: 0.02, green: 0.49, blue: 0.62),
            Color(red: 0.01, green: 0.34, blue: 0.50),
            Color(red: 0.01, green: 0.18, blue: 0.32),
            Color(red: 0.01, green: 0.08, blue: 0.17),
        ])
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .linearGradient(water, startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height))
        )
    }

    private func drawLight(in context: GraphicsContext, size: CGSize, time: Double) {
        var context = context
        context.addFilter(.blur(radius: 14))
        for index in 0..<4 {
            let sway = sin(time * 0.25 + Double(index) * 1.7) * 18
            let top = size.width * (0.38 + 0.2 * Double(index))
            let bottom = top - size.width * 0.45 + sway
            let width = 26 + Double(index % 2) * 26
            let length = size.height * (0.5 + 0.08 * Double(index % 3))
            var ray = Path()
            ray.addLines([
                CGPoint(x: top, y: -30),
                CGPoint(x: top + width, y: -30),
                CGPoint(x: bottom + width * 3, y: length),
                CGPoint(x: bottom, y: length),
            ])
            context.fill(ray, with: .linearGradient(
                Gradient(colors: [.white.opacity(0.17), .clear]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: length)
            ))
        }
    }

    private func drawDepthScale(in context: GraphicsContext, size: CGSize) {
        let top = size.height * 0.1
        let step = size.height * 0.028 // Ends above the buttons.
        for tick in 0...20 {
            let isLabelled = tick.isMultiple(of: 5)
            let y = top + Double(tick) * step
            var line = Path()
            line.move(to: CGPoint(x: size.width, y: y))
            line.addLine(to: CGPoint(x: size.width - (isLabelled ? 22 : 11), y: y))
            context.stroke(line, with: .color(.white.opacity(isLabelled ? 0.7 : 0.35)), lineWidth: 1.5)
            if isLabelled {
                let label = Text("\(tick * 2) m")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                context.draw(label, at: CGPoint(x: size.width - 28, y: y), anchor: .trailing)
            }
        }
    }

    private func drawFish(in context: GraphicsContext, size: CGSize, time: Double) {
        // Offsets within the shoal, and a scale for each fish.
        let shoal: [(x: Double, y: Double, scale: Double)] = [
            (0, 0, 1), (-46, -20, 0.8), (-52, 22, 0.9), (-96, 2, 0.7), (-104, -34, 0.6), (-112, 38, 0.65),
        ]
        var symbol = context.resolve(Image(systemName: "fish.fill"))
        symbol.shading = .color(.white.opacity(0.55))
        let travel = size.width + 200
        let lead = (time * 16 + size.width * 0.62).truncatingRemainder(dividingBy: travel)
        for (index, fish) in shoal.enumerated() {
            let bob = sin(time * 1.1 + Double(index)) * 4
            let width = 34 * fish.scale
            let height = width * symbol.size.height / symbol.size.width
            context.draw(symbol, in: CGRect(
                x: lead + fish.x,
                y: size.height * 0.5 + fish.y + bob,
                width: width,
                height: height
            ))
        }
    }

    private func drawBubbles(in context: GraphicsContext, size: CGSize, time: Double) {
        for index in 0..<16 {
            // Fixed pseudo-random spread, so bubbles keep their place between frames.
            let seed = (Double(index) * 0.618).truncatingRemainder(dividingBy: 1)
            let progress = (time * (0.03 + 0.03 * seed) + Double(index) * 0.137).truncatingRemainder(dividingBy: 1)
            let radius = (2 + 6 * seed) * (0.7 + 0.5 * progress)
            let x = size.width * (0.12 + 0.2 * seed) + sin(time * 0.9 + Double(index)) * 8
            let y = size.height * (0.88 - 0.6 * progress)
            let bubble = Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
            let fade = 1 - progress
            context.fill(bubble, with: .color(.white.opacity(0.10 * fade)))
            context.stroke(bubble, with: .color(.white.opacity(0.65 * fade)), lineWidth: 1)
        }
    }

    private func drawReef(in context: GraphicsContext, size: CGSize, time: Double) {
        let layers: [(height: Double, phase: Double, color: Color)] = [
            (0.17, 0.4, Color(red: 0.02, green: 0.20, blue: 0.31)),
            (0.12, 2.6, Color(red: 0.01, green: 0.12, blue: 0.21)),
        ]
        for layer in layers {
            func seabed(_ x: Double) -> Double {
                let position = x / size.width
                let shape = sin(position * 5 + layer.phase) * 0.022 + sin(position * 13 + layer.phase) * 0.008
                return size.height * (1 - layer.height - shape)
            }
            for index in 0..<9 {
                let x = size.width * (Double(index) + 0.5 + 0.3 * sin(Double(index) * 2.3 + layer.phase)) / 9
                let height = 34 + 34 * abs(sin(Double(index) * 1.9 + layer.phase))
                let sway = sin(time * 0.8 + Double(index) * 0.7) * 9
                for branch in -1...1 {
                    let base = CGPoint(x: x, y: seabed(x) + 8)
                    let lean = Double(branch) * 15
                    var frond = Path()
                    frond.move(to: base)
                    frond.addQuadCurve(
                        to: CGPoint(x: x + lean + sway, y: base.y - height * (branch == 0 ? 1 : 0.72)),
                        control: CGPoint(x: x + lean * 1.2, y: base.y - height * 0.4)
                    )
                    context.stroke(frond, with: .color(layer.color), style: StrokeStyle(lineWidth: 7, lineCap: .round))
                }
            }
            var ground = Path()
            ground.move(to: CGPoint(x: 0, y: size.height))
            for x in stride(from: 0, through: size.width + 6, by: 6) {
                ground.addLine(to: CGPoint(x: x, y: seabed(x)))
            }
            ground.addLine(to: CGPoint(x: size.width + 6, y: size.height))
            context.fill(ground, with: .color(layer.color))
        }
    }
}
