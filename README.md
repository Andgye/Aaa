# Meridian 3D — iOS 16

SwiftUI + SceneKit learning app built with GitHub Actions on macOS 15. Bundle ID: `com.andgye.meridian3d`.

## Four display modes
- **全息模式 (Holo)**: holographic blue grid body silhouette with glowing, colour-coded meridian paths, organ silhouettes, and tappable acupoint markers.
- **骨骼模式 (Skeleton)**: detailed ivory-gold procedural skeleton — skull and jaw, segmented spine (7 cervical / 12 thoracic / 5 lumbar + sacrum), 12 pairs of ribs, sternum, clavicles, scapulae, pelvis, upper/lower limb bones, hand/foot bones, and highlighted joints.
- **肌肉模式 (Muscle)**: schematic major muscle groups over the skeleton.
- **内脏模式 (Organ)**: schematic thoracic and abdominal organs over a faint skeleton.

A glowing concentric stage ring sits beneath the figure. Controls: auto-rotate, zoom in/out, reset camera, immersive full-screen (hide all overlays), and front/back/left/right presets via drag. Layout adapts between compact iPhone overlays and wide iPad side panels.

## Meridian filtering & acupoint data
36 common acupoints, dataset `v0.2 · 2026-12-25`. Seven illustrative meridian groups (LU, LI, ST, SP, GV, CV, BL) can be toggled independently; each carries `source`, `classicalText` (only where directly quoted from cited literature), and `modernNote`, keeping classical wording separate from modern explanation. 3D coordinates are schematic and **not** anthropometrically calibrated.

## Accuracy and scope
This is an educational prototype, **not** a clinically validated anatomical atlas. All 3D geometry is procedural illustrative content. It must not be used to diagnose, treat, needle, or prescribe moxibustion.

## Build
Push to `main` or manually run the iOS Cloud Build workflow. Two macOS runner pools (`macos-15`, `macos-15-intel`) build in parallel without cancelling queued runs. Verified IPAs and simulator screenshots are published to public releases (`v0.2-demo`, `v0.3-demo`). The artifact is unsigned; installation depends on device and TrollStore compatibility.
