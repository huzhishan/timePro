#!/usr/bin/env swift
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

struct RGB {
    let r: CGFloat
    let g: CGFloat
    let b: CGFloat
}

let page = RGB(r: 240 / 255, g: 240 / 255, b: 240 / 255)
let pageDark = RGB(r: 28 / 255, g: 28 / 255, b: 32 / 255)
let yearly = RGB(r: 52 / 255, g: 152 / 255, b: 219 / 255)
let daily = RGB(r: 46 / 255, g: 204 / 255, b: 113 / 255)
let track = RGB(r: 220 / 255, g: 226 / 255, b: 230 / 255)
let trackDark = RGB(r: 58 / 255, g: 58 / 255, b: 64 / 255)

func drawRing(
    context: CGContext,
    center: CGPoint,
    radius: CGFloat,
    lineWidth: CGFloat,
    progress: CGFloat,
    fill: RGB,
    trackColor: RGB
) {
    context.setLineWidth(lineWidth)
    context.setLineCap(.butt)

    context.setStrokeColor(CGColor(red: trackColor.r, green: trackColor.g, blue: trackColor.b, alpha: 1))
    context.addArc(center: center, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    context.strokePath()

    context.setStrokeColor(CGColor(red: fill.r, green: fill.g, blue: fill.b, alpha: 1))
    let start: CGFloat = .pi / 2
    let end = start - progress * .pi * 2
    context.addArc(center: center, radius: radius, startAngle: start, endAngle: end, clockwise: true)
    context.strokePath()
}

func makeIcon(size: Int, dark: Bool) -> CGImage {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let context = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    )!
    context.setAllowsAntialiasing(true)
    context.interpolationQuality = .high

    let bg = dark ? pageDark : page
    context.setFillColor(CGColor(red: bg.r, green: bg.g, blue: bg.b, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: size, height: size))

    let s = CGFloat(size)
    let center = CGPoint(x: s / 2, y: s / 2)
    let trackColor = dark ? trackDark : track

    drawRing(
        context: context,
        center: center,
        radius: s * 0.34,
        lineWidth: s * 0.10,
        progress: 0.72,
        fill: yearly,
        trackColor: trackColor
    )
    drawRing(
        context: context,
        center: center,
        radius: s * 0.18,
        lineWidth: s * 0.08,
        progress: 0.46,
        fill: daily,
        trackColor: trackColor
    )

    return context.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) {
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fputs("Failed to create PNG destination for \(url.path)\n", stderr)
        exit(1)
    }
    CGImageDestinationAddImage(destination, image, nil)
    if !CGImageDestinationFinalize(destination) {
        fputs("Failed to write \(url.path)\n", stderr)
        exit(1)
    }
}

let outputDir = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    : URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)

try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

let sizes: [(name: String, px: Int)] = [
    ("icon-20.png", 20),
    ("icon-20@2x.png", 40),
    ("icon-20@3x.png", 60),
    ("icon-29.png", 29),
    ("icon-29@2x.png", 58),
    ("icon-29@3x.png", 87),
    ("icon-40.png", 40),
    ("icon-40@2x.png", 80),
    ("icon-40@3x.png", 120),
    ("icon-60@2x.png", 120),
    ("icon-60@3x.png", 180),
    ("icon-76.png", 76),
    ("icon-76@2x.png", 152),
    ("icon-83.5@2x.png", 167),
    ("icon-1024.png", 1024)
]

for item in sizes {
    writePNG(makeIcon(size: item.px, dark: false), to: outputDir.appendingPathComponent(item.name))
}
writePNG(makeIcon(size: 1024, dark: true), to: outputDir.appendingPathComponent("icon-1024-dark.png"))
print("Wrote icons to \(outputDir.path)")
