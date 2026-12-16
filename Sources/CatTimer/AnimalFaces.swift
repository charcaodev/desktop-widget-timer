import CoreGraphics

extension AnimalArt {
    static func face(in c: CGContext, animal: Animal, mood: Mood, blink: Bool) {
        switch animal {
        case .cat: cat(in: c)
        case .dog: dog(in: c, mood: mood)
        case .bear: bear(in: c)
        case .crocodile: crocodile(in: c)
        }

        for mirror in [false, true] {
            c.saveGState()
            if mirror {
                c.translateBy(x: 98, y: 0)
                c.scaleBy(x: -1, y: 1)
            }
            switch animal {
            case .cat: break
            case .dog, .bear: c.translateBy(x: 0, y: -3)
            case .crocodile: c.translateBy(x: -1, y: -14)
            }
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
            c.restoreGState()
        }
    }

    private static func cat(in c: CGContext) {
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
            let smile = CGMutablePath()
            smile.move(to: CGPoint(x: 49, y: 47.8))
            smile.curve(49, 52.5, 43, 53, 42, 49.5)
            c.stroke(smile, ink, width: 2.3)
            c.restoreGState()
        }
        c.ellipse(46, 44.5, 6, 4, ink)
    }

    private static func dog(in c: CGContext, mood: Mood) {
        let honey = 0xF4BD79
        let head = CGMutablePath()
        head.move(to: CGPoint(x: 49, y: 11))
        head.curve(25, 11, 15, 21, 14, 43)
        head.curve(11, 61, 31, 66, 49, 66)
        head.curve(67, 66, 87, 61, 84, 43)
        head.curve(83, 21, 73, 11, 49, 11)
        c.stroke(head, white, width: 6)
        c.paint(head, honey)
        c.saveGState()
        c.addPath(head)
        c.clip()
        let blaze = CGMutablePath()
        blaze.move(to: CGPoint(x: 44, y: 10))
        blaze.curve(47, 24, 42, 34, 38, 40)
        blaze.addLine(to: CGPoint(x: 60, y: 40))
        blaze.curve(56, 34, 51, 24, 54, 10)
        c.paint(blaze, cream)
        c.ellipse(27, 37, 44, 34, cream)
        c.restoreGState()
        c.stroke(head, ink, width: 3)

        for mirror in [false, true] {
            c.saveGState()
            if mirror {
                c.translateBy(x: 98, y: 0)
                c.scaleBy(x: -1, y: 1)
            }
            let ear = CGMutablePath()
            ear.move(to: CGPoint(x: 31, y: 18))
            ear.curve(21, 4, 6, 21, 5, 39)
            ear.curve(4, 55, 16, 56, 21, 46)
            ear.curve(24, 38, 23, 26, 31, 18)
            c.stroke(ear, white, width: 5.8)
            c.paint(ear, 0xB66A40)
            c.stroke(ear, ink, width: 2.8)
            c.ellipse(24, 44, 10, 5.5, pink)
            c.restoreGState()
        }
        if mood != .napping {
            c.ellipse(44.5, 47, 9, 11, pink, stroke: ink, width: 2)
        }
        c.ellipse(43.5, 40, 11, 7.5, ink)
        c.ellipse(45.5, 41.5, 3.5, 2, 0x896369)
        let mouth = CGMutablePath()
        mouth.move(to: CGPoint(x: 39, y: 48))
        mouth.curve(40, 53, 48, 52, 49, 46)
        mouth.curve(50, 52, 58, 53, 59, 48)
        c.stroke(mouth, ink, width: 2.3)
    }

    private static func bear(in c: CGContext) {
        let fur = Animal.bear.pawColor
        let head = CGPath(ellipseIn: CGRect(x: 12, y: 12, width: 74, height: 56), transform: nil)
        c.stroke(head, white, width: 6.5)
        for x: CGFloat in [10, 62] {
            c.ellipse(x, 6, 26, 26, fur, stroke: white, width: 6.2)
            c.ellipse(x, 6, 26, 26, fur, stroke: ink, width: 3)
            c.ellipse(x + 6, 12, 14, 14, 0x774436)
        }
        c.paint(head, fur)
        c.stroke(head, ink, width: 3)
        c.ellipse(21, 44, 11, 6, pink)
        c.ellipse(66, 44, 11, 6, pink)
        c.ellipse(35, 39, 28, 22, 0xFFD8A2)
        c.ellipse(43, 42, 12, 8, ink)
        c.ellipse(45, 43, 4, 2, 0x896369)
        c.line(49, 48, 49, 54, ink, width: 2.4)
        let smile = CGMutablePath()
        smile.move(to: CGPoint(x: 43, y: 53))
        smile.curve(47, 56, 51, 56, 55, 53)
        c.stroke(smile, ink, width: 2.3)
    }

    private static func crocodile(in c: CGContext) {
        let green = Animal.crocodile.pawColor
        let head = CGMutablePath()
        head.move(to: CGPoint(x: 15, y: 33))
        head.curve(13, 10, 32, 2, 44, 15)
        head.curve(47, 14, 51, 14, 54, 15)
        head.curve(66, 2, 85, 10, 83, 33)
        head.curve(100, 40, 89, 66, 70, 66)
        head.curve(55, 68, 43, 68, 28, 66)
        head.curve(9, 66, -2, 40, 15, 33)
        c.stroke(head, white, width: 6.4)
        c.paint(head, green)
        c.saveGState()
        c.addPath(head)
        c.clip()
        c.ellipse(6, 44, 86, 32, 0xF6F1AE)
        c.restoreGState()
        c.stroke(head, ink, width: 3)
        c.ellipse(15, 38, 11, 6, 0xFFAC96)
        c.ellipse(72, 38, 11, 6, 0xFFAC96)
        c.ellipse(39, 37, 4, 5, 0x346749)
        c.ellipse(55, 37, 4, 5, 0x346749)
        for x: CGFloat in [25, 65] {
            let tooth = CGMutablePath()
            tooth.move(to: CGPoint(x: x, y: 50))
            tooth.curve(x + 3, 60, x + 5, 61, x + 8, 51)
            tooth.closeSubpath()
            c.paint(tooth, white)
            c.stroke(tooth, ink, width: 1.8)
        }
        let smile = CGMutablePath()
        smile.move(to: CGPoint(x: 18, y: 47))
        smile.curve(27, 54, 71, 54, 80, 47)
        c.stroke(smile, ink, width: 2.5)
    }
}
