# Meridian 3D — iOS 16

SwiftUI + SceneKit learning app built with GitHub Actions on macOS 15. Bundle ID: `com.andgye.meridian3d`.

## Current prototype features
- Interactive SceneKit human-shaped visualization with orbit/zoom controls.
- Independent visibility toggles for holographic body silhouette, schematic bones, schematic organs, and meridian paths/acupoint markers.
- Searchable sample acupoint cards with code, meridian association, traditional location description, traditional-use context, and safety notes.
- Tap visible 3D markers to select an acupoint.
- Chinese-language safety and scope disclosures.

## Accuracy and scope
This is an educational prototype, **not** a clinically validated anatomical atlas. The 3D body, skeletal structures, organs, meridian paths, and point coordinates are procedural illustrative geometry. The sample text is not a substitute for source-critical review of authoritative standards. It must not be used to diagnose, treat, needle, or prescribe moxibustion.

## Before calling this a production release
1. Integrate properly licensed, anatomically validated 3D assets with source attribution and redistribution rights.
2. Replace illustrative point positions with a cited, expert-reviewed dataset and verify front/back views and body proportions.
3. Complete the twelve regular channels, eight extraordinary vessels, and extra points with provenance and clear separation of classical text, modern interpretation, and attributed viewpoints.
4. Add the requested pain-region learning index with explicit non-diagnostic boundaries.
5. Test on supported iOS devices and verify TrollStore installation on the target device.

## Build
Push to `main` or manually run the iOS Cloud Build workflow. Download the `Meridian3D-unsigned-IPA` artifact from the successful run. The artifact is unsigned; installation depends on device and TrollStore compatibility.
