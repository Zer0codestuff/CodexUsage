#!/usr/bin/env swift

import Foundation
import AppKit
import CoreGraphics

// MARK: - Cloud path matching the in-app PixelBotIcon shape.

func cloudPath(in rect: CGRect) -> CGPath {
    let cx = rect.midX
    let cy = rect.midY
    let r = min(rect.width, rect.height) * 0.5
    let lobes = 8
    let outer = r * 0.98
    let inner = r * 0.80

    let path = CGMutablePath()
    for i in 0..<(lobes * 2) {
        let angle = (Double(i) / Double(lobes * 2)) * .pi * 2 - .pi / 2
        let radius = (i % 2 == 0) ? outer : inner
        let x = cx + CGFloat(cos(angle)) * radius
        let y = cy + CGFloat(sin(angle)) * radius
        if i == 0 {
            path.move(to: CGPoint(x: x, y: y))
        } else {
            let prevAngle = (Double(i - 1) / Double(lobes * 2)) * .pi * 2 - .pi / 2
            let midAngle = (angle + prevAngle) / 2
            let controlRadius = (radius + ((i % 2 == 0) ? inner : outer)) / 2 * 1.05
            let ctrl = CGPoint(
                x: cx + CGFloat(cos(midAngle)) * controlRadius,
                y: cy + CGFloat(sin(midAngle)) * controlRadius
            )
            path.addQuadCurve(to: CGPoint(x: x, y: y), control: ctrl)
        }
    }
    path.closeSubpath()
    return path
}

// MARK: - macOS icon canvas (rounded squircle background + cloud + glyph)

func renderIcon(size: CGFloat) -> Data {
    let pixelSize = Int(size)
    let width = pixelSize
    let height = pixelSize

    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fatalError("CGContext failed for size \(size)")
    }

    let rect = CGRect(x: 0, y: 0, width: width, height: height)

    // macOS app icon uses a squircle. The visual is inset within ~80% of the canvas.
    let inset = size * 0.10
    let squircleRect = rect.insetBy(dx: inset, dy: inset)
    let cornerRadius = squircleRect.width * 0.2237 // Apple squircle ratio
    let squirclePath = CGPath(
        roundedRect: squircleRect,
        cornerWidth: cornerRadius,
        cornerHeight: cornerRadius,
        transform: nil
    )

    // Drop shadow under the squircle.
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -size * 0.018),
        blur: size * 0.04,
        color: CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.35)
    )
    ctx.addPath(squirclePath)
    ctx.setFillColor(CGColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // Background gradient: deep indigo to almost-black.
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()
    let bgGradient = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            CGColor(red: 0.07, green: 0.08, blue: 0.16, alpha: 1.0),
            CGColor(red: 0.02, green: 0.02, blue: 0.04, alpha: 1.0)
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        bgGradient,
        start: CGPoint(x: squircleRect.minX, y: squircleRect.maxY),
        end: CGPoint(x: squircleRect.maxX, y: squircleRect.minY),
        options: []
    )

    // Subtle inner highlight on top edge.
    let highlightGradient = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.08),
            CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.0)
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        highlightGradient,
        start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
        end: CGPoint(x: squircleRect.midX, y: squircleRect.midY),
        options: []
    )
    ctx.restoreGState()

    // Cloud shape centered in the squircle, scaled to ~62% of squircle width.
    let cloudSize = squircleRect.width * 0.62
    let cloudRect = CGRect(
        x: squircleRect.midX - cloudSize / 2,
        y: squircleRect.midY - cloudSize / 2 + size * 0.01,
        width: cloudSize,
        height: cloudSize
    )
    let cloud = cloudPath(in: cloudRect)

    // Cloud drop shadow.
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -size * 0.012),
        blur: size * 0.05,
        color: CGColor(red: 0.30, green: 0.30, blue: 0.95, alpha: 0.55)
    )
    ctx.addPath(cloud)
    ctx.setFillColor(CGColor(red: 0.58, green: 0.55, blue: 1.0, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // Cloud gradient fill.
    ctx.saveGState()
    ctx.addPath(cloud)
    ctx.clip()
    let cloudGradient = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            CGColor(red: 0.70, green: 0.65, blue: 1.0, alpha: 1.0),
            CGColor(red: 0.45, green: 0.55, blue: 1.0, alpha: 1.0)
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        cloudGradient,
        start: CGPoint(x: cloudRect.minX, y: cloudRect.maxY),
        end: CGPoint(x: cloudRect.maxX, y: cloudRect.minY),
        options: []
    )
    ctx.restoreGState()

    // Cloud inner stroke.
    ctx.saveGState()
    ctx.addPath(cloud)
    ctx.setStrokeColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.20))
    ctx.setLineWidth(max(0.5, size * 0.005))
    ctx.strokePath()
    ctx.restoreGState()

    // Terminal glyph: chevron + underscore bar.
    ctx.saveGState()
    let glyphCenter = CGPoint(x: cloudRect.midX, y: cloudRect.midY)
    let glyphScale = cloudSize * 0.55

    // Chevron ">"
    let chevronWidth = glyphScale * 0.32
    let chevronHeight = glyphScale * 0.42
    let chevronThickness = max(1.5, glyphScale * 0.10)
    let chevronOriginX = glyphCenter.x - chevronWidth * 0.55
    let chevronOriginY = glyphCenter.y - chevronHeight * 0.50 + glyphScale * 0.04

    let chevronPath = CGMutablePath()
    chevronPath.move(to: CGPoint(x: chevronOriginX, y: chevronOriginY))
    chevronPath.addLine(to: CGPoint(x: chevronOriginX + chevronWidth, y: chevronOriginY + chevronHeight / 2))
    chevronPath.addLine(to: CGPoint(x: chevronOriginX, y: chevronOriginY + chevronHeight))
    ctx.addPath(chevronPath)
    ctx.setStrokeColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0))
    ctx.setLineWidth(chevronThickness)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.strokePath()

    // Underscore "_"
    let underscoreWidth = glyphScale * 0.30
    let underscoreHeight = max(1.5, glyphScale * 0.10)
    let underscoreRect = CGRect(
        x: glyphCenter.x + glyphScale * 0.06,
        y: chevronOriginY,
        width: underscoreWidth,
        height: underscoreHeight
    )
    let underscorePath = CGPath(
        roundedRect: underscoreRect,
        cornerWidth: underscoreHeight / 2,
        cornerHeight: underscoreHeight / 2,
        transform: nil
    )
    ctx.addPath(underscorePath)
    ctx.setFillColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    guard let cgImage = ctx.makeImage() else {
        fatalError("Failed to create CGImage at size \(size)")
    }

    let bitmapRep = NSBitmapImageRep(cgImage: cgImage)
    guard let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
        fatalError("Failed PNG encoding at size \(size)")
    }
    return pngData
}

