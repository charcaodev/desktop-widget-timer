import SwiftUI
import TimerCore

struct TimerView: View {
    @ObservedObject var model: TimerModel
    let close: () -> Void

    private enum Unit: String { case minutes, seconds }
    @State private var editing: Unit?
    @State private var firstDigit: Int?
    @FocusState private var focused: Bool

    private let blue = Color(red: 0.18, green: 0.53, blue: 1)
    private let accent = Color(red: 0.42, green: 0.72, blue: 1)
    private let buttonFace = Color.white.opacity(0.085)
    private var phase: Countdown.Phase { model.countdown.phase }

    private var title: String {
        switch phase {
        case .ready, .running: return "Timer"
        case .paused: return "Paused"
        case .finished: return "Time’s up!"
        }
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
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "timer").foregroundStyle(accent)
                Text(title).font(.system(size: 15, weight: .semibold, design: .rounded))
                Spacer()
                symbol(model.sound ? "speaker.wave.2.fill" : "speaker.slash.fill",
                       model.sound ? "Mute chime" : "Enable chime") { model.sound.toggle() }
                symbol("xmark", "Close timer", action: close)
            }
            .frame(height: 26)

            if phase == .ready {
                Spacer()
                HStack(spacing: 1) {
                    component(.minutes)
                    Text(":").foregroundStyle(.white.opacity(0.52)).offset(y: -4)
                    component(.seconds)
                }
                .font(.system(size: 54, weight: .medium, design: .rounded).monospacedDigit())
                Spacer()
                HStack(spacing: 6) {
                    ForEach([1, 5, 10, 15, 25], id: \.self) { minutes in
                        let selected = model.countdown.duration == minutes * 60
                        Button {
                            select(nil)
                            model.setDuration(minutes * 60)
                        } label: {
                            Text("\(minutes)m")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(selected ? accent : .white.opacity(0.84))
                                .frame(maxWidth: .infinity)
                                .frame(height: 28)
                        }
                        .buttonStyle(SoftButton(fill: selected ? blue.opacity(0.23) : buttonFace, radius: 9))
                        .accessibilityLabel(minutes == 1 ? "1 minute" : "\(minutes) minutes")
                    }
                }
                .padding(.bottom, 16)
            } else {
                Spacer()
                Text(String(format: "%02d:%02d", model.seconds / 60, model.seconds % 60))
                    .font(.system(size: 65, weight: .medium, design: .rounded).monospacedDigit())
                    .foregroundStyle(phase == .finished ? accent : .white)
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
                GeometryReader { bounds in
                    let progress = Double(model.seconds) / Double(max(1, model.countdown.duration))
                    Capsule().fill(.white.opacity(0.12))
                    Capsule().fill(blue)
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
                .buttonStyle(SoftButton(fill: buttonFace, radius: 13))
                .accessibilityLabel("Reset")
                .help(phase == .ready ? "Reset to 25 minutes" : "Reset timer")
                Button(action: toggle) {
                    HStack(spacing: 8) {
                        Image(systemName: model.countdown.isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 13))
                        Text(action).font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                }
                .buttonStyle(SoftButton(fill: blue, radius: 13))
                .disabled(model.countdown.duration == 0)
                .opacity(model.countdown.duration == 0 ? 0.45 : 1)
            }
        }
        .padding(16)
        .frame(width: Placement.panelSize.width, height: Placement.panelSize.height)
        .foregroundStyle(.white)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(red: 0.065, green: 0.069, blue: 0.085))
                .strokeBorder(.white.opacity(0.17), lineWidth: 1)
        }
        .focusable()
        .focusEffectDisabled()
        .focused($focused)
        .onAppear { focused = true }
        .onKeyPress(.return) { toggle(); return .handled }
        .onKeyPress(.space) { toggle(); return .handled }
        .onKeyPress(.leftArrow) { select(.minutes); return .handled }
        .onKeyPress(.rightArrow) { select(.seconds); return .handled }
        .onKeyPress(.upArrow) { step(editing ?? .minutes, by: 1); return .handled }
        .onKeyPress(.downArrow) { step(editing ?? .minutes, by: -1); return .handled }
        .onKeyPress(.delete) { set(editing ?? .minutes, to: 0); firstDigit = nil; return .handled }
        .onKeyPress(characters: .decimalDigits) { key in
            guard phase == .ready, let digit = Int(key.characters) else { return .ignored }
            let unit = editing ?? .minutes
            if let firstDigit {
                set(unit, to: firstDigit * 10 + digit)
                select(unit == .minutes ? .seconds : nil)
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
                .foregroundStyle(.white.opacity(0.8))
                .frame(width: 26, height: 26)
        }
        .buttonStyle(SoftButton(fill: .clear, radius: 8))
        .help(label)
        .accessibilityLabel(label)
    }

    private func component(_ unit: Unit) -> some View {
        let number = unit == .minutes ? model.seconds / 60 : model.seconds % 60
        return VStack(spacing: 0) {
            arrow(unit, 1)
            Button { select(unit) } label: {
                Text(String(format: "%02d", number))
                    .frame(width: 82, height: 58)
                    .foregroundStyle(editing == unit ? accent : .white)
            }
            .buttonStyle(SoftButton(fill: editing == unit ? blue.opacity(0.13) : .clear, radius: 12))
            .accessibilityLabel("Edit \(unit.rawValue)")
            .accessibilityValue(String(number))
            .help("Click to type \(unit.rawValue)")
            arrow(unit, -1)
        }
    }

    private func arrow(_ unit: Unit, _ delta: Int) -> some View {
        Button { step(unit, by: delta) } label: {
            Image(systemName: delta == 1 ? "chevron.up" : "chevron.down")
                .font(.system(size: 13, weight: .bold))
                .frame(width: 54, height: 22)
                .foregroundStyle(.white.opacity(0.6))
        }
        .buttonStyle(SoftButton(fill: .clear, radius: 8))
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel((delta == 1 ? "Increase " : "Decrease ") + unit.rawValue)
    }

    private func select(_ unit: Unit?) {
        editing = unit
        firstDigit = nil
        focused = true
    }

    private func set(_ unit: Unit, to number: Int) {
        let m = model.seconds / 60, s = model.seconds % 60
        model.setDuration(unit == .minutes ? min(99, number) * 60 + s : m * 60 + min(59, number))
    }

    private func step(_ unit: Unit, by delta: Int) {
        guard phase == .ready else { return }
        select(nil)
        let modulus = unit == .minutes ? 100 : 60
        let number = unit == .minutes ? model.seconds / 60 : model.seconds % 60
        set(unit, to: (number + delta + modulus) % modulus)
    }

    private func toggle() {
        select(nil)
        model.toggle()
    }
}

private struct SoftButton: ButtonStyle {
    let fill: Color
    let radius: CGFloat
    @State private var hovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .background(fill, in: RoundedRectangle(cornerRadius: radius))
            .background(.white.opacity(hovering ? 0.1 : 0), in: RoundedRectangle(cornerRadius: radius))
            .brightness(configuration.isPressed ? -0.1 : (hovering ? 0.05 : 0))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .onHover { hovering = $0 }
    }
}
