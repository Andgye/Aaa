import SceneKit
import UIKit

final class AnatomyScene {
    let scene = SCNScene()
    private let body = SCNNode()
    private let bones = SCNNode()
    private let organs = SCNNode()
    private let meridians = SCNNode()
    private let points = SCNNode()
    private weak var cameraNode: SCNNode?

    init() {
        scene.background.contents = UIColor(red:0.015,green:0.035,blue:0.075,alpha:1)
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

    func setLayers(bodyVisible: Bool, bonesVisible: Bool, organsVisible: Bool, meridiansVisible: Bool) {
        body.isHidden = !bodyVisible
        bones.isHidden = !bonesVisible
        organs.isHidden = !organsVisible
        meridians.isHidden = !meridiansVisible
        points.isHidden = !meridiansVisible
    }

    func showFront() { moveCamera(to: SCNVector3(0, 0.28, 5.4)) }
    func showBack() { moveCamera(to: SCNVector3(0, 0.28, -5.4)) }
    func showLeft() { moveCamera(to: SCNVector3(-5.4, 0.28, 0)) }
    func showRight() { moveCamera(to: SCNVector3(5.4, 0.28, 0)) }

    private func moveCamera(to position: SCNVector3) {
        guard let cameraNode = cameraNode else { return }
        let move = SCNAction.move(to: position, duration: 0.35)
        move.timingMode = .easeInEaseOut
        cameraNode.runAction(move)
        cameraNode.runAction(SCNAction.rotateTo(x: 0, y: 0, z: 0, duration: 0))
        cameraNode.look(at: SCNVector3(0, 0.22, 0))
    }

    private func material(_ color: UIColor, alpha: CGFloat = 1, emission: UIColor = .black, roughness: CGFloat = 0.5) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.emission.contents = emission
        m.transparency = alpha
        m.lightingModel = .physicallyBased
        m.roughness.contents = roughness
        return m
    }

    private func ellipsoid(_ parent: SCNNode, _ name: String, _ position: SCNVector3, _ scale: SCNVector3, _ color: UIColor, alpha: CGFloat = 1, glow: UIColor = .black) {
        let n = SCNNode(geometry: SCNSphere(radius: 1))
        n.name = name
        n.position = position
        n.scale = scale
        n.geometry?.materials = [material(color, alpha: alpha, emission: glow)]
        parent.addChildNode(n)
    }

    private func rod(_ parent: SCNNode, _ name: String, _ a: SCNVector3, _ b: SCNVector3, _ radius: CGFloat, _ color: UIColor, alpha: CGFloat = 1) {
        let d = SCNVector3(b.x-a.x,b.y-a.y,b.z-a.z)
        let length = CGFloat(sqrt(d.x*d.x+d.y*d.y+d.z*d.z))
        let n = SCNNode(geometry: SCNCylinder(radius: radius, height: length))
        n.name = name
        n.position = SCNVector3((a.x+b.x)/2,(a.y+b.y)/2,(a.z+b.z)/2)
        n.look(at: b, up: SCNVector3(0,1,0), localFront: SCNVector3(0,1,0))
        n.geometry?.materials = [material(color, alpha: alpha, emission: color.withAlphaComponent(0.25))]
        parent.addChildNode(n)
    }

    private func buildBody() {
        let cyan = UIColor(red:0.10,green:0.76,blue:0.94,alpha:1)
        ellipsoid(body,"head",SCNVector3(0,1.65,0),SCNVector3(0.19,0.25,0.16),cyan,alpha:0.16,glow:cyan)
        ellipsoid(body,"neck",SCNVector3(0,1.34,0),SCNVector3(0.09,0.16,0.09),cyan,alpha:0.14)
        ellipsoid(body,"thorax",SCNVector3(0,1.00,0),SCNVector3(0.36,0.43,0.19),cyan,alpha:0.13,glow:cyan)
        ellipsoid(body,"abdomen",SCNVector3(0,0.48,0),SCNVector3(0.29,0.34,0.16),cyan,alpha:0.13,glow:cyan)
        ellipsoid(body,"pelvis",SCNVector3(0,0.08,0),SCNVector3(0.31,0.18,0.17),cyan,alpha:0.18)
        for side: Float in [-1,1] {
            rod(body,"upperArm",SCNVector3(side*0.34,1.18,0),SCNVector3(side*0.49,0.67,0),0.085,cyan,alpha:0.18)
            rod(body,"forearm",SCNVector3(side*0.49,0.67,0),SCNVector3(side*0.55,0.20,0.02),0.065,cyan,alpha:0.18)
            ellipsoid(body,"hand",SCNVector3(side*0.56,0.08,0.03),SCNVector3(0.08,0.13,0.055),cyan,alpha:0.18)
            rod(body,"thigh",SCNVector3(side*0.16,0.0,0),SCNVector3(side*0.20,-0.67,0),0.12,cyan,alpha:0.18)
            rod(body,"shin",SCNVector3(side*0.20,-0.67,0),SCNVector3(side*0.21,-1.34,0.03),0.085,cyan,alpha:0.18)
            ellipsoid(body,"foot",SCNVector3(side*0.21,-1.40,0.13),SCNVector3(0.10,0.07,0.20),cyan,alpha:0.18)
        }
    }

