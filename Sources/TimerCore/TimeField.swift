import Foundation

/// The editor and the running clock share the same hours, minutes and seconds.
public enum TimeField: String, CaseIterable {
    case hours, minutes, seconds

    public var next: Self? {
        switch self {
        case .hours: return .minutes
        case .minutes: return .seconds
        case .seconds: return nil
        }
    }

    public var previous: Self? {
        switch self {
        case .hours: return nil
        case .minutes: return .hours
        case .seconds: return .minutes
        }
    }

    private var unit: Int {
        switch self {
        case .hours: return 3600
        case .minutes: return 60
        case .seconds: return 1
        }
    }

    private var count: Int { self == .hours ? 100 : 60 }

    public func value(in duration: Int) -> Int {
        duration / unit % count
    }

    public func replacing(in duration: Int, with value: Int) -> Int {
        let bounded = min(count - 1, max(0, value))
        return duration + (bounded - self.value(in: duration)) * unit
    }

    public func stepping(in duration: Int, by delta: Int) -> Int {
        replacing(in: duration, with: (value(in: duration) + delta + count) % count)
    }

    public static func clock(_ duration: Int) -> String {
        let seconds = min(Countdown.maximum, max(0, duration))
        return allCases.map { String(format: "%02d", $0.value(in: seconds)) }.joined(separator: ":")
    }
}
