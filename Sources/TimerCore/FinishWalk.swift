import Foundation

/// A single trip with a fixed end time, even when the pointer moves.
public struct FinishWalk {
    public let duration: TimeInterval
    public private(set) var facingRight: Bool
    public private(set) var stride: CGFloat = 0
    private var center: CGPoint
    private var target: (animal: CGRect, panel: CGRect)
    private var progress: CGFloat = 0
    private var side: Placement.Side

    public var arrived: Bool { progress >= 1 }
    public var panel: CGRect { target.panel }
    public var frame: CGRect {
        let size = Placement.animalSize
        return CGRect(x: (center.x - size.width / 2).rounded(), y: (center.y - size.height / 2).rounded(),
                      width: size.width, height: size.height)
    }

    public init(from start: CGPoint, cursor: CGPoint, in area: CGRect) {
        center = start
        side = start.x < cursor.x ? .left : .right
        target = Placement.finishFrames(near: cursor, in: area, prefer: side)
        facingRight = target.animal.midX > center.x
        let distance = hypot(target.animal.midX - center.x, target.animal.midY - center.y)
        duration = min(2.2, 0.75 + distance / 900)
    }

    public mutating func advance(to elapsed: TimeInterval, cursor: CGPoint, in area: CGRect) {
        let t = min(1, max(0, elapsed / duration))
        // Ease into and out of the walk. Apply only this frame's share of the
        // remaining distance so a new pointer position doesn't teleport the pet.
        let next = t * t * (3 - 2 * t)
        guard next > progress else { return }
        target = Placement.finishFrames(near: cursor, in: area, prefer: side)
        side = target.animal.midX < cursor.x ? .left : .right
        let fraction = (next - progress) / (1 - progress)
        let dx = target.animal.midX - center.x
        if abs(dx) > 4 { facingRight = dx > 0 }
        center.x += dx * fraction
        center.y += (target.animal.midY - center.y) * fraction
        stride = elapsed * 2.6 * 2 * .pi
        progress = next
    }
}
