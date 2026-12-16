import Foundation

public struct Countdown: Codable, Equatable {
    public enum Phase: Codable, Equatable {
        case ready
        case running(until: Date)
        case paused(remaining: TimeInterval)
        case finished
    }

    public static let maximum = 100 * 3600 - 1
    public private(set) var duration = 25 * 60
    public private(set) var phase: Phase = .ready

    public init() {}

    public var isRunning: Bool {
        if case .running = phase { return true }
        return false
    }

    public mutating func setDuration(_ seconds: Int) {
        guard phase == .ready else { return }
        duration = min(max(0, seconds), Self.maximum)
    }

    public func remaining(at now: Date) -> TimeInterval {
        switch phase {
        case .ready: return TimeInterval(duration)
        case .running(let end): return max(0, end.timeIntervalSince(now))
        case .paused(let seconds): return seconds
        case .finished: return 0
        }
    }

    public mutating func start(at now: Date) {
        guard duration > 0, !isRunning else { return }
        let seconds = phase == .finished ? TimeInterval(duration) : remaining(at: now)
        phase = .running(until: now.addingTimeInterval(seconds))
    }

    public mutating func pause(at now: Date) {
        guard isRunning else { return }
        let seconds = remaining(at: now)
        phase = seconds > 0 ? .paused(remaining: seconds) : .finished
    }

    /// Returns true only on the transition to finished, even after a delayed wake.
    @discardableResult
    public mutating func update(at now: Date) -> Bool {
        guard isRunning, remaining(at: now) <= 0 else { return false }
        phase = .finished
        return true
    }

    public mutating func reset() {
        phase = .ready
    }
}
