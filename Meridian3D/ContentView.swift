import SwiftUI
import SceneKit

struct ContentView: View {
    @State private var hologram = true
    var body: some View {
        NavigationView {
            VStack(spacing: 14) {
                HStack {
                    Text("MERIDIAN 3D").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(2)
                    Spacer()
                    Text("iOS 16").font(.caption).foregroundColor(.secondary)
                }.padding(.horizontal)
                SceneView(scene: HumanScene.make(hologram: hologram), options: [.allowsCameraControl, .autoenablesDefaultLighting])
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal)
                Picker("显示模式", selection: $hologram) {
                    Text("全息演示").tag(true)
                    Text("结构占位").tag(false)
                }.pickerStyle(.segmented).padding(.horizontal)
                Text("当前为交互演示模型，非医学解剖模型；穴位坐标尚未校准。不可用于诊断、治疗或自行针刺。")
                    .font(.footnote).foregroundColor(.secondary).multilineTextAlignment(.center).padding()
            }
            .background(Color(red: 0.035, green: 0.055, blue: 0.10))
            .preferredColorScheme(.dark)
            .navigationBarHidden(true)
        }
    }
}

enum HumanScene {
    static func make(hologram: Bool) -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor(red: 0.02, green: 0.04, blue: 0.09, alpha: 1)
        let material = SCNMaterial()
        material.diffuse.contents = hologram ? UIColor.cyan.withAlphaComponent(0.22) : UIColor.systemGray
        material.emission.contents = hologram ? UIColor.cyan.withAlphaComponent(0.55) : UIColor.black
        material.transparency = hologram ? 0.75 : 1
        func sphere(_ radius: CGFloat, _ x: Float, _ y: Float, _ z: Float) {
            let node = SCNNode(geometry: SCNSphere(radius: radius))
            node.geometry?.materials = [material]
            node.position = SCNVector3(x,y,z)
            scene.rootNode.addChildNode(node)
        }
        func limb(_ a: SCNVector3, _ b: SCNVector3, _ radius: CGFloat) {
            let v = SCNVector3(b.x-a.x,b.y-a.y,b.z-a.z)
            let length = CGFloat(sqrt(v.x*v.x+v.y*v.y+v.z*v.z))
            let node = SCNNode(geometry: SCNCylinder(radius: radius, height: length))
            node.geometry?.materials = [material]
            node.position = SCNVector3((a.x+b.x)/2,(a.y+b.y)/2,(a.z+b.z)/2)
            node.look(at: b, up: scene.rootNode.worldUp, localFront: SCNVector3(0,1,0))
            scene.rootNode.addChildNode(node)
        }
        sphere(0.19,0,1.65,0)
        sphere(0.28,0,1.12,0)
        sphere(0.22,0,0.62,0)
        limb(SCNVector3(0,1.12,0),SCNVector3(-0.42,0.48,0),0.09)
        limb(SCNVector3(0,1.12,0),SCNVector3(0.42,0.48,0),0.09)
        limb(SCNVector3(0,0.62,0),SCNVector3(-0.18,-0.35,0),0.11)
        limb(SCNVector3(0,0.62,0),SCNVector3(0.18,-0.35,0),0.11)
        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0,0.65,4.3)
        scene.rootNode.addChildNode(cameraNode)
        let light = SCNNode()
        light.light = SCNLight()
        light.light?.type = .omni
        light.position = SCNVector3(2,3,4)
        scene.rootNode.addChildNode(light)
        return scene
    }
}
