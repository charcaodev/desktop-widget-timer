import AppKit
import Combine
import TimerCore

@MainActor
final class TimerModel: ObservableObject {
    @Published private(set) var countdown: Countdown
    @Published private(set) var seconds = 0
    @Published var showingSettings = false
    @Published var theme: Theme {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: "theme") }
    }
    @Published var animal: Animal {
        didSet {
            UserDefaults.standard.set(animal.rawValue, forKey: "animal")
            onChange?()
        }
    }
    @Published var sound: Bool {
        didSet { UserDefaults.standard.set(sound, forKey: "sound") }
    }
    var onChange: (() -> Void)?
    var onFinish: (() -> Void)?
    private var tick: Timer?
    private var activity: NSObjectProtocol?
    private let chime = NSSound(named: "Glass")

    init() {
        let defaults = UserDefaults.standard
        theme = defaults.string(forKey: "theme").flatMap(Theme.init(rawValue:)) ?? .linear
        animal = defaults.string(forKey: "animal").flatMap(Animal.init(rawValue:)) ?? .cat
        sound = defaults.object(forKey: "sound") as? Bool ?? true
        countdown = defaults.data(forKey: "timer").flatMap {
            try? JSONDecoder().decode(Countdown.self, from: $0)
        } ?? Countdown()
        seconds = Int(ceil(countdown.remaining(at: Date())))
    }

    func setDuration(_ value: Int) {
        guard countdown.phase == .ready else { return }
        countdown.setDuration(value)
        refresh(changed: true)
    }

    func toggle() {
        let now = Date()
        if countdown.isRunning {
            countdown.pause(at: now)
        } else {
            countdown.start(at: now)
        }
        refresh(changed: true)
    }

    func reset() {
        countdown.reset()
        refresh(changed: true)
    }

    func refresh(changed: Bool = false) {
        tick?.invalidate()
        tick = nil
        let now = Date()
        let expired = countdown.isRunning && countdown.update(at: now)
        let remaining = countdown.remaining(at: now)
        seconds = Int(ceil(remaining))
        if changed || expired {
            UserDefaults.standard.set(try? JSONEncoder().encode(countdown), forKey: "timer")
            onChange?()
            if countdown.phase == .finished {
                if sound { chime?.play() }
                onFinish?()
            }
        }
        guard countdown.isRunning else {
            if let activity { ProcessInfo.processInfo.endActivity(activity) }
            activity = nil
            return
        }
        if activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep, reason: "Countdown in progress")
        }

        // Align each tick with the next displayed second, even after a late callback.
        let delay = max(0.01, remaining - Double(seconds - 1))
        let timer = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        tick = timer
        RunLoop.main.add(timer, forMode: .common)
    }
}
