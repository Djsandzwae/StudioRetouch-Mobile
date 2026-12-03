# StudioRetouch Mobile

A phone-first photo editor project.

## Android development
You can work on this repository from your Android phone using the GitHub website or app. The `web-preview` folder contains a browser-based prototype that does not require Xcode.

## Preview
Publish the `web-preview` folder with a static hosting service such as GitHub Pages, Cloudflare Pages or Netlify, then open the generated HTTPS URL on your phone. Add it to your home screen for an app-like experience.

## Current prototype
- Import an image from your phone
- Exposure, contrast, saturation and warmth controls
- Before/after comparison
- Export an edited JPEG
- Responsive dark interface

## Native iOS foundation
The `StudioRetouchMobile/` folder contains early SwiftUI source. Compiling and signing a native iPhone app still requires an iOS build environment and Apple signing credentials.

## Roadmap
Layers and blend modes, masks, healing/clone, curves, natural skin retouching, background tools, project saving and undo/redo.
