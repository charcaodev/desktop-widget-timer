import AppKit
import SwiftUI
import TimerCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = TimerModel()
    private let animalView = AnimalView(frame: CGRect(origin: .zero, size: Placement.animalSize))
    private let widget = FloatingPanel(size: Placement.animalSize, title: "Cat Timer")
    private let panel = TimerPanel(size: Placement.panelSize, title: "Timer")
    private var placement = Placement(center: .zero)

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let main = NSScreen.main else { return }
        placement = UserDefaults.standard.data(forKey: "placement").flatMap {
            try? JSONDecoder().decode(Placement.self, from: $0)
        } ?? .initial(in: main.visibleFrame)

        animalView.onClick = { [weak self] in self?.togglePanel() }
        animalView.onDrag = { [weak self] point, offset, released in
            self?.drag(point, offset: offset, released: released)
        }
        widget.contentView = animalView
        panel.contentView = NSHostingView(rootView: TimerView(model: model) { [weak self] in
            self?.panel.orderOut(nil)
        })
        panel.hasShadow = true
        model.onChange = { [weak self] in self?.updateAnimal() }
        model.onFinish = { [weak self] in self?.showTimer(activate: false) }
        updateAnimal()
        layout(in: screen(for: placement.center))
        widget.orderFrontRegardless()
        model.refresh()
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refresh), name: NSWorkspace.didWakeNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(refresh), name: .NSSystemClockDidChange, object: nil)
    }

    @objc private func refresh(_ note: Notification) { model.refresh() }

    private func updateAnimal() {
        animalView.animal = model.animal
        switch model.countdown.phase {
        case .ready, .paused: animalView.mood = .awake
        case .running: animalView.mood = .napping
        case .finished: animalView.mood = .happy
        }
        animalView.toolTip = model.countdown.isRunning ? "Show countdown" : "Click for timer · Drag to either edge to tuck"
    }

    private func screen(for point: CGPoint) -> NSScreen {
        NSScreen.screens.first { $0.frame.contains(point) } ?? NSScreen.main ?? NSScreen.screens[0]
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        guard !NSScreen.screens.isEmpty else { return }
        layout(in: screen(for: placement.center))
    }

    private func layout(in screen: NSScreen, save: Bool = true) {
        let area = screen.visibleFrame
        placement = placement.normalized(in: area)
        switch placement.side {
        case .left: animalView.pose = .left
        case .right: animalView.pose = .right
        case nil: animalView.pose = .sitting
        }
        let frame = placement.frame(in: area)
        widget.setFrame(animalView.drawingFrame(for: frame), display: true)
        if panel.isVisible { panel.setFrame(placement.panel(in: area), display: true) }
        if save {
            UserDefaults.standard.set(try? JSONEncoder().encode(placement), forKey: "placement")
        }
    }

    private func drag(_ point: CGPoint, offset: CGPoint, released: Bool) {
        if panel.isVisible { panel.orderOut(nil) }
        let screen = screen(for: point)
        let area = screen.visibleFrame
        var center = CGPoint(x: point.x - offset.x, y: point.y - offset.y)
        if released {
            // Even a grab near the ear should tuck if the pointer reaches the edge.
            if point.x <= area.minX + 5 { center.x = area.minX }
            if point.x >= area.maxX - 5 { center.x = area.maxX }
            placement = .drop(center: center, in: area)
        } else {
            placement = Placement(center: center)
        }
        layout(in: screen, save: released)
    }

    private func togglePanel() {
        if panel.isVisible { panel.orderOut(nil) }
        else { showTimer(activate: true) }
    }

    private func showTimer(activate: Bool) {
        model.showingSettings = false
        let area = screen(for: placement.center).visibleFrame
        panel.setFrame(placement.panel(in: area), display: true)
        if activate { panel.makeKeyAndOrderFront(nil) }
        else { panel.orderFrontRegardless() }
    }
}

@main
struct CatTimerApp {
    @MainActor static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.setActivationPolicy(.accessory)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}
