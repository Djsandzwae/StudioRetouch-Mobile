import SwiftUI
import PhotosUI

struct EditorView: View {
    @StateObject private var model = EditorViewModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var activePanel = "Light"
    private let accent = Color(red: 0.98, green: 0.42, blue: 0.20)

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(Color.white.opacity(0.08))
            if let image = model.renderedImage {
                Image(uiImage: image).resizable().scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 12).padding(.vertical, 18)
                    .background(Color.black)
            } else {
                emptyCanvas
            }
            Divider().overlay(Color.white.opacity(0.08))
            adjustmentPanel
        }
        .background(Color(red: 0.075, green: 0.08, blue: 0.095))
        .onChange(of: selectedPhoto) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    model.loadImageData(data)
                }
            }
        }
        .alert("StudioRetouch", isPresented: Binding(
            get: { model.errorMessage != nil },
            set: { if !$0 { model.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { model.errorMessage = nil }
        } message: { Text(model.errorMessage ?? "") }
    }

    private var header: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("STUDIO").font(.system(size: 10, weight: .bold, design: .rounded)).tracking(2).foregroundStyle(accent)
                Text("RETOUCH").font(.system(size: 19, weight: .black, design: .rounded)).tracking(1)
            }
            Spacer()
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                Label("Open", systemImage: "plus").font(.system(size: 13, weight: .semibold))
                    .padding(.horizontal, 13).padding(.vertical, 9)
                    .background(Color.white.opacity(0.09), in: Capsule())
            }.tint(.white)
            Button { model.resetAdjustments() } label: {
                Image(systemName: "arrow.counterclockwise").font(.system(size: 15, weight: .semibold))
                    .frame(width: 36, height: 36).background(Color.white.opacity(0.09), in: Circle())
            }.disabled(!model.hasImage)
            Button { model.saveToPhotos() } label: {
                Image(systemName: "square.and.arrow.down").font(.system(size: 15, weight: .bold))
                    .frame(width: 36, height: 36).background(accent, in: Circle())
            }.disabled(!model.hasImage)
        }.padding(.horizontal, 16).padding(.vertical, 12)
    }

    private var emptyCanvas: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.aperture").font(.system(size: 54, weight: .ultraLight)).foregroundStyle(accent)
            Text("Your creative workspace").font(.system(size: 19, weight: .bold))
            Text("Open a photo to start editing").font(.system(size: 13)).foregroundStyle(.white.opacity(0.5))
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                Text("IMPORT PHOTO").font(.system(size: 12, weight: .heavy)).tracking(1)
                    .padding(.horizontal, 22).padding(.vertical, 13).background(accent, in: Capsule())
            }.tint(.white)
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(LinearGradient(colors: [Color(red: 0.11, green: 0.12, blue: 0.15), .black],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    private var adjustmentPanel: some View {
        VStack(spacing: 14) {
            HStack {
                Text("ADJUSTMENTS").font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(.white.opacity(0.45))
                Spacer()
                Text(activePanel.uppercased()).font(.system(size: 10, weight: .bold)).foregroundStyle(accent)
            }
            HStack(spacing: 8) {
                panelButton("Light", icon: "sun.max")
                panelButton("Color", icon: "circle.lefthalf.filled")
                panelButton("Layers", icon: "square.3.layers.3d")
                panelButton("Retouch", icon: "wand.and.stars")
            }
            if activePanel == "Light" {
                sliderRow("Exposure", value: $model.exposure, range: -2...2, valueText: String(format: "%.2f", model.exposure))
                sliderRow("Contrast", value: $model.contrast, range: 0.5...1.8, valueText: String(format: "%.2f", model.contrast))
            } else if activePanel == "Color" {
                sliderRow("Saturation", value: $model.saturation, range: 0...2, valueText: String(format: "%.2f", model.saturation))
                sliderRow("Warmth", value: $model.warmth, range: -50...50, valueText: String(format: "%.0f", model.warmth))
            } else if activePanel == "Retouch" {
                VStack(alignment: .leading, spacing: 12) {
                    Text("AUTOMATIC SKIN SOFTENING").font(.system(size: 10, weight: .bold)).tracking(1.2).foregroundStyle(.white.opacity(0.55))
                    Text("Automatically detects likely skin tones and softens them while protecting other colours as much as possible.")
                        .font(.system(size: 11)).foregroundStyle(.white.opacity(0.55))
                    HStack(spacing: 8) {
                        skinPreset("Small", detail: "Subtle", value: 1)
                        skinPreset("Medium", detail: "Balanced", value: 2)
                        skinPreset("Heavy", detail: "Strong", value: 3)
                    }
                    if model.skinSoftening > 0 {
                        Text("Applied: " + model.skinSofteningName).font(.system(size: 11, weight: .semibold)).foregroundStyle(accent)
                        Button("Turn off skin softening") { model.setSkinSoftening(0) }.font(.system(size: 11, weight: .semibold))
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("Layer stack controls are coming in a future build.")
                    .font(.system(size: 12)).foregroundStyle(.white.opacity(0.55))
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            }
        }.padding(16).background(Color(red: 0.10, green: 0.105, blue: 0.125))
    }

    private func skinPreset(_ title: String, detail: String, value: Int) -> some View {
        Button { model.setSkinSoftening(value) } label: {
            VStack(spacing: 5) {
                Text(title).font(.system(size: 12, weight: .bold))
                Text(detail).font(.system(size: 9)).foregroundStyle(.white.opacity(0.55))
            }
            .frame(maxWidth: .infinity).padding(.vertical, 12)
            .background(model.skinSoftening == value ? accent.opacity(0.22) : Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(model.skinSoftening == value ? accent : Color.white.opacity(0.08)))
        }.buttonStyle(.plain).disabled(!model.hasImage)
    }

    private func panelButton(_ title: String, icon: String) -> some View {
        Button { activePanel = title } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 15))
                Text(title).font(.system(size: 10, weight: .semibold))
            }.foregroundStyle(activePanel == title ? accent : .white.opacity(0.55))
                .frame(maxWidth: .infinity).padding(.vertical, 9)
                .background(activePanel == title ? accent.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 10))
        }.buttonStyle(.plain)
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, valueText: String) -> some View {
        HStack(spacing: 10) {
            Text(title).font(.system(size: 12, weight: .medium)).frame(width: 75, alignment: .leading)
            Slider(value: value, in: range) { _ in model.render() }.tint(accent)
            Text(valueText).font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55)).frame(width: 42, alignment: .trailing)
        }.disabled(!model.hasImage)
    }
}
