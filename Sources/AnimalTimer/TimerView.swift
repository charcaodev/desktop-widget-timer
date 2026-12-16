import SwiftUI
import TimerCore

struct TimerView: View {
    @ObservedObject var model: TimerModel
    let close: () -> Void

    @State private var editing: TimeField?
    @State private var firstDigit: Int?
    @FocusState private var focused: Bool

    private var palette: Palette { model.theme.palette }
    private var phase: Countdown.Phase { model.countdown.phase }

    private var title: String {
        if case .paused = phase { return "Paused" }
        return "Timer"
    }

    private var action: String {
        switch phase {
        case .ready: return "Start"
        case .running: return "Pause"
        case .paused: return "Resume"
        case .finished: return "Repeat"
        }
    }

    var body: some View {
        Group {
            if model.showingSettings {
                SettingsView(model: model, close: close)
            } else {
                timer
            }
        }
        .padding(16)
        .frame(width: Placement.panelSize.width, height: Placement.panelSize.height)
        .foregroundStyle(palette.text)
        .tint(palette.accent)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.background)
                .strokeBorder(palette.border, lineWidth: 1)
        }
    }

    private var timer: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "timer").foregroundStyle(palette.accent)
                Text(title).font(.system(size: 15, weight: .semibold))
                Spacer()
                symbol(model.sound ? "speaker.wave.2.fill" : "speaker.slash.fill",
                       model.sound ? "Mute chime" : "Enable chime") { model.sound.toggle() }
                symbol("gearshape.fill", "Settings") {
                    select(nil)
                    model.showingSettings = true
                }
                symbol("xmark", "Close timer", action: close)
            }
            .frame(height: 26)

            if phase == .ready {
                Spacer()
                HStack(spacing: 1) {
                    ForEach(TimeField.allCases, id: \.self) { field in
                        if field != .hours {
                            Text(":").foregroundStyle(palette.secondary).offset(y: -3)
                        }
                        component(field)
                    }
                }
                .font(.system(size: 46, weight: .medium).monospacedDigit())
                Spacer()
                HStack(spacing: 6) {
                    ForEach([1, 5, 10, 15, 25, 60], id: \.self) { minutes in
                        let selected = model.countdown.duration == minutes * 60
                        Button {
                            select(nil)
                            model.setDuration(minutes * 60)
                        } label: {
                            Text(minutes == 60 ? "1h" : "\(minutes)m")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(selected ? palette.accent : palette.text)
                                .frame(maxWidth: .infinity)
                                .frame(height: 28)
                        }
                        .buttonStyle(SoftButton(fill: selected ? palette.selected : palette.surface, radius: 7))
                        .accessibilityLabel(presetLabel(minutes))
                    }
                }
                .padding(.bottom, 16)
            } else if phase == .finished {
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: "bell.and.waves.left.and.right.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(palette.accent)
                        .accessibilityHidden(true)
                    Text("Time’s up!")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                    Text(TimeField.clock(model.seconds))
                        .font(.system(size: 17, weight: .medium).monospacedDigit())
                        .foregroundStyle(palette.secondary)
                }
                Spacer()
            } else {
                Spacer()
                Text(TimeField.clock(model.seconds))
                    .font(.system(size: 54, weight: .medium).monospacedDigit())
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
                GeometryReader { bounds in
                    let progress = Double(model.seconds) / Double(max(1, model.countdown.duration))
                    Capsule().fill(palette.border)
                    Capsule().fill(palette.accent)
                        .frame(width: bounds.size.width * min(1, progress))
                        .animation(.linear(duration: 0.2), value: model.seconds)
                }
                .frame(height: 5)
                .padding(.horizontal, 12)
                .padding(.top, 14)
                .padding(.bottom, 10)
                Spacer()
            }

            HStack(spacing: 10) {
                Button {
                    select(nil)
                    if phase == .ready { model.setDuration(25 * 60) } else { model.reset() }
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 16, weight: .medium))
                        .frame(width: 42, height: 42)
                }
                .buttonStyle(SoftButton(fill: palette.surface, radius: 9))
                .accessibilityLabel("Reset")
                .help(phase == .ready ? "Reset to 25 minutes" : "Reset timer")
                Button(action: toggle) {
                    HStack(spacing: 8) {
                        Image(systemName: model.countdown.isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 13))
                        Text(action).font(.system(size: 15, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                }
                .foregroundStyle(palette.buttonText)
                .buttonStyle(SoftButton(fill: palette.button, radius: 9))
                .disabled(model.countdown.duration == 0)
                .opacity(model.countdown.duration == 0 ? 0.45 : 1)
            }
        }
        .focusable()
        .focusEffectDisabled()
        .focused($focused)
        .onAppear { focused = true }
        .onKeyPress(.return) { toggle(); return .handled }
        .onKeyPress(.space) { toggle(); return .handled }
        .onKeyPress(.leftArrow) { select(editing?.previous ?? .hours); return .handled }
        .onKeyPress(.rightArrow) { select(editing?.next ?? .seconds); return .handled }
        .onKeyPress(.upArrow) { step(editing ?? .minutes, by: 1); return .handled }
        .onKeyPress(.downArrow) { step(editing ?? .minutes, by: -1); return .handled }
        .onKeyPress(.delete) { set(editing ?? .minutes, to: 0); firstDigit = nil; return .handled }
        .onKeyPress(characters: .decimalDigits) { key in
            guard phase == .ready, let digit = Int(key.characters) else { return .ignored }
            let unit = editing ?? .hours
            if let firstDigit {
                set(unit, to: firstDigit * 10 + digit)
                select(unit.next)
            } else {
                select(unit)
                set(unit, to: digit)
                firstDigit = digit
            }
            return .handled
        }
    }

    private func symbol(_ name: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(palette.secondary)
                .frame(width: 26, height: 26)
        }
        .buttonStyle(SoftButton(fill: .clear, radius: 8))
        .help(label)
        .accessibilityLabel(label)
    }

    private func component(_ unit: TimeField) -> some View {
        let number = unit.value(in: model.seconds)
        return VStack(spacing: 0) {
            arrow(unit, 1)
            Button { select(unit) } label: {
                Text(String(format: "%02d", number))
                    .frame(width: 69, height: 55)
                    .foregroundStyle(editing == unit ? palette.accent : palette.text)
            }
            .buttonStyle(SoftButton(fill: editing == unit ? palette.selected : .clear, radius: 9))
            .accessibilityLabel("Edit \(unit.rawValue)")
            .accessibilityValue(String(number))
            .help("Click to type \(unit.rawValue)")
            arrow(unit, -1)
        }
    }

    private func arrow(_ unit: TimeField, _ delta: Int) -> some View {
        Button { step(unit, by: delta) } label: {
            Image(systemName: delta == 1 ? "chevron.up" : "chevron.down")
                .font(.system(size: 13, weight: .bold))
                .frame(width: 54, height: 22)
                .foregroundStyle(palette.secondary)
        }
        .buttonStyle(SoftButton(fill: .clear, radius: 8))
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel((delta == 1 ? "Increase " : "Decrease ") + unit.rawValue)
    }

    private func select(_ unit: TimeField?) {
        editing = unit
        firstDigit = nil
        focused = true
    }

    private func set(_ unit: TimeField, to number: Int) {
        model.setDuration(unit.replacing(in: model.seconds, with: number))
    }

    private func step(_ unit: TimeField, by delta: Int) {
        guard phase == .ready else { return }
        select(nil)
        model.setDuration(unit.stepping(in: model.seconds, by: delta))
    }

    private func presetLabel(_ minutes: Int) -> String {
        switch minutes {
        case 1: return "1 minute"
        case 60: return "1 hour"
        default: return "\(minutes) minutes"
        }
    }

    private func toggle() {
        select(nil)
        model.toggle()
    }
}

struct SoftButton: ButtonStyle {
    let fill: Color
    let radius: CGFloat
    @State private var hovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .background(fill, in: RoundedRectangle(cornerRadius: radius))
            .background(.tint.opacity(hovering ? 0.12 : 0), in: RoundedRectangle(cornerRadius: radius))
            .brightness(configuration.isPressed ? -0.09 : (hovering ? 0.035 : 0))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .onHover { hovering = $0 }
    }
}
