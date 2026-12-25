import SceneKit
import UIKit

enum ViewMode {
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

final class AnatomyScene {
    let scene = SCNScene()
    private let stage = SCNNode()
    private let humanRoot = SCNNode()
    private let body = SCNNode()
    private let bones = SCNNode()
    private let muscles = SCNNode()
    private let organs = SCNNode()
    private let meridians = SCNNode()
    private let points = SCNNode()
    private var meridianNodes: [String: SCNNode] = [:]
    private var pointNodes: [String: SCNNode] = [:]
    private weak var cameraNode: SCNNode?
    private var selectedPointID: String?
    private var autoRotating = false
    private lazy var gridImage: UIImage = holoGridImage()

    private let holoBlue = UIColor(red: 0.10, green: 0.70, blue: 1.00, alpha: 1)
    private let boneIvory = UIColor(red: 0.96, green: 0.89, blue: 0.72, alpha: 1)
    private let muscleRed = UIColor(red: 0.78, green: 0.20, blue: 0.24, alpha: 1)

    init() {
        scene.background.contents = nil
        buildStage()
        buildBody()
        buildBones()
        buildMuscles()
        buildOrgans()
        buildMeridians()
        humanRoot.addChildNode(body)
        humanRoot.addChildNode(bones)
        humanRoot.addChildNode(muscles)
        humanRoot.addChildNode(organs)
        humanRoot.addChildNode(meridians)
        humanRoot.addChildNode(points)
        scene.rootNode.addChildNode(humanRoot)
        scene.rootNode.addChildNode(stage)
        addLighting()
        setMode(.holo)
    }

    // MARK: - Mode & Layers

    func setMode(_ mode: ViewMode) {
        body.isHidden = false
        switch mode {
        case .holo:
            bones.isHidden = true
            muscles.isHidden = true
            organs.isHidden = false
            meridians.isHidden = false
            points.isHidden = false
        case .skeleton:
            bones.isHidden = false
            muscles.isHidden = true
            organs.isHidden = true
            meridians.isHidden = true
            points.isHidden = true
        case .muscle:
            bones.isHidden = false
            muscles.isHidden = false
            organs.isHidden = true
            meridians.isHidden = true
            points.isHidden = true
        case .organ:
            bones.isHidden = false
            muscles.isHidden = true
            organs.isHidden = false
            meridians.isHidden = true
            points.isHidden = true
        }
        setBodyOpacity(mode == .holo ? 0.13 : (mode == .organ ? 0.07 : 0.05))
        setBoneOpacity(mode == .skeleton ? 0.98 : (mode == .organ ? 0.35 : 0.25))
    }

    func setLayerVisibility(bodyVisible: Bool, bonesVisible: Bool, musclesVisible: Bool, organsVisible: Bool, meridiansVisible: Bool, pointsVisible: Bool) {
        body.isHidden = !bodyVisible
        bones.isHidden = !bonesVisible
        muscles.isHidden = !musclesVisible
        organs.isHidden = !organsVisible
        meridians.isHidden = !meridiansVisible
        points.isHidden = !pointsVisible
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
            node.geometry?.materials = [material(color, emission: color)]
        }
        selectedPointID = pointID
        if let node = pointNodes[pointID] {
            node.scale = SCNVector3(1.7, 1.7, 1.7)
            node.geometry?.materials = [material(.systemOrange, emission: .systemOrange)]
        }
    }

    private func setBodyOpacity(_ value: CGFloat) {
        body.enumerateChildNodes { node, _ in
            node.geometry?.materials.first?.transparency = value
        }
    }

    private func setBoneOpacity(_ value: CGFloat) {
        bones.enumerateChildNodes { node, _ in
            node.geometry?.materials.first?.transparency = value
        }
    }

    // MARK: - Camera Controls

    func showFront() { moveCamera(to: SCNVector3(0, 0.24, 5.4)) }
    func showBack() { moveCamera(to: SCNVector3(0, 0.24, -5.4)) }
    func showLeft() { moveCamera(to: SCNVector3(-5.4, 0.24, 0)) }
    func showRight() { moveCamera(to: SCNVector3(5.4, 0.24, 0)) }

