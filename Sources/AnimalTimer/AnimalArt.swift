import CoreGraphics
import Foundation

enum Animal: String, CaseIterable {
    case cat, dog, bear, crocodile

    var name: String { rawValue.capitalized }

    var pawColor: Int {
        switch self {
        case .cat, .dog: return 0xFFF8E9
        case .bear: return 0xBA774D
        case .crocodile: return 0x83CE87
        }
    }
}

/// Hand-drawn in points, with the origin at the top left. The icon uses the same drawing.
enum AnimalArt {
    enum Mood { case awake, napping, happy }
    enum Pose: Equatable {
        case sitting, left, right
        case walking(stride: CGFloat, facingRight: Bool)
    }

    static let ink = 0x392B31, cream = 0xFFF8E9, shade = 0xEBD6BC
    static let orange = 0xF5A35E, ginger = 0xD87B48, gray = 0x695967
    static let pink = 0xFF9D9D, white = 0xFFFFFF

    static func draw(in c: CGContext, animal: Animal = .cat, pose: Pose = .sitting, mood: Mood = .awake,
                     blink: Bool = false, wave: CGFloat = 0) {
        c.saveGState()
        defer { c.restoreGState() }
        c.setLineCap(.round)
        c.setLineJoin(.round)
        c.setShadow(offset: CGSize(width: 0, height: -1.5), blur: 3, color: color(0x241622, alpha: 0.24))
        c.beginTransparencyLayer(auxiliaryInfo: nil)

        switch pose {
        case .sitting:
            sitting(in: c, animal: animal, mood: mood, blink: blink, wave: wave)
        case .walking(let stride, let facingRight):
            if facingRight {
                c.translateBy(x: 114, y: 0)
                c.scaleBy(x: -1, y: 1)
            }
            walking(in: c, animal: animal, stride: stride)
        case .left, .right:
            if pose == .right {
                c.translateBy(x: 42, y: 0)
                c.scaleBy(x: -1, y: 1)
            }
            c.saveGState()
            c.translateBy(x: 9, y: 44)
            c.rotate(by: .pi / 2)
            c.scaleBy(x: 0.82, y: 0.82)
            c.translateBy(x: -49, y: animal == .cat ? -43 : -45)
            face(in: c, animal: animal, mood: mood, blink: blink)
            c.restoreGState()
            for y: CGFloat in [15, 73] {
                c.ellipse(-8, y - 8, 21, 16, animal.pawColor, stroke: ink, width: 2.5)
                c.line(5, y - 2.5, 9, y - 2.5, shade, width: 1.5)
                c.line(5, y + 2.5, 9, y + 2.5, shade, width: 1.5)
            }
        }
        c.endTransparencyLayer()
    }

    private static func sitting(in c: CGContext, animal: Animal, mood: Mood, blink: Bool, wave: CGFloat) {
        c.saveGState()
        if animal == .bear { c.translateBy(x: 7, y: 0) }
        tail(in: c, animal: animal, wave: wave)
        body(in: c, animal: animal)
        c.translateBy(x: 0, y: wave * 0.7 + (mood == .napping ? 2 : 0))
        face(in: c, animal: animal, mood: mood, blink: blink)
        c.restoreGState()
        expression(in: c, mood: mood, wave: wave)
    }

