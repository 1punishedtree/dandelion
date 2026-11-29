import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let outPaths = CommandLine.arguments.count > 1
    ? Array(CommandLine.arguments.dropFirst(1))
    : ["/Users/15b883/github/Dandelion/assets/dandelion-icon.png"]

let size = 1024
let cs = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                     space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

ctx.clear(CGRect(x: 0, y: 0, width: size, height: size))

let inset = CGFloat(size) * 0.06
let backRect = CGRect(x: inset, y: inset, width: CGFloat(size) - inset * 2, height: CGFloat(size) - inset * 2)
let cornerRadius = backRect.width * 0.22
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.addPath(CGPath(roundedRect: backRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil))
ctx.fillPath()

ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
ctx.setStrokeColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))

let cx = CGFloat(size) * 0.44
let cy = CGFloat(size) * 0.50
let headR = CGFloat(size) * 0.165

let stem = CGMutablePath()
stem.move(to: CGPoint(x: cx + headR * 0.1, y: CGFloat(size) * 0.82))
stem.addCurve(to: CGPoint(x: cx + headR * 0.05, y: cy + headR * 0.6),
              control1: CGPoint(x: cx + headR * 0.5, y: CGFloat(size) * 0.68),
              control2: CGPoint(x: cx - headR * 0.3, y: cy + headR * 1.05))
ctx.saveGState()
ctx.setLineWidth(CGFloat(size) * 0.044)
ctx.setLineCap(.round)
ctx.addPath(stem)
ctx.strokePath()
ctx.restoreGState()

let leaf = CGMutablePath()
let leafBase = CGPoint(x: cx + headR * 0.6, y: CGFloat(size) * 0.70)
leaf.move(to: leafBase)
leaf.addCurve(to: CGPoint(x: leafBase.x + headR * 0.85, y: leafBase.y - headR * 0.12),
              control1: CGPoint(x: leafBase.x + headR * 0.3, y: leafBase.y + headR * 0.26),
              control2: CGPoint(x: leafBase.x + headR * 0.75, y: leafBase.y + headR * 0.18))
leaf.addCurve(to: leafBase,
              control1: CGPoint(x: leafBase.x + headR * 0.5, y: leafBase.y - headR * 0.38),
              control2: CGPoint(x: leafBase.x + headR * 0.15, y: leafBase.y - headR * 0.2))
leaf.closeSubpath()
ctx.addPath(leaf)
ctx.fillPath()

let spokeCount = 44
for i in 0..<spokeCount {
    let angle = (CGFloat(i) / CGFloat(spokeCount)) * 2 * CGFloat.pi
    let deg = angle * 180 / CGFloat.pi
    if deg > 50 && deg < 100 { continue }
    let len = headR * (0.86 + 0.14 * CGFloat(i % 3))
    let dx = cos(angle), dy = sin(angle)
    let p0 = CGPoint(x: cx + dx * headR * 0.16, y: cy + dy * headR * 0.16)
    let p1 = CGPoint(x: cx + dx * len, y: cy + dy * len)
    ctx.saveGState()
    ctx.setLineWidth(CGFloat(size) * 0.0062)
    ctx.setLineCap(.round)
    ctx.move(to: p0)
    ctx.addLine(to: p1)
    ctx.strokePath()
    ctx.restoreGState()
    if i % 3 == 0 {
        let bulbR = CGFloat(size) * 0.0085
        ctx.fillEllipse(in: CGRect(x: p1.x - bulbR, y: p1.y - bulbR, width: bulbR * 2, height: bulbR * 2))
    }
}
let coreR = headR * 0.2
ctx.fillEllipse(in: CGRect(x: cx - coreR, y: cy - coreR, width: coreR * 2, height: coreR * 2))

func drawSeed(at p: CGPoint, scale: CGFloat, rotation: CGFloat) {
    let r = headR * 0.17 * scale
    for i in 0..<10 {
        let a = rotation + (CGFloat(i) / 10) * 2 * CGFloat.pi
        let p0 = CGPoint(x: p.x + cos(a) * r * 0.25, y: p.y + sin(a) * r * 0.25)
        let p1 = CGPoint(x: p.x + cos(a) * r, y: p.y + sin(a) * r)
        ctx.setLineWidth(CGFloat(size) * 0.005)
        ctx.setLineCap(.round)
        ctx.move(to: p0)
        ctx.addLine(to: p1)
        ctx.strokePath()
    }
    let coreR2 = r * 0.22
    ctx.fillEllipse(in: CGRect(x: p.x - coreR2, y: p.y - coreR2, width: coreR2 * 2, height: coreR2 * 2))
}

let seed1 = CGPoint(x: cx + headR * 1.7, y: cy - headR * 1.1)
let seed2 = CGPoint(x: cx + headR * 2.25, y: cy - headR * 1.85)
drawSeed(at: seed1, scale: 1.0, rotation: 0.3)
drawSeed(at: seed2, scale: 0.72, rotation: 1.1)

func drawTrail(from: CGPoint, to: CGPoint, lengthFrac: CGFloat) {
    let dx = from.x - to.x, dy = from.y - to.y
    let mx = to.x + dx * lengthFrac, my = to.y + dy * lengthFrac
    ctx.setLineWidth(CGFloat(size) * 0.0075)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: to.x, y: to.y))
    ctx.addLine(to: CGPoint(x: mx, y: my))
    ctx.strokePath()
}
drawTrail(from: CGPoint(x: cx, y: cy - headR * 0.3), to: seed1, lengthFrac: 0.35)
drawTrail(from: seed1, to: seed2, lengthFrac: 0.4)

guard let image = ctx.makeImage() else {
    print("makeImage failed")
    exit(1)
}

for path in outPaths {
    let url = URL(fileURLWithPath: path)
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        print("cannot create destination \(path)")
        exit(1)
    }
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else {
        print("write failed \(path)")
        exit(1)
    }
    print("wrote \(path)")
}
