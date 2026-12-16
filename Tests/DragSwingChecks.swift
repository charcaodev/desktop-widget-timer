import CoreGraphics
import TimerCore

func checkDragSwing() {
    func pull(speed: CGFloat, grip: CGPoint = .zero, frames: Int = 60) -> DragSwing {
        var swing = DragSwing(point: .zero, offset: grip, time: 0)
        for step in 1...frames {
            let time = Double(step) / Double(frames)
            swing.drag(to: CGPoint(x: time * speed, y: 0), at: time)
            check(abs(swing.angle) <= DragSwing.limit)
        }
        return swing
    }

    let gentle = pull(speed: 80)
    let fast = pull(speed: 640)
    check(gentle.angle > 0 && fast.angle > gentle.angle)
    check(abs(pull(speed: -640).angle + fast.angle) < 0.0001)
    check(abs(pull(speed: 640, frames: 120).angle - fast.angle) < 0.02)
    var reversal = fast
    for step in 1...20 {
        reversal.drag(to: CGPoint(x: 640 - step * 12, y: 0), at: 1 + Double(step) / 60)
    }
    check(reversal.angle < 0)
    reversal.advance(to: 2.5)
    check(reversal.settled && reversal.transform.isIdentity)

    let art = CGRect(origin: .zero, size: Placement.animalSize)
    for x in [-art.midX, 0, art.midX] {
        for y in [-art.midY, 0, art.midY] {
            for speed: CGFloat in [-1800, 1800] {
                let grip = CGPoint(x: x, y: y)
                let swing = pull(speed: speed, grip: grip)
                let pivot = swing.pivot.applying(swing.transform)
                check(hypot(pivot.x - art.midX - x, pivot.y - art.midY + y) < 0.0001)
                let frame = swing.drawingFrame(for: art)
                check(frame.midX == art.midX && frame.midY == art.midY)
                check(frame.contains(art.applying(swing.transform)))
            }
        }
    }
    print("Passed drag speed, reversal, settling, pivot and drawing bounds")
}
