import GLTFKit2
import SceneKit
import UIKit

enum ViewMode: Equatable {
    case hologram
    case anatomy
}

enum AnatomySex: String, CaseIterable {
    case male
    case female

    var title: String { self == .male ? "男性" : "女性" }
    var resourceName: String { self == .male ? "anatomy-male" : "anatomy-female" }
}

final class AnatomyScene {
    let scene = SCNScene()

    private let modelRoot = SCNNode()
    private weak var cameraNode: SCNNode?
    private var modelAsset: GLTFAsset?
    private var modelGroups: [String: SCNNode] = [:]
    private var originalMaterials: [ObjectIdentifier: [SCNMaterial]] = [:]
    private var currentSex: AnatomySex = .male
    private var loadGeneration = 0
    private var currentMode: ViewMode = .hologram

    private var visibility: [String: Bool] = [
        "skin": true, "skeleton": false, "muscles": false,
        "organs": true, "vessels": true, "nerves": false
    ]

    var onModelStatusChanged: ((String) -> Void)?

    init() {
        scene.background.contents = UIColor(red: 0.006, green: 0.018, blue: 0.045, alpha: 1)
        scene.rootNode.addChildNode(modelRoot)
        addLighting()
        loadModel(.male)
    }

    func setSex(_ sex: AnatomySex) {
        guard sex != currentSex || modelAsset == nil else { return }
        loadModel(sex)
    }

    func setMode(_ mode: ViewMode) {
        currentMode = mode
        if mode == .hologram {
            visibility["skin"] = true
            visibility["skeleton"] = false
            visibility["muscles"] = false
            visibility["organs"] = true
            visibility["vessels"] = true
            visibility["nerves"] = false
        } else {
            // Keep the outer body visible as a translucent anatomical reference.
            visibility["skin"] = true
            visibility["skeleton"] = true
            visibility["muscles"] = true
            visibility["organs"] = true
            visibility["vessels"] = false
            visibility["nerves"] = false
        }
        applyMaterials()
        applyVisibility()
    }

    func setLayers(skin: Bool, skeleton: Bool, muscles: Bool, organs: Bool, vessels: Bool, nerves: Bool) {
        visibility["skin"] = skin
        visibility["skeleton"] = skeleton
        visibility["muscles"] = muscles
        visibility["organs"] = organs
        visibility["vessels"] = vessels
        visibility["nerves"] = nerves
        applyVisibility()
    }

    func showFront() { moveCamera(to: SCNVector3(0, 0.92, 3.25)) }
    func showBack() { moveCamera(to: SCNVector3(0, 0.92, -3.25)) }
    func showLeft() { moveCamera(to: SCNVector3(-3.25, 0.92, 0)) }
    func showRight() { moveCamera(to: SCNVector3(3.25, 0.92, 0)) }

    private func moveCamera(to position: SCNVector3) {
        guard let cameraNode else { return }
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.45
        cameraNode.position = position
        cameraNode.look(at: SCNVector3(0, 0.90, 0))
        SCNTransaction.commit()
    }

    private func loadModel(_ sex: AnatomySex) {
        currentSex = sex
        loadGeneration += 1
        let generation = loadGeneration
        modelAsset = nil
        modelGroups.removeAll()
        originalMaterials.removeAll()
        modelRoot.childNodes.forEach { $0.removeFromParentNode() }
        notify("正在加载高清\(sex.title)解剖模型…")

        guard let url = Bundle.main.url(forResource: sex.resourceName, withExtension: "glb", subdirectory: "Models")
                ?? Bundle.main.url(forResource: sex.resourceName, withExtension: "glb") else {
            notify("模型资源缺失：请检查应用内 Models 资源包")
            return
        }

        GLTFAsset.load(with: url, options: [:]) { [weak self] _, status, asset, error, _ in
            guard let self else { return }
            DispatchQueue.main.async {
                guard self.loadGeneration == generation, self.currentSex == sex else { return }
                guard status == .complete, let asset else {
                    let message = error?.localizedDescription ?? "GLB 解码未完成"
                    self.notify("模型加载失败：\(message)")
                    return
                }

                let source = GLTFSCNSceneSource(asset: asset)
                guard let importedScene = source.defaultScene else {
                    self.notify("模型场景为空，无法显示")
                    return
                }

                self.modelAsset = asset
                let importedRoot = importedScene.rootNode.clone()
                self.modelRoot.addChildNode(importedRoot)
                self.indexModelGroups(in: importedRoot)
                self.prepareMaterials(in: importedRoot)
                self.applyMaterials()
                self.applyVisibility()
                self.showFront()

                let expectedGroups = ["skin", "skeleton", "muscles", "organs", "vessels", "nerves"]
                let detectedGroups = expectedGroups.filter { self.modelGroups[$0] != nil }
                let missingGroups = expectedGroups.filter { self.modelGroups[$0] == nil }
                if missingGroups.isEmpty {
                    self.notify("高清\\(sex.title)人体模型已载入 · 已识别全部 6 类解剖图层")
                } else {
                    self.notify("高清\\(sex.title)模型已载入 · 识别到 \\(detectedGroups.count)/6 类图层；未识别：\\(missingGroups.joined(separator: "、"))")
                }
            }
        }
    }

