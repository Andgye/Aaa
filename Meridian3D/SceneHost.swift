import SwiftUI
import SceneKit

struct SceneHost: UIViewRepresentable {
    let anatomy: AnatomyScene

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = anatomy.scene
        view.backgroundColor = UIColor(red: 0.015, green: 0.035, blue: 0.075, alpha: 1)
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = false
        view.antialiasingMode = .multisampling4X
        view.preferredFramesPerSecond = 60
        view.isPlaying = false
        view.rendersContinuously = false
        view.defaultCameraController.inertiaEnabled = true
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        if uiView.scene !== anatomy.scene {
            uiView.scene = anatomy.scene
        }
    }
}