    private static func walking(in c: CGContext, animal: Animal, stride: CGFloat) {
        let swing = cos(stride)
        let lift = sin(stride)
        let bounce = 4 * lift * lift
        // Opposite front and back paws land together. Only lift a paw on its
        // forward swing, keeping the other pair planted as the body rises.
        func leg(_ x: CGFloat, beat: CGFloat, far: Bool) {
            let footX = x - 10 * swing * beat
            let footY = (far ? 84 : 88) - 9 * max(0, -lift * beat)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: x, y: 70 - bounce))
            path.curve(x, 76, footX + 5, footY, footX - 2, footY)
            c.stroke(path, white, width: 18)
            c.stroke(path, ink, width: 15)
            c.stroke(path, animal.pawColor, width: 10)
        }
        c.saveGState()
        c.translateBy(x: -3, y: -6 - bounce)
        tail(in: c, animal: animal, wave: lift)
        c.restoreGState()
        leg(36, beat: -1, far: true)
        leg(69, beat: 1, far: true)
        c.saveGState()
        c.translateBy(x: 8, y: -8 - bounce)
        body(in: c, animal: animal, sitting: false)
        c.restoreGState()
        leg(44, beat: 1, far: false)
        leg(77, beat: -1, far: false)
        c.saveGState()
        c.translateBy(x: 45, y: 35 - bounce)
        c.rotate(by: -0.06 + 0.065 * swing)
        c.scaleBy(x: 0.9, y: 0.9)
        c.translateBy(x: -49, y: -36)
        face(in: c, animal: animal, mood: .happy, blink: false)
        c.restoreGState()
        expression(in: c, mood: .happy, wave: swing)
    }

    private static func tail(in c: CGContext, animal: Animal, wave: CGFloat) {
        switch animal {
        case .cat: catTail(in: c, wave: wave)
        case .dog: dogTail(in: c, wave: wave)
        case .bear: break
        case .crocodile: crocodileTail(in: c, wave: wave)
        }
    }

    private static func catTail(in c: CGContext, wave: CGFloat) {
        let tail = CGMutablePath()
        tail.move(to: CGPoint(x: 68, y: 83))
        tail.curve(94, 92, 109 + wave * 4, 68, 97 + wave * 6, 59 - wave * 2)
        c.stroke(tail, white, width: 20)
        c.stroke(tail, ink, width: 17)
        c.stroke(tail, orange, width: 11.5)
        c.saveGState()
        c.addPath(tail.copy(strokingWithWidth: 11.5, lineCap: .round, lineJoin: .round, miterLimit: 4))
        c.clip()
        c.line(86, 74, 104, 82, ginger, width: 4)
        c.line(93, 68, 111, 67, ginger, width: 4)
        c.ellipse(86 + wave * 6, 46 - wave * 2, 24, 18, cream)
        c.restoreGState()
    }

    private static func dogTail(in c: CGContext, wave: CGFloat) {
        let tail = CGMutablePath()
        tail.move(to: CGPoint(x: 68, y: 82))
        tail.curve(94, 88, 96 + wave * 5, 64, 100 + wave * 4, 56 + wave * 5)
        c.stroke(tail, white, width: 19)
        c.stroke(tail, ink, width: 16)
        c.stroke(tail, 0xEBAB62, width: 10.5)
        c.ellipse(95 + wave * 4, 51 + wave * 5, 10, 10, cream)
    }

    private static func crocodileTail(in c: CGContext, wave: CGFloat) {
        c.saveGState()
        c.translateBy(x: 70, y: 80)
        c.rotate(by: wave * 0.11)
        let tail = CGMutablePath()
        tail.move(to: CGPoint(x: -4, y: -9))
        tail.curve(5, -4, 13, -6, 14, -14)
        tail.addLine(to: CGPoint(x: 19, y: -11))
        tail.addLine(to: CGPoint(x: 21, y: -20))
        tail.addLine(to: CGPoint(x: 26, y: -17))
        tail.curve(34, -33, 41, -32, 38, -17)
        tail.curve(36, -2, 26, 14, -4, 9)
        tail.closeSubpath()
        c.stroke(tail, white, width: 6.4)
        c.paint(tail, 0x70BE7A)
        c.stroke(tail, ink, width: 3)
        c.line(18, -5, 19, -4, 0x3F945C, width: 4)
        c.line(27, -10, 28, -9, 0x3F945C, width: 4)
        c.restoreGState()
    }

    private static func body(in c: CGContext, animal: Animal, sitting: Bool = true) {
        let body = CGMutablePath()
        body.move(to: CGPoint(x: 28, y: 50))
        body.curve(24, 65, 14, 72, 19, 85)
        body.curve(22, 93, 32, 91, 49, 91)
        body.curve(67, 91, 78, 94, 81, 84)
        body.curve(85, 72, 74, 64, 70, 50)
        body.closeSubpath()
        c.stroke(body, white, width: 6.4)
        c.paint(body, cream)
        c.saveGState()
        c.addPath(body)
        c.clip()
        switch animal {
        case .cat:
            c.ellipse(7, 57, 27, 32, orange)
            c.ellipse(65, 62, 24, 30, gray)
        case .dog:
            c.ellipse(5, 57, 30, 39, 0xEBAB62)
            c.ellipse(63, 57, 30, 39, 0xEBAB62)
        case .bear, .crocodile:
            c.paint(body, animal.pawColor)
            c.ellipse(33, 64, 32, 38, animal == .bear ? 0xFFD8A2 : 0xF6F1AE)
        }
        if animal == .cat || animal == .dog { c.ellipse(20, 45, 60, 28, shade) }
        c.restoreGState()
        c.stroke(body, ink, width: 3)
        if sitting { sittingPaws(in: c, animal: animal) }
        if animal == .cat || animal == .dog {
            c.line(35, 66, 63, 66, ink, width: 9)
            c.line(35, 66, 63, 66, animal == .cat ? 0xF17670 : 0x76C6FF, width: 5)
            c.ellipse(43.5, 66, 11, 11, 0xFFCF56, stroke: ink, width: 2.2)
            c.ellipse(47.6, 71, 2.8, 3.5, ink)
        }
    }

    private static func sittingPaws(in c: CGContext, animal: Animal) {
        for x: CGFloat in [38, 60] {
            let paw = CGMutablePath()
            paw.move(to: CGPoint(x: x - 7, y: 77))
            paw.curve(x - 7, 82, x - 12, 83, x - 10, 90)
            paw.curve(x - 9, 95, x + 8, 95, x + 9, 90)
            paw.addLine(to: CGPoint(x: x + 9, y: 81))
            if x > 49 {
                var flip = CGAffineTransform(translationX: 2*x, y: 0).scaledBy(x: -1, y: 1)
                if let mirror = paw.copy(using: &flip) { c.paw(mirror, animal.pawColor) }
            } else { c.paw(paw, animal.pawColor) }
        }
    }

    private static func expression(in c: CGContext, mood: Mood, wave: CGFloat) {
        if mood == .napping {
            for (x, y, size) in [(96.0, 32.0 + wave * 2, 6.0), (101.0, 19.0 + wave * 3, 8.0)] {
                let z = CGMutablePath()
                z.move(to: CGPoint(x: x, y: y))
                z.addLine(to: CGPoint(x: x + size, y: y))
                z.addLine(to: CGPoint(x: x, y: y + size))
                z.addLine(to: CGPoint(x: x + size, y: y + size))
                c.stroke(z, cream, width: 4.5)
                c.stroke(z, ink, width: 2)
            }
        }
        if mood == .happy {
            for (x, y, r) in [(98.0, 32.0, 5 + wave), (105.0, 16.0, 3.5 - wave), (7.0, 14.0, 3.5 + wave)] {
                let star = CGMutablePath()
                star.move(to: CGPoint(x: x, y: y - r * 1.4))
                star.curve(x + 1, y - 2, x + 2, y - 1, x + r, y)
                star.curve(x + 2, y + 1, x + 1, y + 2, x, y + r * 1.4)
                star.curve(x - 1, y + 2, x - 2, y + 1, x - r, y)
                star.curve(x - 2, y - 1, x - 1, y - 2, x, y - r * 1.4)
                c.paint(star, 0xFFDA60)
                c.stroke(star, ink, width: 1.6)
            }
        }
    }
}

