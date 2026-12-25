import SwiftUI
import SceneKit

struct SceneHost: UIViewRepresentable {
    let anatomy: AnatomyScene
    let onSelect: (String) -> Void

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = anatomy.scene
        view.backgroundColor = UIColor(red:0.015,green:0.035,blue:0.075,alpha:1)
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = false
        view.antialiasingMode = .multisampling4X
        view.preferredFramesPerSecond = 60
        view.isPlaying = true
        view.rendersContinuously = true
        view.defaultCameraController.inertiaEnabled = true
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tap)
        context.coordinator.sceneView = view
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.scene = anatomy.scene
        context.coordinator.onSelect = onSelect
    }

    func makeCoordinator() -> Coordinator { Coordinator(onSelect: onSelect) }

    final class Coordinator: NSObject {
        weak var sceneView: SCNView?
        var onSelect: (String) -> Void
        init(onSelect: @escaping (String) -> Void) { self.onSelect = onSelect }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = sceneView else { return }
            let point = gesture.location(in: view)
            let hits = view.hitTest(point, options: [.searchMode: SCNHitTestSearchMode.all.rawValue])
            for hit in hits {
                var node: SCNNode? = hit.node
                while let current = node {
                    if let name = current.name, Acupoint.catalog.contains(where: { $0.id == name }) {
                        onSelect(name)
                        return
                    }
                    node = current.parent
                }
            }
        }
    }
}