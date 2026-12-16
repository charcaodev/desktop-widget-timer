import AppKit
import SwiftUI
import TimerCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = TimerModel()
    private let cat = CatView(frame: CGRect(origin: .zero, size: Placement.catSize))
    private let widget = FloatingPanel(size: Placement.catSize, title: "Cat Timer")
    private let panel = TimerPanel(size: Placement.panelSize, title: "Timer")
    private var placement = Placement(center: .zero)

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let main = NSScreen.main else { return }
        placement = UserDefaults.standard.data(forKey: "placement").flatMap {
            try? JSONDecoder().decode(Placement.self, from: $0)
        } ?? .initial(in: main.visibleFrame)

        cat.onClick = { [weak self] in self?.togglePanel() }
        cat.onDrag = { [weak self] point, offset, released in
            self?.drag(point, offset: offset, released: released)
        }
        cat.showMenu = { [weak self] event in self?.showMenu(event) }
        widget.contentView = cat
        panel.contentView = NSHostingView(rootView: TimerView(model: model) { [weak self] in
            self?.panel.orderOut(nil)
        })
        panel.hasShadow = true
        model.onChange = { [weak self] in self?.updateCat() }
        model.onFinish = { [weak self] in self?.showTimer(activate: false) }
        updateCat()
        layout(in: screen(for: placement.center))
        widget.orderFrontRegardless()
        model.refresh()
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refresh), name: NSWorkspace.didWakeNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(refresh), name: .NSSystemClockDidChange, object: nil)
    }

    @objc private func refresh(_ note: Notification) { model.refresh() }

    private func updateCat() {
        switch model.countdown.phase {
        case .ready, .paused: cat.mood = .awake
        case .running: cat.mood = .napping
        case .finished: cat.mood = .happy
        }
        cat.toolTip = model.countdown.isRunning ? "Show countdown" : "Click for timer · Drag to either edge to tuck"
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
        case .left: cat.pose = .left
        case .right: cat.pose = .right
        case nil: cat.pose = .sitting
        }
        widget.setFrame(placement.frame(in: area), display: true)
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
        let area = screen(for: placement.center).visibleFrame
        panel.setFrame(placement.panel(in: area), display: true)
        if activate { panel.makeKeyAndOrderFront(nil) }
        else { panel.orderFrontRegardless() }
    }

    private func showMenu(_ event: NSEvent) {
        let menu = NSMenu()
        func item(_ label: String, _ action: Selector) {
            let item = menu.addItem(withTitle: label, action: action, keyEquivalent: "")
            item.target = self
        }
        item(panel.isVisible ? "Hide Timer" : "Show Timer", #selector(menuTimer))
        menu.addItem(.separator())
        if placement.side != nil { item("Bring Cat Out", #selector(bringOut)) }
        if placement.side != .left { item("Tuck Left", #selector(tuckLeft)) }
        if placement.side != .right { item("Tuck Right", #selector(tuckRight)) }
        menu.addItem(.separator())
        item("Quit Cat Timer", #selector(quit))
        NSMenu.popUpContextMenu(menu, with: event, for: cat)
    }

    @objc private func menuTimer() { togglePanel() }
    @objc private func tuckLeft() { move(to: .left) }
    @objc private func tuckRight() { move(to: .right) }
    @objc private func bringOut() { move(to: nil) }
    @objc private func quit() { NSApp.terminate(nil) }

    private func move(to side: Placement.Side?) {
        let screen = screen(for: placement.center)
        placement.side = side
        layout(in: screen)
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