private func color(_ rgb: Int, alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: alpha)
}

extension CGMutablePath {
    func curve(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat,
               _ x: CGFloat, _ y: CGFloat) {
        addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: x1, y: y1),
                 control2: CGPoint(x: x2, y: y2))
    }
}

extension CGContext {
    func stroke(_ path: CGPath, _ rgb: Int, width: CGFloat) {
        setStrokeColor(color(rgb))
        setLineWidth(width)
        addPath(path)
        strokePath()
    }

    func paint(_ path: CGPath, _ rgb: Int) {
        setFillColor(color(rgb))
        addPath(path)
        fillPath()
    }

    func line(_ x: CGFloat, _ y: CGFloat, _ u: CGFloat, _ v: CGFloat, _ rgb: Int, width: CGFloat) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: u, y: v))
        stroke(path, rgb, width: width)
    }

    func ellipse(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ rgb: Int,
                 stroke edge: Int? = nil, width: CGFloat = 0) {
        let path = CGPath(ellipseIn: CGRect(x: x, y: y, width: w, height: h), transform: nil)
        paint(path, rgb)
        if let edge { stroke(path, edge, width: width) }
    }

    func paw(_ path: CGPath, _ fill: Int) {
        stroke(path, 0xFFFFFF, width: 5.5)
        paint(path, fill)
        stroke(path, 0x392B31, width: 2.6)
    }
}
