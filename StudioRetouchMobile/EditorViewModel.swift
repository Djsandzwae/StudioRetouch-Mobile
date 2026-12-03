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
    @Published var skinSoftening: Int = 0
    @Published var errorMessage: String?

    var skinSofteningName: String {
        switch skinSoftening {
        case 1: return "Small"
        case 2: return "Medium"
        case 3: return "Heavy"
        default: return "Off"
        }
    }

    private lazy var skinMaskKernel: CIColorKernel? = CIColorKernel(source:
        "kernel vec4 skinMask(__sample p) { float r=p.r*255.0; float g=p.g*255.0; float b=p.b*255.0; float cb=128.0-0.168736*r-0.331264*g+0.5*b; float cr=128.0+0.5*r-0.418688*g-0.081312*b; float m=smoothstep(68.0,82.0,cb)*(1.0-smoothstep(128.0,142.0,cb)); m*=smoothstep(122.0,136.0,cr)*(1.0-smoothstep(178.0,192.0,cr)); m*=smoothstep(0.0,18.0,r-g+8.0)*smoothstep(0.0,12.0,r-b+6.0); return vec4(m,m,m,1.0); }"
    )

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
        skinSoftening = 0
        render()
    }

    func setSkinSoftening(_ level: Int) {
        skinSoftening = min(3, max(0, level))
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

        if skinSoftening > 0, let maskKernel = skinMaskKernel {
            let radius: CGFloat = skinSoftening == 1 ? 1.4 : (skinSoftening == 2 ? 3.0 : 5.5)
            let blurred = output.clampedToExtent()
                .applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: radius])
                .cropped(to: output.extent)
            if let mask = maskKernel.apply(extent: output.extent, arguments: [output]) {
                let blend = CIFilter.blendWithMask()
                blend.inputImage = blurred
                blend.backgroundImage = output
                blend.maskImage = mask
                if let result = blend.outputImage { output = result }
            }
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
