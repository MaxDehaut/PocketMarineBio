#!/usr/bin/env swift
// Draws the app icon. Run from the repository root: swift scripts/make-icon.swift
import AppKit

let side = 1024
let output = "App/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
let space = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [red, green, blue, alpha])!
}

func gradient(_ colors: [CGColor]) -> CGGradient {
    CGGradient(colorsSpace: space, colors: colors as CFArray, locations: nil)!
}

// The App Store rejects icons with transparency, so the bitmap has no alpha channel.
let context = CGContext(
    data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
    space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
)!

// Water: the same colours as the welcome screen. The origin is at the bottom left.
context.drawLinearGradient(
    gradient([color(0.05, 0.62, 0.74), color(0.01, 0.34, 0.50), color(0.01, 0.12, 0.24)]),
    start: CGPoint(x: 512, y: 1024), end: CGPoint(x: 512, y: 0), options: []
)
for (top, width) in [(360.0, 90.0), (640.0, 130.0), (930.0, 80.0)] {
    context.saveGState()
    context.addLines(between: [
        CGPoint(x: top, y: 1024), CGPoint(x: top + width, y: 1024),
        CGPoint(x: top + width * 1.4 - 330, y: 200), CGPoint(x: top - 420, y: 200),
    ])
    context.clip()
    context.drawLinearGradient(
        gradient([color(1, 1, 1, 0.16), color(1, 1, 1, 0)]),
        start: CGPoint(x: 512, y: 1024), end: CGPoint(x: 512, y: 200), options: []
    )
    context.restoreGState()
}

// Octopus: one silhouette made of a head and eight arms, filled with a single gradient.
struct Arm {
    let start: CGPoint
    let heading: Double // Degrees. 0 points right, -90 points down.
    let turn: Double // Total turn along the arm, mostly near the tip.
    let length: Double
}

let rightArms = [
    Arm(start: CGPoint(x: 590, y: 510), heading: -14, turn: 320, length: 620),
    Arm(start: CGPoint(x: 590, y: 465), heading: -38, turn: 125, length: 430),
    Arm(start: CGPoint(x: 570, y: 440), heading: -64, turn: 135, length: 400),
    Arm(start: CGPoint(x: 540, y: 430), heading: -88, turn: 115, length: 300),
]

let octopus = CGMutablePath()
octopus.addEllipse(in: CGRect(x: 322, y: 470, width: 380, height: 420))
octopus.addEllipse(in: CGRect(x: 372, y: 390, width: 280, height: 250))
for arm in rightArms {
    var point = arm.start
    let steps = 260
    for step in 0...steps {
        let progress = Double(step) / Double(steps)
        let radius = 40 * (1 - progress) + 12 * progress
        for x in [point.x, 1024 - point.x] {
            octopus.addEllipse(in: CGRect(x: x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
        }
        let heading = (arm.heading + arm.turn * pow(progress, 2.4)) * .pi / 180
        point.x += cos(heading) * arm.length / Double(steps)
        point.y += sin(heading) * arm.length / Double(steps)
    }
}
context.saveGState()
context.addPath(octopus)
context.clip()
context.drawLinearGradient(
    gradient([color(1.00, 0.72, 0.47), color(0.95, 0.43, 0.30), color(0.80, 0.25, 0.25)]),
    start: CGPoint(x: 512, y: 890), end: CGPoint(x: 512, y: 130), options: []
)
context.restoreGState()

// Eyes, with the horizontal pupils of an octopus.
for x in [432.0, 592.0] {
    context.setFillColor(color(1, 0.97, 0.90))
    context.fillEllipse(in: CGRect(x: x - 48, y: 562, width: 96, height: 96))
    context.setFillColor(color(0.02, 0.12, 0.22))
    context.addPath(CGPath(
        roundedRect: CGRect(x: x - 32, y: 595, width: 64, height: 30),
        cornerWidth: 15, cornerHeight: 15, transform: nil
    ))
    context.fillPath()
}

let png = NSBitmapImageRep(cgImage: context.makeImage()!).representation(using: .png, properties: [:])!
try png.write(to: URL(fileURLWithPath: output))
print("Wrote \(output)")