// MARK: - Output

let arguments = CommandLine.arguments
guard arguments.count >= 2 else {
    print("usage: generate-app-icon.swift <output-iconset-directory>")
    exit(1)
}
let outputDir = arguments[1]
try? FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

// macOS AppIcon required sizes (pt @scale = px)
let sizes: [(filename: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

for entry in sizes {
    let data = renderIcon(size: CGFloat(entry.pixels))
    let path = (outputDir as NSString).appendingPathComponent(entry.filename)
    try data.write(to: URL(fileURLWithPath: path))
    print("Wrote \(entry.filename) (\(entry.pixels)px)")
}

// Write Contents.json.
let contents = """
{
  "images" : [
    { "size" : "16x16", "idiom" : "mac", "scale" : "1x", "filename" : "icon_16x16.png" },
    { "size" : "16x16", "idiom" : "mac", "scale" : "2x", "filename" : "icon_16x16@2x.png" },
    { "size" : "32x32", "idiom" : "mac", "scale" : "1x", "filename" : "icon_32x32.png" },
    { "size" : "32x32", "idiom" : "mac", "scale" : "2x", "filename" : "icon_32x32@2x.png" },
    { "size" : "128x128", "idiom" : "mac", "scale" : "1x", "filename" : "icon_128x128.png" },
    { "size" : "128x128", "idiom" : "mac", "scale" : "2x", "filename" : "icon_128x128@2x.png" },
    { "size" : "256x256", "idiom" : "mac", "scale" : "1x", "filename" : "icon_256x256.png" },
    { "size" : "256x256", "idiom" : "mac", "scale" : "2x", "filename" : "icon_256x256@2x.png" },
    { "size" : "512x512", "idiom" : "mac", "scale" : "1x", "filename" : "icon_512x512.png" },
    { "size" : "512x512", "idiom" : "mac", "scale" : "2x", "filename" : "icon_512x512@2x.png" }
  ],
  "info" : { "version" : 1, "author" : "xcode" }
}

"""
let contentsPath = (outputDir as NSString).appendingPathComponent("Contents.json")
try contents.write(toFile: contentsPath, atomically: true, encoding: .utf8)
print("Wrote Contents.json")
