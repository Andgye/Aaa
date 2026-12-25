import SceneKit
import UIKit

enum ViewMode {
    case meridian
    case skeleton
}

final class AnatomyScene {
    let scene = SCNScene()
    private let body = SCNNode()
    private let bones = SCNNode()
    private let organs = SCNNode()
    private let meridians = SCNNode()
    private let points = SCNNode()
    private weak var cameraNode: SCNNode?

    private let holoBlue = UIColor(red: 0.06, green: 0.62, blue: 0.95, alpha: 1)
    private let boneGold = UIColor(red: 1.00, green: 0.76, blue: 0.24, alpha: 1)
    private let meridianGold = UIColor(red: 1.00, green: 0.68, blue: 0.20, alpha: 1)
    private var pointNodes: [String: SCNNode] = [:]
    private var selectedPointID: String?
    private lazy var gridImage: UIImage = holoGridImage()

    init() {
        scene.background.contents = UIColor(red: 0.012, green: 0.028, blue: 0.062, alpha: 1)
        buildBody()
        buildBones()
        buildOrgans()
        buildMeridians()
        scene.rootNode.addChildNode(body)
        scene.rootNode.addChildNode(bones)
        scene.rootNode.addChildNode(organs)
        scene.rootNode.addChildNode(meridians)
        scene.rootNode.addChildNode(points)
        addLighting()
    }

    // MARK: - Layer & Mode

    func setLayers(bodyVisible: Bool, bonesVisible: Bool, organsVisible: Bool, meridiansVisible: Bool, pointsVisible: Bool) {
        body.isHidden = !bodyVisible
        bones.isHidden = !bonesVisible
        organs.isHidden = !organsVisible
        meridians.isHidden = !meridiansVisible
        points.isHidden = !pointsVisible
    }

    func setMode(_ mode: ViewMode) {
        let boneEmphasis: CGFloat = (mode == .skeleton) ? 0.95 : 0.72
        let holoEmphasis: CGFloat = (mode == .skeleton) ? 0.10 : 0.17
        bones.enumerateChildNodes { node, _ in
            guard let mat = node.geometry?.materials.first else { return }
            mat.transparency = boneEmphasis
        }
        body.enumerateChildNodes { node, _ in
            guard let mat = node.geometry?.materials.first else { return }
            mat.transparency = holoEmphasis
        }
    }

    func highlight(pointID: String) {
        if let previous = selectedPointID, let oldNode = pointNodes[previous] {
            oldNode.geometry?.materials = [material(.systemYellow, emission: .systemYellow)]
        }
        selectedPointID = pointID
        if let node = pointNodes[pointID] {
            node.geometry?.materials = [material(.systemOrange, emission: .systemOrange)]
        }
    }

    // MARK: - Camera

    func showFront() { moveCamera(to: SCNVector3(0, 0.28, 5.4)) }
    func showBack() { moveCamera(to: SCNVector3(0, 0.28, -5.4)) }
    func showLeft() { moveCamera(to: SCNVector3(-5.4, 0.28, 0)) }
    func showRight() { moveCamera(to: SCNVector3(5.4, 0.28, 0)) }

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

    private func holoMaterial(alpha: CGFloat = 0.16) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = gridImage
        m.emission.contents = gridImage
        m.transparency = alpha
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
            ctx.cgContext.setFillColor(UIColor(red: 0.04, green: 0.38, blue: 0.68, alpha: 0.55).cgColor)
            ctx.cgContext.fill(CGRect(origin: .zero, size: size))
            ctx.cgContext.setStrokeColor(UIColor(red: 0.35, green: 0.92, blue: 1.0, alpha: 0.90).cgColor)
            ctx.cgContext.setLineWidth(1)
            let step: CGFloat = 24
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
        let gold = boneGold
        let boneGlow = UIColor(red: 0.95, green: 0.52, blue: 0.10, alpha: 1)

        // Skull & jaw
        ellipsoid(bones, "skull", SCNVector3(0, 1.67, -0.01), SCNVector3(0.145, 0.185, 0.125), gold, alpha: 0.72, glow: boneGlow)
        ellipsoid(bones, "jaw", SCNVector3(0, 1.50, 0.045), SCNVector3(0.095, 0.055, 0.085), gold, alpha: 0.85, glow: boneGlow)

        // Segmented spine: 7 cervical, 12 thoracic, 5 lumbar
        for i in 0..<7 {
            let y = Float(1.32 - Double(i) * 0.025)
            ellipsoid(bones, "cervical_\(i)", SCNVector3(0, y, -0.10), SCNVector3(0.030, 0.014, 0.026), gold, alpha: 0.95, glow: boneGlow)
        }
        for i in 0..<12 {
            let y = Float(1.15 - Double(i) * 0.044)
            ellipsoid(bones, "thoracic_\(i)", SCNVector3(0, y, -0.10), SCNVector3(0.034, 0.018, 0.030), gold, alpha: 0.95, glow: boneGlow)
        }
        for i in 0..<5 {
            let y = Float(0.60 - Double(i) * 0.075)
            ellipsoid(bones, "lumbar_\(i)", SCNVector3(0, y, -0.10), SCNVector3(0.042, 0.024, 0.034), gold, alpha: 0.95, glow: boneGlow)
        }
        rod(bones, "sacrum", SCNVector3(0, 0.26, -0.10), SCNVector3(0, 0.08, -0.06), 0.045, gold, alpha: 0.95, glow: boneGlow)

