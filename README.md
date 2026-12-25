# Meridian 3D — 经络数字人体

iOS 16+ SwiftUI + SceneKit application. Bundle ID: `com.andgye.meridian3d`.

## Current implementation

- Two presentation modes: holographic visualization and anatomical model view.
- Male and female full-body GLB assets downloaded during the cloud build.
- Model layer controls for skin, skeleton, muscles, organs, vessels, and nerves.
- SceneKit camera controls and front / back / left / right camera presets.
- Acupoint reference catalogue with traditional location descriptions, references, cautions, and explanatory notes.
- Xcode project generated with XcodeGen; cloud build runs on GitHub Actions.

## Model assets and attribution

The build downloads the male and female GLB files from `open-anatomy-3d@0.1.0`. The model assets are distributed under CC BY 4.0 and incorporate:

- BodyParts3D © Database Center for Life Science (DBCLS), CC BY 4.0.
- Human Reference Atlas / HuBMAP, CC BY 4.0.
- MakeHuman, CC0.

The integrated and modified model distribution is attributed to the open-anatomy-3d project and remains subject to CC BY 4.0. Preserve attribution when redistributing the application or model assets. This project is for education and visualization, not diagnosis or treatment.

## Accuracy boundaries

- The acupoint catalogue contains educational reference text. Its stored 3D coordinates are schematic and are **not** registered to the imported anatomy meshes.
- Do not interpret the current point catalogue as validated surface placement or as needle-placement guidance.
- The six layer controls depend on successful identification of the source GLB node hierarchy; visual verification is required before describing every layer as independently functional.
- The application is not a clinically validated anatomical atlas.

## Cloud build

The workflow downloads model assets, generates the Xcode project, resolves Swift packages, builds an unsigned iOS app, validates the packaged model resources, and builds a simulator app for visual smoke testing.

The generated IPA is unsigned. It is not a ready-to-install App Store package; installation requires an appropriate signing and provisioning process. Simulator screenshots are build artifacts and must be reviewed before accepting a visual milestone.

## Development status

This is an active development branch. Do not treat a successful compile as proof of anatomical accuracy, correct point placement, or production readiness. Keep changes on `feature/real-anatomy-model` until the model and visual output have been reviewed.
