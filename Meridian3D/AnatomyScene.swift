import SceneKit
import UIKit

enum ViewMode: Hashable {
    case holo
    case skeleton
    case muscle
    case organ

    var title: String {
        switch self {
        case .holo: return "全息模式"
        case .skeleton: return "骨骼模式"
        case .muscle: return "肌肉模式"
        case .organ: return "内脏模式"
        }
    }
}

enum AnatomySex: String, CaseIterable {
    case male
    case female

    var title: String { self == .male ? "男性" : "女性" }
    var resourceName: String { self == .male ? "anatomy-male" : "anatomy-female" }
}

final class AnatomyScene {
    let scene = SCNScene()

    private let humanRoot = SCNNode()
    private let modelRoot = SCNNode()
    private let stage = SCNNode()
    private let meridians = SCNNode()
    private let points = SCNNode()
    private var meridianNodes: [String: SCNNode] = [:]
    private var pointNodes: [String: SCNNode] = [:]
    private weak var cameraNode: SCNNode?
    private var modelLoaded = false
    private var modelGroups: [String: SCNNode] = [:]
    private var originalMaterials: [ObjectIdentifier: [SCNMaterial]] = [:]
    private var currentSex: AnatomySex = .male
    private var loadGeneration = 0
    private var currentMode: ViewMode = .holo
    private var autoRotating = false
    private var selectedPointID: String?

    private var visibility: [String: Bool] = [
        "skin": true, "skeleton": false, "muscles": false,
        "organs": true, "vessels": true, "nerves": false
    ]

    var onModelStatusChanged: ((String) -> Void)?

    init() {
        scene.background.contents = UIColor.clear
        humanRoot.addChildNode(modelRoot)
        humanRoot.addChildNode(meridians)
        humanRoot.addChildNode(points)
        scene.rootNode.addChildNode(humanRoot)
        scene.rootNode.addChildNode(stage)
        buildStage()
        buildMeridians()
        addLighting()
        setMode(.holo)
        loadModel(.male)
    }

    var isModelReady: Bool { modelLoaded }

    // MARK: - Mode & Layers

    func setSex(_ sex: AnatomySex) {
        guard sex != currentSex else { return }
        loadModel(sex)
    }

