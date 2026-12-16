import AppKit

class FloatingPanel: NSPanel {
    init(size: CGSize, title: String) {
        super.init(contentRect: CGRect(origin: .zero, size: size),
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        self.title = title
        isOpaque = false
        backgroundColor = .clear
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        isMovable = false
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        animationBehavior = .none
        hasShadow = false
    }

    override var canBecomeKey: Bool { false }
}

final class TimerPanel: FloatingPanel {
    var onDismiss: (() -> Void)?
    override var canBecomeKey: Bool { true }

    func dismiss() {
        orderOut(nil)
        onDismiss?()
    }

    override func cancelOperation(_ sender: Any?) { dismiss() }

    override func resignKey() {
        super.resignKey()
        dismiss()
    }
}
