import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Draw the launcher mark in a 1024-point square, then rasterize at each catalog size.
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let background = CGColor(red: 20.0 / 255, green: 40.0 / 255, blue: 34.0 / 255, alpha: 1)
let mint = CGColor(red: 184.0 / 255, green: 240.0 / 255, blue: 205.0 / 255, alpha: 1)

enum RenderError: Error {
    case bitmap(Int)
    case png(URL)
}

func render(size: Int, mac: Bool, to destination: URL) throws {
    let alpha = mac ? CGImageAlphaInfo.premultipliedLast : .noneSkipLast
    guard
        let context = CGContext(
            data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
            space: colorSpace, bitmapInfo: alpha.rawValue)
    else { throw RenderError.bitmap(size) }

    let scale = CGFloat(size) / 1024
    context.scaleBy(x: scale, y: scale)
    context.setFillColor(background)
    if mac {
        let tile = CGRect(x: 96, y: 96, width: 832, height: 832)
        context.addPath(
            CGPath(roundedRect: tile, cornerWidth: 184, cornerHeight: 184, transform: nil))
        context.fillPath()
    } else {
        context.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
    }

    let center = CGPoint(x: 512, y: 512)
    let radius: CGFloat = 236
    context.setLineWidth(80)
    context.setLineCap(.round)
    context.setStrokeColor(mint)
    context.addArc(
        center: center, radius: radius, startAngle: .pi / 2, endAngle: 2 * .pi, clockwise: false)
    context.strokePath()

    let offset = radius / sqrt(2)
    let dotRadius: CGFloat = 48
    context.setFillColor(mint)
    context.fillEllipse(
        in: CGRect(
            x: center.x + offset - dotRadius, y: center.y + offset - dotRadius,
            width: 2 * dotRadius, height: 2 * dotRadius))

    guard let image = context.makeImage() else { throw RenderError.bitmap(size) }
    guard
        let output = CGImageDestinationCreateWithURL(
            destination as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { throw RenderError.png(destination) }
    CGImageDestinationAddImage(output, image, nil)
    guard CGImageDestinationFinalize(output) else { throw RenderError.png(destination) }
}

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let catalog = "Assets.xcassets/AppIcon.appiconset"
for target in ["ResetRadar", "ResetRadarWatch"] {
    let output = root.appendingPathComponent("\(target)/\(catalog)/AppIcon.png")
    try render(size: 1024, mac: false, to: output)
}
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 2 ? "@2x" : ""
        let output = root.appendingPathComponent(
            "ResetRadarMac/\(catalog)/icon-\(size)\(suffix).png")
        try render(size: size * scale, mac: true, to: output)
    }
}
