import Foundation
import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins
import Photos
import UIKit

@MainActor
final class EditorViewModel: ObservableObject {
    @Published var originalImage: UIImage?
    @Published var renderedImage: UIImage?
    @Published var exposure: Double = 0
    @Published var contrast: Double = 1
    @Published var saturation: Double = 1
    @Published var warmth: Double = 0
    @Published var errorMessage: String?

    private let context = CIContext()
    private var sourceImage: CIImage?

    var hasImage: Bool { originalImage != nil }

    func loadImageData(_ data: Data) {
        guard let image = UIImage(data: data), let ciImage = CIImage(data: data) else {
            errorMessage = "This image could not be opened."
            return
        }
        originalImage = image
        sourceImage = ciImage
        resetAdjustments()
    }

    func resetAdjustments() {
        exposure = 0
        contrast = 1
        saturation = 1
        warmth = 0
        render()
    }

    func render() {
        guard let sourceImage else { return }
        var output = sourceImage

        let controls = CIFilter.colorControls()
        controls.inputImage = output
        controls.saturation = Float(saturation)
        controls.contrast = Float(contrast)
        controls.brightness = 0
        if let result = controls.outputImage { output = result }

        let ev = CIFilter.exposureAdjust()
        ev.inputImage = output
        ev.ev = Float(exposure)
        if let result = ev.outputImage { output = result }

        if warmth != 0 {
            let temp = CIFilter.temperatureAndTint()
            temp.inputImage = output
            temp.neutral = CIVector(x: 6500, y: 0)
            temp.targetNeutral = CIVector(x: 6500 + warmth * 22, y: 0)
            if let result = temp.outputImage { output = result }
        }

        guard let cgImage = context.createCGImage(output, from: sourceImage.extent) else { return }
        renderedImage = UIImage(cgImage: cgImage, scale: originalImage?.scale ?? 1, orientation: originalImage?.imageOrientation ?? .up)
    }

    func saveToPhotos() {
        guard let image = renderedImage else { return }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { [weak self] status in
            guard status == .authorized || status == .limited else {
                Task { @MainActor in self?.errorMessage = "Allow StudioRetouch to add edited photos in iPhone Settings." }
                return
            }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, error in
                Task { @MainActor in
                    if !success { self?.errorMessage = error?.localizedDescription ?? "Could not save the photo." }
                }
            }
        }
    }
}
