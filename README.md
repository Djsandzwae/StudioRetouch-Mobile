# StudioRetouch Mobile

A phone-first photo editor project. The repository contains:
- `web-preview/`: installable browser prototype that can be opened on Android and later packaged for iOS.
- `StudioRetouchMobile/`: early native SwiftUI iOS foundation.

## Phone-only development
You can edit the repository from the GitHub mobile website or Android app. The browser prototype is plain HTML/CSS/JavaScript and does not need Xcode to develop.

To preview it, publish the `web-preview` folder with a static hosting service (for example Cloudflare Pages or Netlify) connected to this repository, then open the generated HTTPS URL on your Android phone. Add it to your home screen to use it like an app.

## Current prototype features
- Import a photo from device storage
- Exposure, contrast, saturation and warmth controls
- Before comparison
- Export an edited JPEG
- Phone-friendly dark interface

## Important limitations
This is an early prototype, not a full Photoshop replacement. Layer compositing, masks, healing/clone, curves, project saving and portrait retouching still need implementation. The web prototype is useful for building and testing the editing experience from Android; a distributable native iPhone app will still need an iOS build/signing service and, for installation on a physical iPhone, Apple's signing requirements.

## Native iOS source
The SwiftUI starter remains in `StudioRetouchMobile/`. It requires an iOS build environment to compile.