    func resetCamera() {
        stopAutoRotate()
        humanRoot.rotation = SCNVector4(0, 1, 0, 0)
        moveCamera(to: SCNVector3(0.6, 0.28, 5.3))
    }

    func zoom(factor: CGFloat) {
        guard let cameraNode = cameraNode else { return }
        let target = SCNVector3(0, 0.22, 0)
        let d = SCNVector3(cameraNode.position.x - target.x, cameraNode.position.y - target.y, cameraNode.position.z - target.z)
        let clamped = min(max(factor, 0.6), 1.6)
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
        guard let cameraNode = cameraNode else { return }
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.35
        cameraNode.position = position
        cameraNode.look(at: SCNVector3(0, 0.22, 0))
        SCNTransaction.commit()
    }

    // MARK: - Materials & Primitives

    private func material(_ color: UIColor, alpha: CGFloat = 1, emission: UIColor = .black, roughness: CGFloat = 0.5, writesDepth: Bool = true) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.emission.contents = emission
        m.transparency = alpha
        m.lightingModel = .physicallyBased
        m.roughness.contents = roughness
        m.isDoubleSided = true
        m.writesToDepthBuffer = writesDepth
        return m
    }

    private func holoMaterial() -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = gridImage
        m.emission.contents = gridImage
        m.transparency = 0.13
        m.lightingModel = .physicallyBased
        m.roughness.contents = 0.35
        m.isDoubleSided = true
        m.writesToDepthBuffer = false
        m.blendMode = .add
        return m
    }

    private func holoGridImage() -> UIImage {
        let size = CGSize(width: 256, height: 256)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            ctx.cgContext.setFillColor(UIColor(red: 0.03, green: 0.36, blue: 0.68, alpha: 0.45).cgColor)
            ctx.cgContext.fill(CGRect(origin: .zero, size: size))
            ctx.cgContext.setStrokeColor(UIColor(red: 0.30, green: 0.90, blue: 1.0, alpha: 0.85).cgColor)
            ctx.cgContext.setLineWidth(1)
            let step: CGFloat = 16
            var x: CGFloat = 0
            while x <= size.width {
                ctx.cgContext.move(to: CGPoint(x: x, y: 0))
                ctx.cgContext.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y: CGFloat = 0
            while y <= size.height {
                ctx.cgContext.move(to: CGPoint(x: 0, y: y))
                ctx.cgContext.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            ctx.cgContext.strokePath()
        }
    }

    private func ellipsoid(_ parent: SCNNode, _ name: String, _ position: SCNVector3, _ scale: SCNVector3, _ color: UIColor, alpha: CGFloat = 1, glow: UIColor = .black, writesDepth: Bool = true) {
        let n = SCNNode(geometry: SCNSphere(radius: 1))
        n.name = name
        n.position = position
        n.scale = scale
        n.geometry?.materials = [material(color, alpha: alpha, emission: glow, writesDepth: writesDepth)]
        parent.addChildNode(n)
    }

    private func rod(_ parent: SCNNode, _ name: String, _ a: SCNVector3, _ b: SCNVector3, _ radius: CGFloat, _ color: UIColor, alpha: CGFloat = 1, glow: UIColor? = nil) {
        let d = SCNVector3(b.x - a.x, b.y - a.y, b.z - a.z)
        let length = CGFloat(sqrt(d.x * d.x + d.y * d.y + d.z * d.z))
        guard length > 0.0001 else { return }
        let n = SCNNode(geometry: SCNCylinder(radius: radius, height: length))
        n.name = name
        n.position = SCNVector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
        n.look(at: b, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 1, 0))
        n.geometry?.materials = [material(color, alpha: alpha, emission: glow ?? color.withAlphaComponent(0.25))]
        parent.addChildNode(n)
    }

    private func holoEllipsoid(_ position: SCNVector3, _ scale: SCNVector3, _ name: String) {
        let n = SCNNode(geometry: SCNSphere(radius: 1))
        n.name = name
        n.position = position
        n.scale = scale
        n.geometry?.materials = [holoMaterial()]
        body.addChildNode(n)
    }

    private func holoRod(_ a: SCNVector3, _ b: SCNVector3, _ radius: CGFloat, _ name: String) {
        let d = SCNVector3(b.x - a.x, b.y - a.y, b.z - a.z)
        let length = CGFloat(sqrt(d.x * d.x + d.y * d.y + d.z * d.z))
        guard length > 0.0001 else { return }
        let n = SCNNode(geometry: SCNCylinder(radius: radius, height: length))
        n.name = name
        n.position = SCNVector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
        n.look(at: b, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 1, 0))
        n.geometry?.materials = [holoMaterial()]
        body.addChildNode(n)
    }

    // MARK: - Glowing Stage

    private func buildStage() {
        let y: Float = -1.50
        for (radius, tube, alpha) in [(0.48, 0.014, 0.95), (0.68, 0.010, 0.65), (0.90, 0.006, 0.35)] as [(CGFloat, CGFloat, CGFloat)] {
            let ring = SCNNode(geometry: SCNTorus(ringRadius: radius, pipeRadius: tube))
            ring.position = SCNVector3(0, y, 0)
            ring.rotation = SCNVector4(1, 0, 0, Float.pi / 2)
            ring.geometry?.materials = [material(holoBlue, alpha: alpha, emission: holoBlue, writesDepth: false)]
            stage.addChildNode(ring)
        }
        let disc = SCNNode(geometry: SCNCylinder(radius: 0.72, height: 0.006))
        disc.position = SCNVector3(0, y - 0.01, 0)
        disc.geometry?.materials = [material(holoBlue, alpha: 0.10, emission: holoBlue, writesDepth: false)]
        stage.addChildNode(disc)

        let pulse = SCNNode(geometry: SCNTorus(ringRadius: 0.58, pipeRadius: 0.008))
        pulse.position = SCNVector3(0, y + 0.004, 0)
        pulse.rotation = SCNVector4(1, 0, 0, Float.pi / 2)
        pulse.geometry?.materials = [material(.cyan, alpha: 0.5, emission: .cyan, writesDepth: false)]
        pulse.runAction(SCNAction.repeatForever(SCNAction.sequence([
            SCNAction.scale(to: 1.45, duration: 2.0),
            SCNAction.fadeOpacity(to: 0.05, duration: 2.0),
            SCNAction.scale(to: 1.0, duration: 0.01),
            SCNAction.fadeOpacity(to: 0.5, duration: 0.01)
        ])))
        stage.addChildNode(pulse)
    }

    // MARK: - Holographic Body

    private func buildBody() {
        holoEllipsoid(SCNVector3(0, 1.65, 0), SCNVector3(0.19, 0.25, 0.16), "head")
        holoEllipsoid(SCNVector3(0, 1.34, 0), SCNVector3(0.09, 0.16, 0.09), "neck")
        holoEllipsoid(SCNVector3(0, 1.00, 0), SCNVector3(0.36, 0.43, 0.19), "thorax")
        holoEllipsoid(SCNVector3(0, 0.48, 0), SCNVector3(0.29, 0.34, 0.16), "abdomen")
        holoEllipsoid(SCNVector3(0, 0.08, 0), SCNVector3(0.31, 0.18, 0.17), "pelvis")
        for side: Float in [-1, 1] {
            holoRod(SCNVector3(side * 0.34, 1.18, 0), SCNVector3(side * 0.49, 0.67, 0), 0.085, "upperArm")
            holoRod(SCNVector3(side * 0.49, 0.67, 0), SCNVector3(side * 0.55, 0.20, 0.02), 0.065, "forearm")
            holoEllipsoid(SCNVector3(side * 0.56, 0.08, 0.03), SCNVector3(0.08, 0.13, 0.055), "hand")
            holoRod(SCNVector3(side * 0.16, 0.0, 0), SCNVector3(side * 0.20, -0.67, 0), 0.12, "thigh")
            holoRod(SCNVector3(side * 0.20, -0.67, 0), SCNVector3(side * 0.21, -1.34, 0.03), 0.085, "shin")
            holoEllipsoid(SCNVector3(side * 0.21, -1.40, 0.13), SCNVector3(0.10, 0.07, 0.20), "foot")
        }
    }

    // MARK: - Skeleton

    private func buildBones() {
        let gold = boneIvory
        let boneGlow = UIColor(red: 0.92, green: 0.68, blue: 0.30, alpha: 1)
        ellipsoid(bones, "skull", SCNVector3(0, 1.67, -0.01), SCNVector3(0.145, 0.185, 0.125), gold, alpha: 0.78, glow: boneGlow)
        ellipsoid(bones, "jaw", SCNVector3(0, 1.50, 0.045), SCNVector3(0.095, 0.055, 0.085), gold, alpha: 0.85, glow: boneGlow)
        for i in 0..<7 {
            let y = Float(1.32 - Double(i) * 0.025)
            ellipsoid(bones, "cervical_\(i)", SCNVector3(0, y, -0.10), SCNVector3(0.030, 0.014, 0.026), gold, glow: boneGlow)
        }
        for i in 0..<12 {
            let y = Float(1.15 - Double(i) * 0.044)
            ellipsoid(bones, "thoracic_\(i)", SCNVector3(0, y, -0.10), SCNVector3(0.034, 0.018, 0.030), gold, glow: boneGlow)
        }
        for i in 0..<5 {
            let y = Float(0.60 - Double(i) * 0.075)
            ellipsoid(bones, "lumbar_\(i)", SCNVector3(0, y, -0.10), SCNVector3(0.042, 0.024, 0.034), gold, glow: boneGlow)
        }
        rod(bones, "sacrum", SCNVector3(0, 0.26, -0.10), SCNVector3(0, 0.08, -0.06), 0.045, gold, glow: boneGlow)
        rod(bones, "sternum", SCNVector3(0, 1.17, 0.155), SCNVector3(0, 0.78, 0.175), 0.026, gold, glow: boneGlow)
        ellipsoid(bones, "manubrium", SCNVector3(0, 1.16, 0.145), SCNVector3(0.055, 0.035, 0.022), gold, glow: boneGlow)
        for i in 0..<12 {
            let y = Float(1.14 - Double(i) * 0.042)
            let reach = i < 7 ? Float(1.0) : (i < 10 ? Float(0.82 - Double(i - 7) * 0.10) : Float(0.45))
            let width = Float(0.26 + (i < 5 ? Double(i) * 0.016 : 0.08 - Double(i - 5) * 0.008)) * reach
            let frontZ: Float = (i < 7) ? 0.16 : 0.06
            for side: Float in [-1, 1] {
                let p0 = SCNVector3(side * 0.03, y, -0.09)
                let p1 = SCNVector3(side * width * 0.78, y - 0.03, -0.07)
                let p2 = SCNVector3(side * width, y - 0.075, 0.035)
                let p3 = SCNVector3(side * (i < 7 ? 0.055 : width * 0.55), y - 0.11, frontZ)
                rod(bones, "rib_\(i)_\(side)_1", p0, p1, 0.012, gold, glow: boneGlow)
                rod(bones, "rib_\(i)_\(side)_2", p1, p2, 0.012, gold, glow: boneGlow)
                rod(bones, "rib_\(i)_\(side)_3", p2, p3, 0.011, gold, glow: boneGlow)
            }
        }
        for side: Float in [-1, 1] {
            rod(bones, "clavicle_\(side)", SCNVector3(side * 0.035, 1.20, 0.13), SCNVector3(side * 0.29, 1.21, 0.03), 0.018, gold, glow: boneGlow)
            ellipsoid(bones, "scapula_\(side)", SCNVector3(side * 0.19, 1.06, -0.14), SCNVector3(0.10, 0.13, 0.020), gold, alpha: 0.80, glow: boneGlow)
            ellipsoid(bones, "ilium_\(side)", SCNVector3(side * 0.175, 0.11, -0.01), SCNVector3(0.105, 0.115, 0.055), gold, alpha: 0.90, glow: boneGlow)
            rod(bones, "pubis_\(side)", SCNVector3(side * 0.14, 0.03, 0.04), SCNVector3(side * 0.025, -0.02, 0.10), 0.022, gold, glow: boneGlow)
            rod(bones, "ischium_\(side)", SCNVector3(side * 0.14, 0.03, -0.04), SCNVector3(side * 0.12, -0.05, 0.02), 0.020, gold, glow: boneGlow)

            let shoulder = SCNVector3(side * 0.32, 1.16, -0.01)
            let elbow = SCNVector3(side * 0.48, 0.68, -0.01)
            let wrist = SCNVector3(side * 0.55, 0.21, 0.01)
            rod(bones, "humerus_\(side)", shoulder, elbow, 0.030, gold, glow: boneGlow)
            rod(bones, "ulna_\(side)", SCNVector3(side * 0.47, 0.66, -0.03), SCNVector3(side * 0.53, 0.21, -0.01), 0.016, gold, glow: boneGlow)
            rod(bones, "radius_\(side)", SCNVector3(side * 0.51, 0.66, 0.02), SCNVector3(side * 0.58, 0.21, 0.03), 0.016, gold, glow: boneGlow)
            ellipsoid(bones, "carpal_\(side)", SCNVector3(side * 0.555, 0.175, 0.02), SCNVector3(0.045, 0.025, 0.025), gold, glow: boneGlow)
            for f in -2...2 {
                let fx = side * 0.555 + Float(f) * 0.016
                rod(bones, "metacarpal_\(side)_\(f)", SCNVector3(fx, 0.16, 0.025), SCNVector3(fx + side * 0.01, 0.06, 0.035), 0.007, gold, glow: boneGlow)
                rod(bones, "phalanx_\(side)_\(f)", SCNVector3(fx + side * 0.01, 0.06, 0.035), SCNVector3(fx + side * 0.012, 0.005, 0.035), 0.006, gold, glow: boneGlow)
            }

            let hip = SCNVector3(side * 0.16, -0.01, -0.02)
            let knee = SCNVector3(side * 0.20, -0.67, -0.01)
            let ankle = SCNVector3(side * 0.21, -1.32, 0.01)
            rod(bones, "femur_\(side)", hip, knee, 0.045, gold, glow: boneGlow)
            ellipsoid(bones, "patella_\(side)", SCNVector3(side * 0.20, -0.67, 0.055), SCNVector3(0.032, 0.032, 0.018), gold, glow: boneGlow)
            rod(bones, "tibia_\(side)", SCNVector3(side * 0.195, -0.70, -0.02), SCNVector3(side * 0.205, -1.31, 0.01), 0.032, gold, glow: boneGlow)
            rod(bones, "fibula_\(side)", SCNVector3(side * 0.24, -0.70, -0.02), SCNVector3(side * 0.245, -1.31, 0.00), 0.014, gold, glow: boneGlow)
            ellipsoid(bones, "calcaneus_\(side)", SCNVector3(side * 0.21, -1.37, 0.06), SCNVector3(0.045, 0.032, 0.055), gold, glow: boneGlow)
            for f in -2...2 {
                let fx = side * 0.21 + Float(f) * 0.021
                rod(bones, "metatarsal_\(side)_\(f)", SCNVector3(fx, -1.39, 0.10), SCNVector3(fx, -1.40, 0.24), 0.008, gold, glow: boneGlow)
            }
            for (idx, pos) in [shoulder, elbow, wrist, hip, knee, ankle].enumerated() {
                ellipsoid(bones, "joint_\(side)_\(idx)", pos, SCNVector3(0.032, 0.032, 0.032), gold, glow: gold)
            }
        }
    }

    // MARK: - Muscles (schematic)

    private func buildMuscles() {
        let red = muscleRed
        let glow = UIColor(red: 0.95, green: 0.32, blue: 0.32, alpha: 1)
        ellipsoid(muscles, "trapezius", SCNVector3(0, 1.24, -0.10), SCNVector3(0.22, 0.12, 0.06), red, alpha: 0.82, glow: glow)
        for side: Float in [-1, 1] {
            ellipsoid(muscles, "pectoralis_\(side)", SCNVector3(side * 0.13, 1.13, 0.15), SCNVector3(0.12, 0.10, 0.05), red, alpha: 0.85, glow: glow)
            ellipsoid(muscles, "deltoid_\(side)", SCNVector3(side * 0.34, 1.15, 0.02), SCNVector3(0.085, 0.10, 0.08), red, alpha: 0.85, glow: glow)
            rod(muscles, "biceps_\(side)", SCNVector3(side * 0.35, 1.08, 0.05), SCNVector3(side * 0.47, 0.75, 0.05), 0.055, red, alpha: 0.85, glow: glow)
            rod(muscles, "forearmMuscle_\(side)", SCNVector3(side * 0.49, 0.65, 0.03), SCNVector3(side * 0.54, 0.25, 0.03), 0.045, red, alpha: 0.82, glow: glow)
            for row in 0..<3 {
                let y = Float(0.80 - Double(row) * 0.16)
                ellipsoid(muscles, "rectus_\(side)_\(row)", SCNVector3(side * 0.06, y, 0.145), SCNVector3(0.05, 0.07, 0.035), red, alpha: 0.84, glow: glow)
            }
            ellipsoid(muscles, "oblique_\(side)", SCNVector3(side * 0.20, 0.58, 0.08), SCNVector3(0.06, 0.20, 0.05), red, alpha: 0.80, glow: glow)
            ellipsoid(muscles, "latissimus_\(side)", SCNVector3(side * 0.18, 0.95, -0.12), SCNVector3(0.13, 0.22, 0.05), red, alpha: 0.78, glow: glow)
            ellipsoid(muscles, "gluteus_\(side)", SCNVector3(side * 0.14, 0.02, -0.08), SCNVector3(0.12, 0.11, 0.09), red, alpha: 0.82, glow: glow)
            ellipsoid(muscles, "quadriceps_\(side)", SCNVector3(side * 0.18, -0.32, 0.06), SCNVector3(0.09, 0.28, 0.08), red, alpha: 0.85, glow: glow)
            ellipsoid(muscles, "hamstring_\(side)", SCNVector3(side * 0.19, -0.34, -0.06), SCNVector3(0.08, 0.26, 0.07), red, alpha: 0.78, glow: glow)
            ellipsoid(muscles, "gastrocnemius_\(side)", SCNVector3(side * 0.21, -0.98, -0.04), SCNVector3(0.07, 0.18, 0.06), red, alpha: 0.84, glow: glow)
        }
    }

    // MARK: - Organs

    private func buildOrgans() {
        let dimRed = UIColor(red: 0.84, green: 0.18, blue: 0.24, alpha: 1)
        rod(organs, "trachea", SCNVector3(0, 1.30, 0.05), SCNVector3(0, 1.12, 0.05), 0.022, UIColor.systemTeal, alpha: 0.85)
        ellipsoid(organs, "heart", SCNVector3(-0.09, 1.10, 0.13), SCNVector3(0.095, 0.13, 0.085), dimRed, alpha: 0.92, glow: dimRed)
        ellipsoid(organs, "rightLungUpper", SCNVector3(0.16, 1.16, 0.08), SCNVector3(0.12, 0.14, 0.075), UIColor.systemTeal, alpha: 0.68)
        ellipsoid(organs, "rightLungLower", SCNVector3(0.16, 0.98, 0.08), SCNVector3(0.13, 0.11, 0.075), UIColor.systemTeal, alpha: 0.68)
        ellipsoid(organs, "leftLungUpper", SCNVector3(-0.19, 1.16, 0.08), SCNVector3(0.11, 0.14, 0.075), UIColor.systemTeal, alpha: 0.68)
        ellipsoid(organs, "leftLungLower", SCNVector3(-0.19, 0.98, 0.08), SCNVector3(0.11, 0.11, 0.075), UIColor.systemTeal, alpha: 0.68)
        ellipsoid(organs, "liver", SCNVector3(0.12, 0.72, 0.13), SCNVector3(0.18, 0.10, 0.07), UIColor.systemOrange, alpha: 0.88, glow: UIColor.systemOrange)
        ellipsoid(organs, "stomach", SCNVector3(-0.13, 0.69, 0.14), SCNVector3(0.10, 0.14, 0.07), UIColor.systemYellow, alpha: 0.88)
        ellipsoid(organs, "spleen", SCNVector3(-0.20, 0.70, 0.02), SCNVector3(0.055, 0.08, 0.045), UIColor.systemPurple, alpha: 0.85)
        ellipsoid(organs, "leftKidney", SCNVector3(-0.19, 0.42, -0.04), SCNVector3(0.065, 0.105, 0.055), UIColor.systemRed, alpha: 0.88, glow: UIColor.systemRed)
        ellipsoid(organs, "rightKidney", SCNVector3(0.19, 0.42, -0.04), SCNVector3(0.065, 0.105, 0.055), UIColor.systemRed, alpha: 0.88, glow: UIColor.systemRed)
        ellipsoid(organs, "smallIntestine", SCNVector3(0, 0.30, 0.12), SCNVector3(0.15, 0.11, 0.06), UIColor.systemPink, alpha: 0.80)
        let colon: [[SCNVector3]] = [[
            SCNVector3(-0.17, 0.18, 0.11), SCNVector3(-0.18, 0.44, 0.11), SCNVector3(0.18, 0.44, 0.11), SCNVector3(0.17, 0.18, 0.11)
        ]]
        for path in colon {
            for i in 0..<(path.count - 1) {
                rod(organs, "colon_\(i)", path[i], path[i + 1], 0.032, dimRed, alpha: 0.82, glow: dimRed)
            }
        }
        ellipsoid(organs, "bladder", SCNVector3(0, 0.08, 0.10), SCNVector3(0.06, 0.055, 0.05), UIColor.systemYellow, alpha: 0.82)
    }

    // MARK: - Meridians & Acupoints

    private func buildMeridians() {
        for group in MeridianGroup.catalog {
            let node = SCNNode()
            node.name = "meridian_\(group.code)"
            for path in group.paths {
                for i in 0..<(path.count - 1) {
                    rod(node, "line_\(group.code)_\(i)", path[i], path[i + 1], 0.008, group.color, alpha: 0.95, glow: group.color)
                }
            }
            meridianNodes[group.code] = node
            meridians.addChildNode(node)
        }
        for point in Acupoint.catalog {
            let color = MeridianGroup.color(forMeridian: point.meridian)
            let n = SCNNode(geometry: SCNSphere(radius: 0.022))
            n.name = point.id
            n.position = point.position
            n.geometry?.materials = [material(color, emission: color)]
            let glow = SCNNode(geometry: SCNSphere(radius: 0.042))
            glow.geometry?.materials = [material(color, alpha: 0.16, emission: color, writesDepth: false)]
            n.addChildNode(glow)
            pointNodes[point.id] = n
            points.addChildNode(n)
        }
    }

    // MARK: - Lighting

    private func addLighting() {
        let camera = SCNCamera()
        camera.fieldOfView = 42
        let node = SCNNode()
        node.camera = camera
        node.position = SCNVector3(0.6, 0.28, 5.3)
        node.look(at: SCNVector3(0, 0.22, 0))
        cameraNode = node
        scene.rootNode.addChildNode(node)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.intensity = 950
        key.position = SCNVector3(2, 3, 4)
        scene.rootNode.addChildNode(key)

        let rim = SCNNode()
        rim.light = SCNLight()
        rim.light?.type = .omni
        rim.light?.color = holoBlue
        rim.light?.intensity = 460
        rim.position = SCNVector3(-3, 1, -3)
        scene.rootNode.addChildNode(rim)

        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 340
        scene.rootNode.addChildNode(fill)
    }
}
