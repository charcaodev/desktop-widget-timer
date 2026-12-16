import SwiftUI
import TimerCore

struct TimerView: View {
    @ObservedObject var model: TimerModel
    let close: () -> Void

    @State private var editing: TimeField?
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
        Group {
            if model.showingSettings {
                settings
            } else {
                timer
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
    }

    private var timer: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "timer").foregroundStyle(accent)
                Text(title).font(.system(size: 15, weight: .semibold, design: .rounded))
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
                            Text(":").foregroundStyle(.white.opacity(0.52)).offset(y: -3)
                        }
                        component(field)
                    }
                }
                .font(.system(size: 46, weight: .medium, design: .rounded).monospacedDigit())
                Spacer()
                HStack(spacing: 6) {
                    ForEach([1, 5, 10, 15, 25, 60], id: \.self) { minutes in
                        let selected = model.countdown.duration == minutes * 60
                        Button {
                            select(nil)
                            model.setDuration(minutes * 60)
                        } label: {
                            Text(minutes == 60 ? "1h" : "\(minutes)m")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(selected ? accent : .white.opacity(0.84))
                                .frame(maxWidth: .infinity)
                                .frame(height: 28)
                        }
                        .buttonStyle(SoftButton(fill: selected ? blue.opacity(0.23) : buttonFace, radius: 9))
                        .accessibilityLabel(presetLabel(minutes))
                    }
                }
                .padding(.bottom, 16)
            } else {
                Spacer()
                Text(TimeField.clock(model.seconds))
                    .font(.system(size: 54, weight: .medium, design: .rounded).monospacedDigit())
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

    private var settings: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "gearshape.fill").foregroundStyle(accent)
                Text("Settings").font(.system(size: 15, weight: .semibold, design: .rounded))
                Spacer()
                symbol("xmark", "Close timer", action: close)
            }
            .frame(height: 26)
            Spacer()
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(Animal.allCases, id: \.self) { animal in
                    animalButton(animal)
                }
            }
            Spacer()
            HStack {
                Button { NSApp.terminate(nil) } label: {
                    Label("Quit Cat Timer", systemImage: "power")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                        .padding(.horizontal, 7)
                        .frame(height: 30)
                }
                .buttonStyle(SoftButton(fill: .clear, radius: 9))
                Spacer()
                Button { model.showingSettings = false } label: {
                    Text("Done").font(.system(size: 13, weight: .bold, design: .rounded))
                        .frame(width: 76, height: 31)
                }
                .buttonStyle(SoftButton(fill: blue, radius: 10))
            }
        }
    }

    private func animalButton(_ animal: Animal) -> some View {
        let selected = animal == model.animal
        return Button { model.animal = animal } label: {
            VStack(spacing: 2) {
                Canvas { context, size in
                    context.withCGContext { c in
                        c.scaleBy(x: size.width / Placement.animalSize.width,
                                  y: size.height / Placement.animalSize.height)
                        AnimalArt.draw(in: c, animal: animal)
                    }
                }
                .frame(width: 52, height: 46)
                Text(animal.name)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(selected ? accent : .white.opacity(0.84))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 74)
            .overlay(alignment: .topTrailing) {
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(accent)
                        .padding(7)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 13)
                    .strokeBorder(selected ? blue : .clear, lineWidth: 1.5)
            }
        }
        .buttonStyle(SoftButton(fill: selected ? blue.opacity(0.18) : buttonFace, radius: 13))
        .accessibilityLabel(animal.name)
        .accessibilityAddTraits(selected ? .isSelected : [])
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

    private func component(_ unit: TimeField) -> some View {
        let number = unit.value(in: model.seconds)
        return VStack(spacing: 0) {
            arrow(unit, 1)
            Button { select(unit) } label: {
                Text(String(format: "%02d", number))
                    .frame(width: 69, height: 55)
                    .foregroundStyle(editing == unit ? accent : .white)
            }
            .buttonStyle(SoftButton(fill: editing == unit ? blue.opacity(0.13) : .clear, radius: 12))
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
                .foregroundStyle(.white.opacity(0.6))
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
