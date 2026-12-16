import CoreGraphics
import Foundation

public struct Placement: Equatable, Codable {
    public enum Side: String, Codable { case left, right }

    public static let animalSize = CGSize(width: 114, height: 100)
    public static let peekSize = CGSize(width: 42, height: 88)
    public static let panelSize = CGSize(width: 300, height: 266)
    public var center: CGPoint
    public var side: Side?

    public init(center: CGPoint, side: Side? = nil) {
        self.center = center
        self.side = side
    }

    public static func initial(in area: CGRect) -> Self {
        Self(center: CGPoint(x: area.maxX - 110, y: area.minY + 156))
    }

    public func frame(in area: CGRect) -> CGRect {
        let size = side == nil ? Self.animalSize : Self.peekSize
        var x = center.x - size.width / 2
        if side == .left { x = area.minX }
        if side == .right { x = area.maxX - size.width }
        let y = center.y - size.height / 2
        return CGRect(origin: CGPoint(x: x, y: y), size: size).fitted(in: area)
    }

    public func panel(in area: CGRect) -> CGRect {
        let animal = frame(in: area)
        let size = Self.panelSize
        let safe = area.insetBy(dx: 8, dy: 8)
        let left = animal.minX - size.width - 6
        let right = animal.maxX + 6
        let preferLeft = animal.midX > area.midX
        let x = preferLeft ? left : right
        let y = animal.midY - size.height / 2
        return CGRect(origin: CGPoint(x: x, y: y), size: size).fitted(in: safe)
    }

    // Test the unbounded drop point, before clamping the expanded animal on screen.
    public static func drop(center: CGPoint, in area: CGRect) -> Self {
        let threshold = animalSize.width / 2 - 9
        let side: Side? = center.x <= area.minX + threshold ? .left :
            (center.x >= area.maxX - threshold ? .right : nil)
        return Self(center: center, side: side).normalized(in: area)
    }

    public func normalized(in area: CGRect) -> Self {
        let frame = frame(in: area)
        return Self(center: CGPoint(x: frame.midX, y: frame.midY), side: side)
    }
}

private extension CGRect {
    func fitted(in area: CGRect) -> CGRect {
        let x = max(area.minX, min(minX, area.maxX - width))
        let y = max(area.minY, min(minY, area.maxY - height))
        return CGRect(x: x.rounded(), y: y.rounded(), width: width, height: height)
    }
}