    func setMode(_ mode: ViewMode) {
        currentMode = mode
        switch mode {
        case .holo:
            visibility = ["skin": true, "skeleton": false, "muscles": false,
                          "organs": true, "vessels": true, "nerves": false]
            meridians.isHidden = false
            points.isHidden = false
        case .skeleton:
            visibility = ["skin": true, "skeleton": true, "muscles": false,
                          "organs": false, "vessels": false, "nerves": false]
            meridians.isHidden = true
            points.isHidden = true
        case .muscle:
            visibility = ["skin": true, "skeleton": true, "muscles": true,
                          "organs": false, "vessels": false, "nerves": false]
            meridians.isHidden = true
            points.isHidden = true
        case .organ:
            visibility = ["skin": true, "skeleton": true, "muscles": false,
                          "organs": true, "vessels": true, "nerves": false]
            meridians.isHidden = true
            points.isHidden = true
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

    func setVisibleMeridians(_ codes: Set<String>) {
        for group in MeridianGroup.catalog {
            meridianNodes[group.code]?.isHidden = !codes.contains(group.code)
        }
        for point in Acupoint.catalog {
            let groupCode = MeridianGroup.code(forMeridian: point.meridian)
            pointNodes[point.id]?.isHidden = !(groupCode.map { codes.contains($0) } ?? true)
        }
    }

    func highlight(pointID: String) {
        if let previous = selectedPointID, let node = pointNodes[previous] {
            node.scale = SCNVector3(1, 1, 1)
            let color = MeridianGroup.color(forMeridian: Acupoint.catalog.first(where: { $0.id == previous })?.meridian ?? "")
            node.geometry?.materials = [makeMaterial(color, emission: color)]
        }
        selectedPointID = pointID
        if let node = pointNodes[pointID] {
            node.scale = SCNVector3(1.6, 1.6, 1.6)
            node.geometry?.materials = [makeMaterial(.systemOrange, emission: .systemOrange)]
        }
    }

    // MARK: - Camera Controls

    func showFront() { moveCamera(to: SCNVector3(0, 0.92, 3.25)) }
    func showBack() { moveCamera(to: SCNVector3(0, 0.92, -3.25)) }
    func showLeft() { moveCamera(to: SCNVector3(-3.25, 0.92, 0)) }
    func showRight() { moveCamera(to: SCNVector3(3.25, 0.92, 0)) }

    func resetCamera() {
        stopAutoRotate()
        humanRoot.rotation = SCNVector4(0, 1, 0, 0)
        moveCamera(to: SCNVector3(0.45, 0.92, 3.25))
    }

    func zoom(factor: CGFloat) {
        guard let cameraNode else { return }
        let target = SCNVector3(0, 0.90, 0)
        let d = SCNVector3(cameraNode.position.x - target.x, cameraNode.position.y - target.y, cameraNode.position.z - target.z)
        let clamped = Float(min(max(factor, 0.6), 1.6))
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.25
        cameraNode.position = SCNVector3(target.x + d.x * clamped, target.y + d.y * clamped, target.z + d.z * clamped)
        SCNTransaction.commit()
    }

    func toggleAutoRotate() -> Bool {
        if autoRotating {
            stopAutoRotate()
        } else {
            autoRotating = true
            humanRoot.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: 2 * CGFloat.pi, z: 0, duration: 26)))
        }
        return autoRotating
    }

    func stopAutoRotate() {
        autoRotating = false
        humanRoot.removeAllActions()
        humanRoot.rotation = SCNVector4(0, 1, 0, 0)
    }

    private func moveCamera(to position: SCNVector3) {
        guard let cameraNode else { return }
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.45
        cameraNode.position = position
        cameraNode.look(at: SCNVector3(0, 0.90, 0))
        SCNTransaction.commit()
    }

    // MARK: - Model Loading

    private func loadModel(_ sex: AnatomySex) {
        currentSex = sex
        loadGeneration += 1
        let generation = loadGeneration
        modelLoaded = false
        modelGroups.removeAll()
        originalMaterials.removeAll()
        modelRoot.childNodes.forEach { $0.removeFromParentNode() }
        notify("正在加载高清\(sex.title)解剖模型…")

        guard let url = Bundle.main.url(forResource: sex.resourceName, withExtension: "anatomy", subdirectory: "Models")
                ?? Bundle.main.url(forResource: sex.resourceName, withExtension: "anatomy") else {
            notify("模型资源缺失：请检查应用内 Models 资源包")
            return
        }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result: Result<[String: SCNNode], Error>
            do {
                result = .success(try AnatomyModelLoader.load(url: url))
            } catch {
                result = .failure(error)
            }
            DispatchQueue.main.async {
                guard let self, self.loadGeneration == generation, self.currentSex == sex else { return }
                switch result {
                case .failure(let error):
                    self.notify("模型加载失败：\(error.localizedDescription)")
                case .success(let loaded):
                    self.modelLoaded = true
                    for (name, node) in loaded {
                        self.modelRoot.addChildNode(node)
                        self.modelGroups[name] = node
                    }
                    self.prepareMaterials(in: self.modelRoot)
                    self.applyMaterials()
                    self.applyVisibility()
                    self.showFront()
                    self.notify("高清\(sex.title)人体模型已载入 · 六类独立解剖图层")
                }
            }
        }
    }

    private func prepareMaterials(in root: SCNNode) {
        // The converter places each anatomy layer's mesh directly on its group root.
        // Traverse the root itself as well as descendants so the six top-level meshes
        // receive independent, restorable materials.
        func prepare(_ node: SCNNode) {
            if let geometry = node.geometry {
                let copies = geometry.materials.map { $0.copy() as! SCNMaterial }
                self.originalMaterials[ObjectIdentifier(node)] = copies
                geometry.materials = copies
            }
            node.childNodes.forEach { prepare($0) }
        }
        prepare(root)
    }

    private func applyMaterials() {
        let palette: [String: UIColor] = [
            "skin": UIColor(red: 0.10, green: 0.72, blue: 1.00, alpha: 1),
            "skeleton": UIColor(red: 0.92, green: 0.86, blue: 0.68, alpha: 1),
            "muscles": UIColor(red: 0.92, green: 0.26, blue: 0.28, alpha: 1),
            "organs": UIColor(red: 0.98, green: 0.42, blue: 0.50, alpha: 1),
            "vessels": UIColor(red: 1.00, green: 0.22, blue: 0.30, alpha: 1),
            "nerves": UIColor(red: 0.76, green: 0.48, blue: 1.00, alpha: 1)
        ]

        for (groupName, groupNode) in modelGroups {
            func apply(_ node: SCNNode) {
                if let geometry = node.geometry {
                    let originals = self.originalMaterials[ObjectIdentifier(node)] ?? geometry.materials
                    geometry.materials = originals.map { original in
                        let material = original.copy() as! SCNMaterial
                        if self.currentMode == .holo {
                            let tint = palette[groupName] ?? palette["skin"]!
                            // Hologram layers use restrained, non-additive emission.
                            // Additive blending made overlapping anatomy wash out to white.
                            material.lightingModel = .constant
                            material.diffuse.contents = tint.withAlphaComponent(0.30)
                            material.emission.contents = tint.withAlphaComponent(0.42)
                            material.emission.intensity = 0.16
                            let opacity: CGFloat
                            switch groupName {
                            case "skin": opacity = 0.13
                            case "organs": opacity = 0.48
                            case "vessels": opacity = 0.24
                            case "nerves": opacity = 0.30
                            case "skeleton": opacity = 0.78
                            case "muscles": opacity = 0.52
                            default: opacity = 0.35
                            }
                            material.transparency = opacity
                            material.blendMode = .alpha
                            material.writesToDepthBuffer = false
                            material.isDoubleSided = true
                            material.specular.contents = UIColor.clear
                            material.roughness.contents = 0.92
                        } else if groupName == "skin" {
                            material.transparency = 0.16
                            material.blendMode = .alpha
                            material.writesToDepthBuffer = false
                            material.isDoubleSided = true
                        }
                        return material
                    }
                }
                node.childNodes.forEach { apply($0) }
            }
            apply(groupNode)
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

    // MARK: - Stage & Meridians

    private func makeMaterial(_ color: UIColor, alpha: CGFloat = 1, emission: UIColor = .black, writesDepth: Bool = true) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.emission.contents = emission
        m.transparency = alpha
        m.lightingModel = .physicallyBased
        m.roughness.contents = 0.4
        m.isDoubleSided = true
        m.writesToDepthBuffer = writesDepth
        return m
    }

    /// 将示意坐标系映射到真实解剖模型的米制尺度（脚底 y=0，身高约 1.72m）。
    /// 比例由 GLB 皮肤网格包围盒反推：y∈[0,1.7194]、x∈[-0.333,0.333]、z∈[-0.146,0.146]。
    private func mapPoint(_ p: SCNVector3) -> SCNVector3 {
        let s: Float = 0.515
        return SCNVector3(p.x * s, (p.y + 1.5) * s, p.z * s)
    }

    private func buildStage() {
        let blue = UIColor(red: 0.10, green: 0.70, blue: 1.00, alpha: 1)
        for (radius, tube, alpha) in [(0.30, 0.010, 0.95), (0.44, 0.008, 0.65), (0.60, 0.005, 0.35)] as [(CGFloat, CGFloat, CGFloat)] {
            let ring = SCNNode(geometry: SCNTorus(ringRadius: radius, pipeRadius: tube))
            ring.position = SCNVector3(0, 0.005, 0)
            ring.rotation = SCNVector4(1, 0, 0, Float.pi / 2)
            ring.geometry?.materials = [makeMaterial(blue, alpha: alpha, emission: blue, writesDepth: false)]
            stage.addChildNode(ring)
        }
        let pulse = SCNNode(geometry: SCNTorus(ringRadius: 0.36, pipeRadius: 0.006))
        pulse.position = SCNVector3(0, 0.008, 0)
        pulse.rotation = SCNVector4(1, 0, 0, Float.pi / 2)
        pulse.geometry?.materials = [makeMaterial(.cyan, alpha: 0.5, emission: .cyan, writesDepth: false)]
        pulse.runAction(SCNAction.repeatForever(SCNAction.sequence([
            SCNAction.scale(to: 1.45, duration: 2.0),
            SCNAction.fadeOpacity(to: 0.05, duration: 2.0),
            SCNAction.scale(to: 1.0, duration: 0.01),
            SCNAction.fadeOpacity(to: 0.5, duration: 0.01)
        ])))
        stage.addChildNode(pulse)
    }

    private func addRod(_ parent: SCNNode, _ a: SCNVector3, _ b: SCNVector3, _ radius: CGFloat, _ color: UIColor) {
        let d = SCNVector3(b.x - a.x, b.y - a.y, b.z - a.z)
        let length = CGFloat(sqrt(d.x * d.x + d.y * d.y + d.z * d.z))
        guard length > 0.0001 else { return }
        let n = SCNNode(geometry: SCNCylinder(radius: radius, height: length))
        n.position = SCNVector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
        n.look(at: b, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 1, 0))
        n.geometry?.materials = [makeMaterial(color, emission: color)]
        parent.addChildNode(n)
    }

    private func buildMeridians() {
        for group in MeridianGroup.catalog {
            let node = SCNNode()
            node.name = "meridian_\(group.code)"
            for path in group.paths {
                for i in 0..<(path.count - 1) {
                    addRod(node, mapPoint(path[i]), mapPoint(path[i + 1]), 0.005, group.color)
                }
            }
            meridianNodes[group.code] = node
            meridians.addChildNode(node)
        }
        for point in Acupoint.catalog {
            let color = MeridianGroup.color(forMeridian: point.meridian)
            let n = SCNNode(geometry: SCNSphere(radius: 0.012))
            n.name = point.id
            n.position = mapPoint(point.position)
            n.geometry?.materials = [makeMaterial(color, emission: color)]
            let glow = SCNNode(geometry: SCNSphere(radius: 0.024))
            glow.geometry?.materials = [makeMaterial(color, alpha: 0.16, emission: color, writesDepth: false)]
            n.addChildNode(glow)
            pointNodes[point.id] = n
            points.addChildNode(n)
        }
    }

    // MARK: - Lighting

    private func addLighting() {
        let camera = SCNCamera()
        camera.fieldOfView = 45
        camera.wantsHDR = true
        camera.bloomIntensity = 0.18
        camera.bloomThreshold = 1.15
        camera.bloomBlurRadius = 8

        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0.45, 0.92, 3.25)
        cameraNode.look(at: SCNVector3(0, 0.90, 0))
        self.cameraNode = cameraNode
        scene.rootNode.addChildNode(cameraNode)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.intensity = 520
        key.position = SCNVector3(2.2, 2.8, 3.2)
        scene.rootNode.addChildNode(key)

        let rim = SCNNode()
        rim.light = SCNLight()
        rim.light?.type = .omni
        rim.light?.color = UIColor(red: 0.08, green: 0.55, blue: 1, alpha: 1)
        rim.light?.intensity = 300
        rim.position = SCNVector3(-2.4, 1.6, -2.6)
        scene.rootNode.addChildNode(rim)

        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 160
        scene.rootNode.addChildNode(fill)
    }
}
