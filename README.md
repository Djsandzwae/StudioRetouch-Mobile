# StudioRetouch Mobile

A native iPhone photo editor built with SwiftUI and Core Image.

## First MVP
- Import a photo with Apple's privacy-friendly Photos picker
- Live adjustments: exposure, contrast, saturation and warmth
- Reset adjustments and save the edited result to Photos
- Dark, compact editing workspace designed for iPhone

## Requirements
- macOS with Xcode 15 or later
- iOS 17 deployment target
- XcodeGen

## Build
1. Install XcodeGen: `brew install xcodegen`
2. Run `xcodegen generate` from this folder.
3. Open `StudioRetouchMobile.xcodeproj` in Xcode.
4. Select an iPhone simulator or connected iPhone and Run.

## Roadmap
This is the first app foundation, not a full Photoshop replacement yet. Layer compositing, masks, healing/clone tools, curves, project documents and advanced portrait retouching are planned next.

## Architecture
SwiftUI interface, PhotosUI import, Core Image rendering, and UIKit photo-library export.
