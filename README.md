# Meridian 3D — iOS 16

SwiftUI + SceneKit learning app built with GitHub Actions on macOS 15. Bundle ID: `com.andgye.meridian3d`.

## Two display modes
- **经络穴位 (Meridian)**: holographic blue body silhouette with glowing meridian paths, organ silhouettes, and tappable acupoint markers; includes searchable acupoint knowledge cards with location, traditional use, classical text (where verified), modern note, caution, and bibliographic source.
- **人体骨骼 (Skeleton)**: the same holographic body with a detailed procedural skeleton — skull and jaw, segmented spine (7 cervical / 12 thoracic / 5 lumbar + sacrum), 12 pairs of ribs, sternum, clavicles, scapulae, pelvis, upper/lower limb bones, hand/foot bones, and highlighted joints.

Camera presets: front / back / left / right. Independent layer toggles: body, bones, organs, meridians, acupoint markers.

## Acupoint dataset
36 common acupoints, version `v0.2 · 2026-12-25`. Each entry carries `source`, `classicalText` (only where directly quoted from cited literature), and `modernNote`, keeping classical wording separate from modern explanation. 3D coordinates are schematic and **not** anthropometrically calibrated.

## Accuracy and scope
This is an educational prototype, **not** a clinically validated anatomical atlas. The 3D body, skeletal structures, organs, meridian paths, and point coordinates are procedural illustrative geometry. The text is not a substitute for source-critical review of authoritative standards. It must not be used to diagnose, treat, needle, or prescribe moxibustion.

## Before calling this a production release
1. Integrate properly licensed, anatomically validated 3D assets with source attribution and redistribution rights.
2. Replace illustrative point positions with a cited, expert-reviewed dataset and verify front/back views and body proportions.
3. Complete the twelve regular channels, eight extraordinary vessels, and extra points with provenance and clear separation of classical text, modern interpretation, and attributed viewpoints.
4. Add the requested pain-region learning index with explicit non-diagnostic boundaries.
5. Test on supported iOS devices and verify TrollStore installation on the target device.

## Build
Push to `main` or manually run the iOS Cloud Build workflow. Two macOS runner pools (`macos-15`, `macos-15-intel`) build in parallel without cancelling queued runs; download any `Meridian3D-unsigned-IPA-*` artifact. The IPA is uploaded right after structure/metadata verification and before the simulator smoke test, so a simulator failure will not block IPA delivery. The artifact is unsigned; installation depends on device and TrollStore compatibility.
