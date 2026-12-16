import AppKit
import TimerCore

final class AnimalView: NSView {
    var onClick: (() -> Void)?
    var onDrag: ((_ point: CGPoint, _ offset: CGPoint, _ released: Bool) -> Void)?
    var animal = Animal.cat {
        didSet {
            setAccessibilityLabel("\(animal.name) timer")
            needsDisplay = true
        }
    }
    var pose = AnimalArt.Pose.sitting {
        didSet {
            // Peeking and walking use their own frame and orientation.
            if pose != .sitting { stopSwing() }
            needsDisplay = true
        }
    }
    var mood = AnimalArt.Mood.awake { didSet { needsDisplay = true } }

    private var animation: Timer?
    private var swing: DragSwing?
    private var swingTimer: Timer?
    private var downAt: CGPoint?
    private var grabOffset = CGPoint.zero
    private var dragging = false
    private var wave: CGFloat = 0
    private var blink = false

    var isPressed: Bool { downAt != nil }
    override var isFlipped: Bool { true }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        animation?.invalidate()
        stopSwing()
        guard window != nil else { return }
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
        setAccessibilityLabel("Animal Timer")
        setAccessibilityHelp("Click for the timer. Drag to either side to tuck away.")
        let timer = Timer(timeInterval: 0.125, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.animate() }
        }
        timer.tolerance = 0.035
        animation = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func animate() {
        guard window?.occlusionState.contains(.visible) == true else { return }
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            if blink || wave != 0 {
                blink = false
                wave = 0
                needsDisplay = true
            }
            return
        }

        let time = ProcessInfo.processInfo.systemUptime
        let wasBlinking = blink
        blink = time.truncatingRemainder(dividingBy: 4.75) < 0.16
        wave = sin(time * 1.65)
        if pose == .sitting || wasBlinking != blink { needsDisplay = true }
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.clear(bounds)
        context.saveGState()
        defer { context.restoreGState() }
        if let swing {
            let size = Placement.animalSize
            context.translateBy(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2)
            context.concatenate(swing.transform)
        }
        AnimalArt.draw(in: context, animal: animal, pose: pose, mood: mood, blink: blink, wave: wave)
    }

    func drawingFrame(for frame: CGRect) -> CGRect {
        swing?.drawingFrame(for: frame) ?? frame
    }

    private func pull(from start: CGPoint, to point: CGPoint) {
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        let now = ProcessInfo.processInfo.systemUptime
        if swing == nil {
            swing = DragSwing(point: start, offset: grabOffset, time: now)
            let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.advanceSwing() }
            }
            swingTimer = timer
            RunLoop.main.add(timer, forMode: .common)
        }
        swing?.drag(to: point, at: now)
    }

    private func advanceSwing() {
        guard var swing else { return }
        swing.advance(to: ProcessInfo.processInfo.systemUptime)
        self.swing = swing
        if (!dragging && swing.settled) || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            restoreFrame()
        }
        needsDisplay = true
    }

    private func restoreFrame() {
        guard swing != nil, let window else { return }
        stopSwing()
        let size = Placement.animalSize
        let frame = window.frame.insetBy(dx: (window.frame.width - size.width) / 2,
                                         dy: (window.frame.height - size.height) / 2)
        window.setFrame(frame, display: true)
    }

    private func stopSwing() {
        swingTimer?.invalidate()
        swingTimer = nil
        swing = nil
    }

    override func accessibilityPerformPress() -> Bool {
        onClick?()
        return true
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .pointingHand) }

    override func mouseDown(with event: NSEvent) {
        guard let window, !event.modifierFlags.contains(.control) else { return }
        let point = window.convertPoint(toScreen: event.locationInWindow)
        // A new grip can interrupt the previous swing before it settles.
        restoreFrame()
        downAt = point
        grabOffset = CGPoint(x: point.x - window.frame.midX, y: point.y - window.frame.midY)
        dragging = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard let downAt, let window else { return }
        let point = window.convertPoint(toScreen: event.locationInWindow)
        guard dragging || hypot(point.x - downAt.x, point.y - downAt.y) >= 3 else { return }
        if !dragging { NSCursor.closedHand.push() }
        dragging = true
        pull(from: downAt, to: point)
        onDrag?(point, grabOffset, false)
    }

    override func mouseUp(with event: NSEvent) {
        guard let downAt, let window else { return }
        self.downAt = nil
        let point = window.convertPoint(toScreen: event.locationInWindow)
        if dragging { NSCursor.pop() }
        if dragging || hypot(point.x - downAt.x, point.y - downAt.y) >= 3 {
            onDrag?(point, grabOffset, true)
        } else {
            onClick?()
        }
        dragging = false
    }
}
