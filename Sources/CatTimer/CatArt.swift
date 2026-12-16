import CoreGraphics
import Foundation

/// Hand-drawn in points, with the origin at the top left. The icon uses the same drawing.
enum CatArt {
    enum Mood { case awake, napping, happy }
    enum Pose { case sitting, left, right }

    private static let ink = 0x392B31, cream = 0xFFF8E9, shade = 0xEBD6BC
    private static let orange = 0xF5A35E, ginger = 0xD87B48, gray = 0x695967
    private static let pink = 0xFF9D9D, white = 0xFFFFFF

    static func draw(in c: CGContext, pose: Pose = .sitting, mood: Mood = .awake,
                     blink: Bool = false, wave: CGFloat = 0) {
        c.saveGState()
        defer { c.restoreGState() }
        c.setLineCap(.round)
        c.setLineJoin(.round)
        c.setShadow(offset: CGSize(width: 0, height: -1.5), blur: 3, color: color(0x241622, alpha: 0.24))
        c.beginTransparencyLayer(auxiliaryInfo: nil)

        if pose == .sitting {
            sitting(in: c, mood: mood, blink: blink, wave: wave)
        } else {
            if pose == .right {
                c.translateBy(x: 42, y: 0)
                c.scaleBy(x: -1, y: 1)
            }
            c.saveGState()
            c.translateBy(x: 9, y: 44)
            c.rotate(by: .pi / 2)
            c.scaleBy(x: 0.82, y: 0.82)
            c.translateBy(x: -49, y: -43)
            face(in: c, mood: mood, blink: blink)
            c.restoreGState()
            for y: CGFloat in [15, 73] {
                c.ellipse(-8, y - 8, 21, 16, cream, stroke: ink, width: 2.5)
                c.line(5, y - 2.5, 9, y - 2.5, shade, width: 1.5)
                c.line(5, y + 2.5, 9, y + 2.5, shade, width: 1.5)
            }
        }
        c.endTransparencyLayer()
    }

    private static func sitting(in c: CGContext, mood: Mood, blink: Bool, wave: CGFloat) {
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
        c.ellipse(7, 57, 27, 32, orange)
        c.ellipse(65, 62, 24, 30, gray)
        c.ellipse(20, 45, 60, 28, shade)
        c.restoreGState()
        c.stroke(body, ink, width: 3)
        for x: CGFloat in [38, 60] {
            let paw = CGMutablePath()
            paw.move(to: CGPoint(x: x - 7, y: 77))
            paw.curve(x - 7, 82, x - 12, 83, x - 10, 90)
            paw.curve(x - 9, 95, x + 8, 95, x + 9, 90)
            paw.addLine(to: CGPoint(x: x + 9, y: 81))
            if x > 49 {
                var flip = CGAffineTransform(translationX: 2*x, y: 0).scaledBy(x: -1, y: 1)
                if let mirror = paw.copy(using: &flip) { c.paw(mirror) }
            } else { c.paw(paw) }
        }
        c.line(35, 66, 63, 66, ink, width: 9)
        c.line(35, 66, 63, 66, 0xF17670, width: 5)
        c.ellipse(43.5, 66, 11, 11, 0xFFCF56, stroke: ink, width: 2.2)
        c.ellipse(47.6, 71, 2.8, 3.5, ink)

        c.saveGState()
        c.translateBy(x: 0, y: wave * 0.7 + (mood == .napping ? 2 : 0))
        face(in: c, mood: mood, blink: blink)
        c.restoreGState()

        if mood == .napping {
            for (x, y, size) in [(91.0, 32.0 + wave * 2, 6.0), (99.0, 19.0 + wave * 3, 8.0)] {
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
            for (x, y, r) in [(90.0, 32.0, 6 + wave), (99.0, 16.0, 4 - wave), (8.0, 19.0, 4 + wave)] {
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

    private static func face(in c: CGContext, mood: Mood, blink: Bool) {
        let head = CGMutablePath()
        head.move(to: CGPoint(x: 14, y: 33))
        head.curve(13, 25, 14, 8, 18, 7)
        head.curve(22, 5, 31, 13, 36, 17)
        head.curve(43, 15, 55, 15, 62, 17)
        head.curve(69, 12, 77, 5, 81, 7)
        head.curve(84, 9, 85, 25, 84, 33)
        head.curve(98, 57, 76, 66, 49, 66)
        head.curve(22, 66, 0, 57, 14, 33)
        head.closeSubpath()
        c.stroke(head, white, width: 6.4)
        c.paint(head, cream)
        c.saveGState()
        c.addPath(head)
        c.clip()
        let patch = CGMutablePath()
        patch.move(to: CGPoint(x: 9, y: 42))
        patch.curve(31, 39, 42, 32, 46, 13)
        patch.addLine(to: CGPoint(x: 8, y: 0))
        c.paint(patch, orange)
        let cap = CGMutablePath()
        cap.move(to: CGPoint(x: 57, y: 11))
        cap.curve(54, 25, 72, 38, 88, 37)
        cap.addLine(to: CGPoint(x: 92, y: 0))
        c.paint(cap, gray)
        c.line(27, 16, 31, 24, ginger, width: 4)
        c.line(35, 15, 37, 22, ginger, width: 3.5)
        c.restoreGState()
        c.stroke(head, ink, width: 3.1)

        for mirror in [false, true] {
            c.saveGState()
            if mirror {
                c.translateBy(x: 98, y: 0)
                c.scaleBy(x: -1, y: 1)
            }
            let ear = CGMutablePath()
            ear.move(to: CGPoint(x: 19, y: 28))
            ear.curve(19, 24, 19, 16, 21, 15)
            ear.curve(23, 15, 28, 20, 30, 22)
            ear.curve(26, 23, 22, 26, 19, 28)
            c.paint(ear, pink)
            c.line(15, 47, 6, 45, ink, width: 2.3)
            c.line(16, 52, 8, 55, ink, width: 2.3)
            c.ellipse(20, 47, 12, 6.5, 0xFFB1AB)
            if blink || mood != .awake {
                let eye = CGMutablePath()
                eye.move(to: CGPoint(x: 28, y: 43))
                let bend: CGFloat = mood == .happy ? 36.5 : 47
                eye.curve(30, bend, 36, bend, 38, 43)
                c.stroke(eye, ink, width: 3)
            } else {
                c.ellipse(29, 36.5, 7.5, 10, ink)
                c.ellipse(mirror ? 32.6 : 30.5, 38, 2.7, 2.7, white)
            }
            let smile = CGMutablePath()
            smile.move(to: CGPoint(x: 49, y: 47.8))
            smile.curve(49, 52.5, 43, 53, 42, 49.5)
            c.stroke(smile, ink, width: 2.3)
            c.restoreGState()
        }
        c.ellipse(46, 44.5, 6, 4, ink)
    }
}

private func color(_ rgb: Int, alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: alpha)
}

private extension CGMutablePath {
    func curve(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat,
               _ x: CGFloat, _ y: CGFloat) {
        addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: x1, y: y1),
                 control2: CGPoint(x: x2, y: y2))
    }
}

private extension CGContext {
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

    func paw(_ path: CGPath) {
        stroke(path, 0xFFFFFF, width: 5.5)
        paint(path, 0xFFF8E9)
        stroke(path, 0x392B31, width: 2.6)
    }
}
