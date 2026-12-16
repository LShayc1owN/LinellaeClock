import SwiftUI

@main
struct LinellaeClockApp: App {
    var body: some Scene {
        WindowGroup { PaletteStudio() }
    }
}

private struct PaletteStudio: View {
    @State private var settings = ClockSettings()
    @State private var showingHelp = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var colors: DialColors { settings.palette.colors(dark: scheme == .dark) }

    var body: some View {
        GeometryReader { proxy in
            let side = min(380, proxy.size.width * 0.81, max(240, proxy.size.height * 0.445))
            ScrollView {
                VStack(spacing: 0) {
                    HStack {
                        Text("LinellaeClock")
                            .font(.system(.largeTitle, design: .rounded, weight: .bold))
                            .tracking(-1.2)
                            .minimumScaleFactor(0.7)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button("Add a widget", systemImage: "questionmark.circle") {
                            showingHelp = true
                        }
                        .labelStyle(.iconOnly)
                        .font(.title2)
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityIdentifier("guide")
                    }
                    Spacer(minLength: 24)
                    PreviewTile(settings: settings)
                        .frame(width: side, height: side)
                    Spacer(minLength: 40)
                    VStack(alignment: .leading, spacing: 19) {
                        HStack {
                            Text("Color").font(.headline)
                            Spacer()
                            Text(settings.palette.title)
                                .accessibilityIdentifier("preview.palette")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                        Swatches(selection: $settings.palette)
                        Divider().padding(.vertical, 3)
                        Text("Finish").font(.headline)
                        Picker("Finish", selection: $settings.finish) {
                            ForEach(DialFinish.allCases) { finish in
                                Text(finish.title).tag(finish)
                            }
                        }
                        .pickerStyle(.segmented)
                        .accessibilityIdentifier("finish")
                        Text("To match this preview, touch and hold the widget on your Home Screen and choose Edit Widget.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .lineSpacing(2)
                    }
                }
                .padding(.horizontal, 26)
                .padding(.top, 16)
                .padding(.bottom, 24)
                .frame(maxWidth: 510, minHeight: proxy.size.height)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            ZStack {
                Color(uiColor: .systemBackground)
                LinearGradient(colors: [colors.face.opacity(0.34), colors.face.opacity(0.07)],
                               startPoint: .top, endPoint: .bottom)
            }.ignoresSafeArea()
        }
        .tint(colors.hour)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: settings)
        .sheet(isPresented: $showingHelp) {
            HelpSheet().presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .tint(colors.hour)
        }
        .onOpenURL { url in
            guard let incoming = ClockSettings(url: url) else { return }
            showingHelp = false
            settings = incoming
        }
    }
}

private struct Swatches: View {
    @Binding var selection: Palette

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Palette.allCases) { palette in
                if palette != .peach { Spacer(minLength: 3) }
                let colors = palette.colors(dark: false)
                let selected = palette == selection
                Button {
                    selection = palette
                } label: {
                    ZStack {
                        Circle().fill(colors.face)
                        Circle().fill(colors.minute)
                            .mask { Rectangle().offset(y: 11).rotationEffect(.degrees(-38)) }
                        if selected {
                            Circle().strokeBorder(colors.hour, lineWidth: 2.5)
                            Image(systemName: "checkmark")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(colors.ink)
                        }
                    }
                    .frame(minWidth: 42, maxWidth: 54)
                    .aspectRatio(1, contentMode: .fit)
                    .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(palette.title))
                .accessibilityIdentifier("palette.\(palette.rawValue)")
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .frame(height: 54)
        .sensoryFeedback(.selection, trigger: selection)
    }
}

private struct HelpSheet: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Label("Touch and hold an empty area on your Home Screen. Tap Edit, then Add Widget.", systemImage: "hand.tap")
                    Label("Search for LinellaeClock and add the small clock.", systemImage: "plus.square.dashed")
                    Label("Touch and hold your clock and choose Edit Widget to set its color and finish.", systemImage: "paintpalette")
                }
                .labelStyle(.titleAndIcon)
                .symbolRenderingMode(.hierarchical)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
            }
            .navigationTitle("Add a widget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
