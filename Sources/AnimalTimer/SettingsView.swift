import SwiftUI
import TimerCore

struct SettingsView: View {
    @ObservedObject var model: TimerModel
    let close: () -> Void

    private enum Tab: String, CaseIterable {
        case animals = "Animals"
        case themes = "Themes"
    }
    @State private var tab: Tab = .animals
    private var palette: Palette { model.theme.palette }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                ForEach(Tab.allCases, id: \.self) { item in
                    let selected = item == tab
                    Button { tab = item } label: {
                        Label(item.rawValue, systemImage: item == .animals ? "pawprint.fill" : "paintpalette.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(selected ? palette.accent : palette.secondary)
                            .padding(.horizontal, 10)
                            .frame(height: 29)
                    }
                    .buttonStyle(SoftButton(fill: selected ? palette.selected : .clear, radius: 8))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
                Spacer()
                Button(action: close) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palette.secondary)
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(SoftButton(fill: .clear, radius: 8))
                .accessibilityLabel("Close timer")
                .help("Close timer")
            }
            Spacer()
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                switch tab {
                case .animals:
                    ForEach(Animal.allCases, id: \.self) { animal in
                        animalButton(animal)
                    }
                case .themes:
                    ForEach(Theme.allCases, id: \.self) { theme in
                        themeButton(theme)
                    }
                }
            }
            Spacer()
            HStack {
                Button { NSApp.terminate(nil) } label: {
                    Label("Close Timer", systemImage: "power")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(palette.secondary)
                        .padding(.horizontal, 7)
                        .frame(height: 30)
                }
                .buttonStyle(SoftButton(fill: .clear, radius: 8))
                Spacer()
                Button { model.showingSettings = false } label: {
                    Text("Done").font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palette.buttonText)
                        .frame(width: 76, height: 31)
                }
                .buttonStyle(SoftButton(fill: palette.button, radius: 8))
            }
        }
    }

    private func themeButton(_ theme: Theme) -> some View {
        let selected = theme == model.theme
        let sample = theme.palette
        return Button { model.theme = theme } label: {
            VStack(alignment: .leading, spacing: 11) {
                HStack {
                    Text(theme.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(sample.text)
                    Spacer()
                    if selected {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(sample.accent)
                    }
                }
                HStack(spacing: 5) {
                    Circle().fill(sample.text)
                    Circle().fill(sample.secondary)
                    Circle().fill(sample.accent)
                    Circle().fill(sample.button)
                }
                .frame(height: 17)
                .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .frame(height: 74)
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(selected ? palette.accent : palette.border, lineWidth: selected ? 1.5 : 1)
            }
        }
        .buttonStyle(SoftButton(fill: sample.background, radius: 10))
        .accessibilityLabel(theme.name)
        .accessibilityAddTraits(selected ? .isSelected : [])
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
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(selected ? palette.accent : palette.text)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 74)
            .overlay(alignment: .topTrailing) {
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(palette.accent)
                        .padding(7)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(selected ? palette.accent : .clear, lineWidth: 1.5)
            }
        }
        .buttonStyle(SoftButton(fill: selected ? palette.selected : palette.surface, radius: 10))
        .accessibilityLabel(animal.name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
