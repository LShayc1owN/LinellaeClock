import SwiftUI

@main
struct LinellaeClockApp: App {
    var body: some Scene {
        WindowGroup { PaletteStudio() }
    }
}

private struct PaletteStudio: View {
    @State private var settings = ClockSettings(
        seed: UserDefaults.standard.string(forKey: "monetSeed").flatMap(MonetSeed.init(hex:)) ?? .standard
    )
    @State private var showingHelp = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let colors = settings.colors(dark: scheme == .dark)
        GeometryReader { proxy in
            let side = min(300, proxy.size.width * 0.7, proxy.size.height * 0.31)
            VStack(spacing: 0) {
                VStack(spacing: 14) {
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
                    PreviewTile(settings: settings, colors: colors)
                        .frame(width: side, height: side)
                }
                .padding(.horizontal, 26)
                .padding(.top, 12)
                .padding(.bottom, 20)
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Dial").font(.headline)
                            Spacer()
                            Toggle("Outline dial", isOn: $settings.outline)
                                .fixedSize()
                                .font(.subheadline)
                                .accessibilityIdentifier("outline")
                        }
                        Picker("Dial", selection: $settings.dial) {
                            ForEach(DialStyle.allCases) { dial in
                                Text(dial.title).tag(dial)
                            }
                        }
                        .pickerStyle(.segmented)
                        .accessibilityIdentifier("dial")
                        DialPicker("Hands", selection: $settings.handStyle, options: HandStyle.allCases) {
                            $0.title
                        }
                        .accessibilityIdentifier("handStyle")
                        Divider().padding(.vertical, 3)
                        HStack {
                            Text("Color").font(.headline)
                            Spacer()
                            Text(settings.palette.title)
                                .accessibilityIdentifier("preview.palette")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            if settings.palette == .monet {
                                CopySeedButton(seed: settings.seed)
                            }
                        }
                        Swatches(selection: $settings.palette, seed: settings.seed)
                        MonetControls(settings: $settings)
                        Divider().padding(.vertical, 3)
                        VStack(alignment: .leading, spacing: 16) {
                            DialPicker("Finish", selection: $settings.finish, options: DialFinish.allCases) {
                                $0.title
                            }
                            .accessibilityIdentifier("finish")
                            DialPicker("Hand motion", selection: $settings.motion, options: HandMotion.allCases) {
                                $0.title
                            }
                            .accessibilityIdentifier("motion")
                            if settings.dial == .scallop {
                                DialPicker("Hands and date", selection: $settings.position, options: DialPosition.allCases) {
                                    $0.title
                                }
                                .accessibilityIdentifier("position")
                            }
                        }
                        Text(settings.palette == .monet
                             ? LocalizedStringResource("Copy the hex color, then choose Monet in Edit Widget and paste it into Monet hex color.")
                             : LocalizedStringResource("To match this preview, touch and hold the widget on your Home Screen and choose Edit Widget."))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .lineSpacing(2)
                    }
                    .padding(.horizontal, 26)
                    .padding(.vertical, 8)
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(maxWidth: 510)
            .frame(maxWidth: .infinity)
        }
        .background {
            ZStack {
                Color(uiColor: .systemBackground)
                LinearGradient(colors: [colors.face.opacity(0.34), colors.face.opacity(0.07)],
                               startPoint: .top, endPoint: .bottom)
            }.ignoresSafeArea()
        }
        .tint(colors.hour)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: settings.palette)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: settings.position)
        .onChange(of: settings.seed) {
            UserDefaults.standard.set(settings.seed.hex, forKey: "monetSeed")
        }
        .sheet(isPresented: $showingHelp) {
            HelpSheet().presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .tint(colors.hour)
        }
        .onOpenURL { url in
            guard var incoming = ClockSettings(url: url) else { return }
            if incoming.palette != .monet { incoming.seed = settings.seed }
            showingHelp = false
            settings = incoming
        }
    }
}

private struct DialPicker<Option: Identifiable & Hashable>: View {
    let label: LocalizedStringResource
    @Binding var selection: Option
    let options: [Option]
    let title: (Option) -> LocalizedStringResource

    init(_ label: LocalizedStringResource, selection: Binding<Option>, options: [Option],
         title: @escaping (Option) -> LocalizedStringResource) {
        self.label = label
        _selection = selection
        self.options = options
        self.title = title
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label).font(.headline)
            Picker(selection: $selection) {
                ForEach(options) { option in
                    Text(title(option)).tag(option)
                }
            } label: {
                Text(label)
            }
            .pickerStyle(.segmented)
        }
    }
}

private struct Swatches: View {
    @Binding var selection: Palette
    let seed: MonetSeed

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Palette.allCases) { palette in
                if palette != .peach { Spacer(minLength: 3) }
                let colors = ClockSettings(palette: palette, seed: seed).colors(dark: false)
                let selected = palette == selection
                Button {
                    selection = palette
                } label: {
                    ZStack {
                        Circle().fill(colors.face)
                        Circle().fill(colors.minute)
                            .mask { Rectangle().offset(y: 11).rotationEffect(.degrees(-38)) }
                        if palette == .monet {
                            Circle().strokeBorder(
                                AngularGradient(colors: [.pink, .orange, .yellow, .green, .cyan, .blue, .purple, .pink],
                                                center: .center), lineWidth: 3
                            )
                        }
                        if selected {
                            Circle().strokeBorder(colors.hour, lineWidth: 2.5)
                            Image(systemName: "checkmark")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(colors.ink)
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 50)
                    .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(palette.title))
                .accessibilityIdentifier("palette.\(palette.rawValue)")
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .frame(height: 50)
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
                    Label("Touch and hold your clock and choose Edit Widget to change the dial, outline, colors and hand motion.", systemImage: "paintpalette")
                    Label("Copy the hex color, then choose Monet in Edit Widget and paste it into Monet hex color.", systemImage: "eyedropper")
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
