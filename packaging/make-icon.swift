// Generates the macOS application icon offline, using only SDK frameworks.
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

guard CommandLine.arguments.count == 2 else { fatalError("Pass an iconset output directory") }
let dir = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
let sizes = [16, 32, 128, 256, 512]
for base in sizes {
    for scale in [1, 2] {
        let size = base * scale
        let n = CGFloat(size)
        guard let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fatalError("Context") }
        c.clear(CGRect(x: 0, y: 0, width: n, height: n))
        let bg = CGPath(roundedRect: CGRect(x: n * 0.08, y: n * 0.08, width: n * 0.84, height: n * 0.84),
                        cornerWidth: n * 0.20, cornerHeight: n * 0.20, transform: nil)
        c.setFillColor(red: 0.08, green: 0.24, blue: 0.24, alpha: 1)
        c.addPath(bg); c.fillPath()
        let font = CTFontCreateWithName("Menlo-Bold" as CFString, n * 0.30, nil)
        let color = CGColor(red: 0.88, green: 0.99, blue: 0.95, alpha: 1)
        let attrs: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color
        ]
        for (letter, x, y) in [("A", 0.34, 0.64), ("W", 0.66, 0.64), ("D", 0.34, 0.36), ("L", 0.66, 0.36)] {
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: letter, attributes: attrs))
            let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
            c.textPosition = CGPoint(x: n * x - bounds.midX, y: n * y - bounds.midY)
            CTLineDraw(line, c)
        }
        let file = dir.appendingPathComponent("icon_\(base)x\(base)\(scale == 2 ? "@2x" : "").png")
        guard let image = c.makeImage(), let output = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil) else { fatalError("PNG") }
        CGImageDestinationAddImage(output, image, nil)
        guard CGImageDestinationFinalize(output) else { fatalError("Write PNG") }
    }
}
