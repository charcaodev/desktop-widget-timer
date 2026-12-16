import CoreGraphics
import Foundation

/// A damped pendulum driven by pointer travel. The pivot stays under the grab
/// point, even when the panel grows to make room for the rotated artwork.
public struct DragSwing {
    public static let limit = CGFloat.pi / 4
    public private(set) var angle: CGFloat = 0
    private var angularVelocity: CGFloat = 0
    private var lastPoint: CGPoint
    private var time: TimeInterval
    private let offset: CGPoint

    public init(point: CGPoint, offset: CGPoint, time: TimeInterval) {
        lastPoint = point
        self.time = time
        self.offset = offset
    }

    public var settled: Bool { angle == 0 && angularVelocity == 0 }

    /// The desktop Y axis points up, while the artwork Y axis points down.
    public var pivot: CGPoint {
        let size = Placement.animalSize
        return CGPoint(x: size.width / 2 + offset.x, y: size.height / 2 - offset.y)
    }

    public var transform: CGAffineTransform {
        CGAffineTransform(translationX: pivot.x, y: pivot.y)
            .rotated(by: angle)
            .translatedBy(x: -pivot.x, y: -pivot.y)
    }

    public func drawingFrame(for frame: CGRect) -> CGRect {
        // An opposite corner can move farther than the center when held by an ear.
        let dx = ceil((frame.height / 2 + abs(offset.y)) * sin(Self.limit)) + 3
        let dy = ceil((frame.width / 2 + abs(offset.x)) * sin(Self.limit)) + 3
        return frame.insetBy(dx: -dx, dy: -dy)
    }

    public mutating func drag(to point: CGPoint, at now: TimeInterval) {
        advance(to: now)
        let dx = point.x - lastPoint.x
        let dy = point.y - lastPoint.y
        lastPoint = point
        // Each delta adds momentum. A vertical tug also turns an off-center grip.
        let lever = offset.x / (Placement.animalSize.width / 2)
        let impulse = 0.35 * (dx - dy * lever)
        angularVelocity = max(-18, min(18, angularVelocity + impulse))
    }

    public mutating func advance(to now: TimeInterval) {
        guard now > time else { return }
        let dt = CGFloat(now - time)
        time = now
        guard !settled else { return }
        // Exact damped spring solution between samples, independent of refresh rate.
        let decay: CGFloat = 11
        let frequency: CGFloat = 16
        let envelope = exp(-decay * dt)
        let cosine = cos(frequency * dt)
        let sine = sin(frequency * dt) / frequency
        let displacement = angle
        let stiffness = decay * decay + frequency * frequency
        angle = envelope * (displacement * cosine + (angularVelocity + decay * displacement) * sine)
        angularVelocity = envelope * (angularVelocity * cosine - (stiffness * displacement + decay * angularVelocity) * sine)
        if abs(angle) >= Self.limit {
            angle = angle < 0 ? -Self.limit : Self.limit
            angularVelocity = 0
        } else if abs(angle) < 0.001 && abs(angularVelocity) < 0.02 {
            angle = 0
            angularVelocity = 0
        }
    }
}