        // Sternum
        rod(bones, "sternum", SCNVector3(0, 1.17, 0.155), SCNVector3(0, 0.78, 0.175), 0.026, gold, alpha: 0.95, glow: boneGlow)
        ellipsoid(bones, "manubrium", SCNVector3(0, 1.16, 0.145), SCNVector3(0.055, 0.035, 0.022), gold, alpha: 0.95, glow: boneGlow)

        // 12 pairs of ribs, curved in 4 segments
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
                rod(bones, "rib_\(i)_\(side)_1", p0, p1, 0.012, gold, alpha: 0.92, glow: boneGlow)
                rod(bones, "rib_\(i)_\(side)_2", p1, p2, 0.012, gold, alpha: 0.92, glow: boneGlow)
                rod(bones, "rib_\(i)_\(side)_3", p2, p3, 0.011, gold, alpha: 0.92, glow: boneGlow)
            }
        }

        // Clavicles & scapulae
        for side: Float in [-1, 1] {
            rod(bones, "clavicle_\(side)", SCNVector3(side * 0.035, 1.20, 0.13), SCNVector3(side * 0.29, 1.21, 0.03), 0.018, gold, alpha: 0.95, glow: boneGlow)
            ellipsoid(bones, "scapula_\(side)", SCNVector3(side * 0.19, 1.06, -0.14), SCNVector3(0.10, 0.13, 0.020), gold, alpha: 0.75, glow: boneGlow)
        }

        // Pelvis
        for side: Float in [-1, 1] {
            ellipsoid(bones, "ilium_\(side)", SCNVector3(side * 0.175, 0.11, -0.01), SCNVector3(0.105, 0.115, 0.055), gold, alpha: 0.88, glow: boneGlow)
            rod(bones, "pubis_\(side)", SCNVector3(side * 0.14, 0.03, 0.04), SCNVector3(side * 0.025, -0.02, 0.10), 0.022, gold, alpha: 0.92, glow: boneGlow)
            rod(bones, "ischium_\(side)", SCNVector3(side * 0.14, 0.03, -0.04), SCNVector3(side * 0.12, -0.05, 0.02), 0.020, gold, alpha: 0.92, glow: boneGlow)
        }

        // Upper & lower limbs
        for side: Float in [-1, 1] {
            let shoulder = SCNVector3(side * 0.32, 1.16, -0.01)
            let elbow = SCNVector3(side * 0.48, 0.68, -0.01)
            let wrist = SCNVector3(side * 0.55, 0.21, 0.01)
            rod(bones, "humerus_\(side)", shoulder, elbow, 0.030, gold, alpha: 0.95, glow: boneGlow)
            rod(bones, "ulna_\(side)", SCNVector3(side * 0.47, 0.66, -0.03), SCNVector3(side * 0.53, 0.21, -0.01), 0.016, gold, alpha: 0.95, glow: boneGlow)
            rod(bones, "radius_\(side)", SCNVector3(side * 0.51, 0.66, 0.02), SCNVector3(side * 0.58, 0.21, 0.03), 0.016, gold, alpha: 0.95, glow: boneGlow)
            ellipsoid(bones, "carpal_\(side)", SCNVector3(side * 0.555, 0.175, 0.02), SCNVector3(0.045, 0.025, 0.025), gold, alpha: 0.92, glow: boneGlow)
            for f in -2...2 {
                let fx = side * 0.555 + Float(f) * 0.016
                rod(bones, "metacarpal_\(side)_\(f)", SCNVector3(fx, 0.16, 0.025), SCNVector3(fx + side * 0.01, 0.06, 0.035), 0.007, gold, alpha: 0.92, glow: boneGlow)
                rod(bones, "phalanx_\(side)_\(f)", SCNVector3(fx + side * 0.01, 0.06, 0.035), SCNVector3(fx + side * 0.012, 0.005, 0.035), 0.006, gold, alpha: 0.92, glow: boneGlow)
            }

            let hip = SCNVector3(side * 0.16, -0.01, -0.02)
            let knee = SCNVector3(side * 0.20, -0.67, -0.01)
            let ankle = SCNVector3(side * 0.21, -1.32, 0.01)
            rod(bones, "femur_\(side)", hip, knee, 0.045, gold, alpha: 0.95, glow: boneGlow)
            ellipsoid(bones, "patella_\(side)", SCNVector3(side * 0.20, -0.67, 0.055), SCNVector3(0.032, 0.032, 0.018), gold, alpha: 0.95, glow: boneGlow)
            rod(bones, "tibia_\(side)", SCNVector3(side * 0.195, -0.70, -0.02), SCNVector3(side * 0.205, -1.31, 0.01), 0.032, gold, alpha: 0.95, glow: boneGlow)
            rod(bones, "fibula_\(side)", SCNVector3(side * 0.24, -0.70, -0.02), SCNVector3(side * 0.245, -1.31, 0.00), 0.014, gold, alpha: 0.95, glow: boneGlow)
            ellipsoid(bones, "calcaneus_\(side)", SCNVector3(side * 0.21, -1.37, 0.06), SCNVector3(0.045, 0.032, 0.055), gold, alpha: 0.92, glow: boneGlow)
            for f in -2...2 {
                let fx = side * 0.21 + Float(f) * 0.021
                rod(bones, "metatarsal_\(side)_\(f)", SCNVector3(fx, -1.39, 0.10), SCNVector3(fx, -1.40, 0.24), 0.008, gold, alpha: 0.92, glow: boneGlow)
            }

            // Joint glow nodes
            for (idx, pos) in [shoulder, elbow, wrist, hip, knee, ankle].enumerated() {
                ellipsoid(bones, "joint_\(side)_\(idx)", pos, SCNVector3(0.032, 0.032, 0.032), gold, alpha: 0.95, glow: gold)
            }
        }
    }

    // MARK: - Organs

    private func buildOrgans() {
        let dimRed = UIColor(red: 0.82, green: 0.20, blue: 0.24, alpha: 1)
        ellipsoid(organs, "heart", SCNVector3(-0.10, 1.10, 0.18), SCNVector3(0.10, 0.14, 0.09), dimRed, alpha: 0.90, glow: dimRed)
        ellipsoid(organs, "rightLung", SCNVector3(0.16, 1.10, 0.10), SCNVector3(0.13, 0.22, 0.075), UIColor.systemTeal, alpha: 0.68)
        ellipsoid(organs, "leftLung", SCNVector3(-0.20, 1.10, 0.10), SCNVector3(0.11, 0.22, 0.075), UIColor.systemTeal, alpha: 0.68)
        ellipsoid(organs, "liver", SCNVector3(0.13, 0.72, 0.14), SCNVector3(0.18, 0.10, 0.07), UIColor.systemOrange, alpha: 0.82, glow: UIColor.systemOrange)
        ellipsoid(organs, "stomach", SCNVector3(-0.13, 0.69, 0.14), SCNVector3(0.10, 0.14, 0.07), UIColor.systemYellow, alpha: 0.82)
        ellipsoid(organs, "leftKidney", SCNVector3(-0.20, 0.42, -0.04), SCNVector3(0.07, 0.11, 0.06), UIColor.systemRed, alpha: 0.82, glow: UIColor.systemRed)
        ellipsoid(organs, "rightKidney", SCNVector3(0.20, 0.42, -0.04), SCNVector3(0.07, 0.11, 0.06), UIColor.systemRed, alpha: 0.82, glow: UIColor.systemRed)
        ellipsoid(organs, "intestine", SCNVector3(0, 0.32, 0.12), SCNVector3(0.18, 0.13, 0.05), dimRed, alpha: 0.70, glow: dimRed)
    }

    // MARK: - Meridians & Acupoints

    private func buildMeridians() {
        let paths: [[SCNVector3]] = [
            [SCNVector3(0, 1.78, 0.16), SCNVector3(0, 1.35, 0.20), SCNVector3(0, 0.80, 0.20), SCNVector3(0, 0.35, 0.18), SCNVector3(0, -0.20, 0.15), SCNVector3(0.12, -0.85, 0.16), SCNVector3(0.14, -1.38, 0.16)],
            [SCNVector3(-0.30, 1.16, 0.12), SCNVector3(-0.42, 0.78, 0.14), SCNVector3(-0.50, 0.20, 0.13), SCNVector3(-0.44, -0.20, 0.12)],
            [SCNVector3(0.30, 1.16, 0.12), SCNVector3(0.42, 0.78, 0.14), SCNVector3(0.50, 0.20, 0.13), SCNVector3(0.44, -0.20, 0.12)],
            [SCNVector3(0.18, 1.38, -0.15), SCNVector3(0.18, 0.80, -0.18), SCNVector3(0.18, 0.20, -0.18), SCNVector3(0.18, -0.45, -0.15), SCNVector3(0.18, -1.30, -0.10)]
        ]
        for path in paths {
            for i in 0..<(path.count - 1) {
                rod(meridians, "meridian", path[i], path[i + 1], 0.010, meridianGold, alpha: 0.92, glow: meridianGold)
            }
        }
        for point in Acupoint.catalog {
            let n = SCNNode(geometry: SCNSphere(radius: 0.032))
            n.name = point.id
            n.position = point.position
            n.geometry?.materials = [material(.systemYellow, emission: .systemYellow)]
            let glow = SCNNode(geometry: SCNSphere(radius: 0.062))
            glow.geometry?.materials = [material(.systemYellow, alpha: 0.16, emission: .systemYellow, writesDepth: false)]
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
        node.position = SCNVector3(0.85, 0.32, 5.35)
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
        rim.light?.intensity = 420
        rim.position = SCNVector3(-3, 1, -3)
        scene.rootNode.addChildNode(rim)

        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 320
        scene.rootNode.addChildNode(fill)
    }
}