    private func buildBones() {
        let ivory = UIColor(red:0.88,green:0.88,blue:0.78,alpha:1)
        rod(bones,"spine",SCNVector3(0,1.35,-0.10),SCNVector3(0,0.10,-0.10),0.045,ivory)
        for i in 0..<7 {
            let y = Float(1.28 - Double(i)*0.075)
            rod(bones,"ribL",SCNVector3(0,y,-0.04),SCNVector3(-0.28,y-0.04,0.02),0.018,ivory)
            rod(bones,"ribR",SCNVector3(0,y,-0.04),SCNVector3(0.28,y-0.04,0.02),0.018,ivory)
        }
        ellipsoid(bones,"skull",SCNVector3(0,1.65,-0.01),SCNVector3(0.15,0.20,0.13),ivory,alpha:0.72)
        for side: Float in [-1,1] {
            rod(bones,"humerus",SCNVector3(side*0.34,1.17,-0.01),SCNVector3(side*0.49,0.68,-0.01),0.035,ivory)
            rod(bones,"radius",SCNVector3(side*0.49,0.67,-0.01),SCNVector3(side*0.55,0.21,-0.01),0.022,ivory)
            rod(bones,"femur",SCNVector3(side*0.16,0.0,-0.02),SCNVector3(side*0.20,-0.66,-0.02),0.055,ivory)
            rod(bones,"tibia",SCNVector3(side*0.20,-0.68,-0.02),SCNVector3(side*0.21,-1.32,-0.02),0.035,ivory)
        }
    }

    private func buildOrgans() {
        ellipsoid(organs,"heart",SCNVector3(-0.10,1.10,0.18),SCNVector3(0.10,0.14,0.09),UIColor.systemPink,alpha:0.95,glow:.systemPink)
        ellipsoid(organs,"rightLung",SCNVector3(0.16,1.10,0.10),SCNVector3(0.13,0.22,0.075),UIColor.systemTeal,alpha:0.75)
        ellipsoid(organs,"leftLung",SCNVector3(-0.20,1.10,0.10),SCNVector3(0.11,0.22,0.075),UIColor.systemTeal,alpha:0.75)
        ellipsoid(organs,"liver",SCNVector3(0.13,0.72,0.14),SCNVector3(0.18,0.10,0.07),UIColor.systemOrange,alpha:0.9)
        ellipsoid(organs,"stomach",SCNVector3(-0.13,0.69,0.14),SCNVector3(0.10,0.14,0.07),UIColor.systemYellow,alpha:0.9)
        ellipsoid(organs,"leftKidney",SCNVector3(-0.20,0.42,-0.04),SCNVector3(0.07,0.11,0.06),UIColor.systemRed,alpha:0.9)
        ellipsoid(organs,"rightKidney",SCNVector3(0.20,0.42,-0.04),SCNVector3(0.07,0.11,0.06),UIColor.systemRed,alpha:0.9)
        ellipsoid(organs,"intestine",SCNVector3(0,0.32,0.12),SCNVector3(0.18,0.13,0.05),UIColor.systemGreen,alpha:0.8)
    }

    private func buildMeridians() {
        let paths: [[SCNVector3]] = [
            [SCNVector3(0,1.78,0.16),SCNVector3(0,1.35,0.20),SCNVector3(0,0.80,0.20),SCNVector3(0,0.35,0.18),SCNVector3(0,-0.20,0.15),SCNVector3(0.12,-0.85,0.16),SCNVector3(0.14,-1.38,0.16)],
            [SCNVector3(-0.30,1.16,0.12),SCNVector3(-0.42,0.78,0.14),SCNVector3(-0.50,0.20,0.13),SCNVector3(-0.44,-0.20,0.12)],
            [SCNVector3(0.30,1.16,0.12),SCNVector3(0.42,0.78,0.14),SCNVector3(0.50,0.20,0.13),SCNVector3(0.44,-0.20,0.12)],
            [SCNVector3(0.18,1.38,-0.15),SCNVector3(0.18,0.80,-0.18),SCNVector3(0.18,0.20,-0.18),SCNVector3(0.18,-0.45,-0.15),SCNVector3(0.18,-1.30,-0.10)]
        ]
        for path in paths {
            for i in 0..<(path.count-1) {
                rod(meridians,"meridian",path[i],path[i+1],0.012,UIColor.cyan)
            }
        }
        for point in Acupoint.catalog {
            let n = SCNNode(geometry:SCNSphere(radius:0.035))
            n.name = point.id
            n.position = point.position
            n.geometry?.materials = [material(.systemYellow,emission:.systemYellow)]
            let glow = SCNNode(geometry:SCNSphere(radius:0.06))
            glow.geometry?.materials = [material(.systemYellow,alpha:0.18,emission:.systemYellow)]
            n.addChildNode(glow)
            points.addChildNode(n)
        }
    }

    private func addLighting() {
        let camera = SCNCamera()
        camera.fieldOfView = 42
        let node = SCNNode()
        node.camera = camera
        node.position = SCNVector3(0,0.28,5.4)
        node.look(at: SCNVector3(0,0.22,0))
        cameraNode = node
        scene.rootNode.addChildNode(node)
        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .omni
        key.light?.intensity = 900
        key.position = SCNVector3(2,3,4)
        scene.rootNode.addChildNode(key)
        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .ambient
        fill.light?.intensity = 350
        scene.rootNode.addChildNode(fill)
    }
}