    private func indexModelGroups(in root: SCNNode) {
        let keys = ["skin", "skeleton", "muscles", "organs", "vessels", "nerves"]
        root.enumerateChildNodes { node, _ in
            guard let name = node.name?.lowercased() else { return }
            if keys.contains(name) { self.modelGroups[name] = node }
        }
    }

    private func prepareMaterials(in root: SCNNode) {
        root.enumerateChildNodes { node, _ in
            guard let geometry = node.geometry else { return }
            let copies = geometry.materials.map { $0.copy() as! SCNMaterial }
            self.originalMaterials[ObjectIdentifier(node)] = copies
            geometry.materials = copies
        }
    }

    private func applyMaterials() {
        let palette: [String: UIColor] = [
            "skin": UIColor(red: 0.10, green: 0.72, blue: 1.00, alpha: 1),
            "skeleton": UIColor(red: 0.88, green: 0.84, blue: 0.67, alpha: 1),
            "muscles": UIColor(red: 1.00, green: 0.30, blue: 0.23, alpha: 1),
            "organs": UIColor(red: 1.00, green: 0.42, blue: 0.62, alpha: 1),
            "vessels": UIColor(red: 1.00, green: 0.18, blue: 0.28, alpha: 1),
            "nerves": UIColor(red: 0.76, green: 0.48, blue: 1.00, alpha: 1)
        ]

        for (groupName, groupNode) in modelGroups {
            // Some GLB systems can carry geometry on the system root itself.
            // Style the root and every descendant so no top-level mesh is missed.
            styleMaterials(on: groupNode, groupName: groupName, palette: palette)
            groupNode.enumerateChildNodes { node, _ in
                self.styleMaterials(on: node, groupName: groupName, palette: palette)
            }
        }
    }

    private func styleMaterials(on node: SCNNode, groupName: String, palette: [String: UIColor]) {
        guard let geometry = node.geometry else { return }
        let originals = originalMaterials[ObjectIdentifier(node)] ?? geometry.materials
        geometry.materials = originals.map { original in
            let material = original.copy() as! SCNMaterial
            if currentMode == .hologram {
                let tint = palette[groupName] ?? palette["skin"]!
                material.diffuse.contents = tint.withAlphaComponent(0.42)
                material.emission.contents = tint
                material.emission.intensity = 0.85
                material.transparency = groupName == "skin" ? 0.20 : 0.88
                material.blendMode = .add
                material.writesToDepthBuffer = false
                material.isDoubleSided = true
            } else if groupName == "skin" {
                // A translucent outer shell keeps internal structures visible.
                material.transparency = 0.16
                material.blendMode = .alpha
                material.writesToDepthBuffer = false
                material.isDoubleSided = true
            }
            return material
        }
    }
    }

    private func applyVisibility() {
        for (key, node) in modelGroups {
            node.isHidden = !(visibility[key] ?? false)
        }
    }

    private func notify(_ message: String) {
        DispatchQueue.main.async { self.onModelStatusChanged?(message) }
    }

    private func addLighting() {
        let camera = SCNCamera()
        camera.fieldOfView = 39
        camera.wantsHDR = true
        camera.bloomIntensity = 0.35
        camera.bloomThreshold = 0.78
        camera.bloomBlurRadius = 8

        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0.92, 3.25)
        cameraNode.look(at: SCNVector3(0, 0.90, 0))
        self.cameraNode = cameraNode
        scene.rootNode.addChildNode(cameraNode)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.intensity = 1050
        key.position = SCNVector3(2.2, 2.8, 3.2)
        scene.rootNode.addChildNode(key)

        let rim = SCNNode()
        rim.light = SCNLight()
        rim.light?.type = .omni
        rim.light?.color = UIColor(red: 0.08, green: 0.55, blue: 1, alpha: 1)
        rim.light?.intensity = 720
        rim.position = SCNVector3(-2.4, 1.6, -2.6)
        scene.rootNode.addChildNode(rim)

        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 430
        scene.rootNode.addChildNode(fill)
    }
}
