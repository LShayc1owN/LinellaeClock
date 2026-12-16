import PhotosUI
import SwiftUI

struct MonetControls: View {
    @Binding var settings: ClockSettings
    @State private var photo: PhotosPickerItem?
    @State private var failed = false
    @Environment(\.self) private var environment

    private var color: Binding<Color> {
        Binding {
            Color(rgb: Int(settings.seed.rgb))
        } set: { color in
            let resolved = color.resolve(in: environment)
            func byte(_ component: Float) -> UInt32 {
                UInt32((min(1, max(0, component)) * 255).rounded())
            }
            let rgb = byte(resolved.red) << 16 | byte(resolved.green) << 8 | byte(resolved.blue)
            apply(MonetSeed(rgb: rgb))
        }
    }

    var body: some View {
        let isLoading = photo != nil
        HStack(spacing: 12) {
            ColorPicker("Custom color", selection: color, supportsOpacity: false)
                .accessibilityIdentifier("monet.color")
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(.tint.opacity(0.09), in: .rect(cornerRadius: 14))
            PhotosPicker(selection: $photo, matching: .images) {
                Group {
                    if !isLoading {
                        Label("From photo", systemImage: "photo")
                    } else {
                        ProgressView()
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(.tint.opacity(0.09), in: .rect(cornerRadius: 14))
            }
            .accessibilityIdentifier("monet.photo")
        }
        .foregroundStyle(.tint)
        .font(.subheadline.weight(.semibold))
        .task(id: photo) {
            guard let photo else { return }
            do {
                guard let data = try await photo.loadTransferable(type: Data.self) else {
                    throw PhotoSeed.Error.unreadable
                }
                try Task.checkCancellation()
                let seed = try await PhotoSeed.extract(from: data)
                try Task.checkCancellation()
                apply(seed)
            } catch {
                guard !Task.isCancelled else { return }
                self.photo = nil
                failed = true
            }
        }
        .onChange(of: settings.palette) { photo = nil }
        .alert("Couldn’t get a color from this photo. Try another photo.", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func apply(_ seed: MonetSeed) {
        photo = nil
        settings.seed = seed
        settings.palette = .monet
    }
}

struct CopySeedButton: View {
    let seed: MonetSeed
    @State private var copied = false

    var body: some View {
        Button {
            UIPasteboard.general.string = seed.hex
            copied = true
        } label: {
            HStack(spacing: 5) {
                Text(verbatim: "#" + seed.hex).monospaced()
                Image(systemName: copied ? "checkmark" : "doc.on.doc")
            }
            .font(.subheadline.weight(.medium))
        }
        .accessibilityIdentifier("monet.copy")
        .accessibilityLabel("Copy hex color")
        .accessibilityValue(Text(verbatim: seed.hex))
        .sensoryFeedback(.success, trigger: copied) { _, newValue in newValue }
        .onChange(of: seed) { copied = false }
        .task(id: copied) {
            guard copied else { return }
            try? await Task.sleep(for: .seconds(1.5))
            if !Task.isCancelled { copied = false }
        }
    }
}
