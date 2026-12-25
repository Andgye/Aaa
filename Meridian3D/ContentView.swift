import SwiftUI

struct ContentView: View {
    @State private var anatomy = AnatomyScene()
    @State private var selectedID = "ST36"
    @State private var bodyLayer = true
    @State private var boneLayer = true
    @State private var organLayer = true
    @State private var meridianLayer = true
    @State private var query = ""

    private var selectedPoint: Acupoint { Acupoint.catalog.first(where: {$0.id == selectedID}) ?? Acupoint.catalog[0] }
    private var filteredPoints: [Acupoint] {
        guard !query.isEmpty else { return Acupoint.catalog }
        return Acupoint.catalog.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.code.localizedCaseInsensitiveContains(query) || $0.meridian.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color(red:0.018,green:0.035,blue:0.075).ignoresSafeArea()
                ScrollView {
                    VStack(alignment:.leading,spacing:16) {
                        header
                        SceneHost(anatomy: anatomy) { selectedID = $0 }
                            .frame(height:390)
                            .clipShape(RoundedRectangle(cornerRadius:22))
                            .overlay(alignment:.topLeading) {
                                Text("3D INTERACTIVE • 拖动旋转 / 双指缩放")
                                    .font(.system(size:10,weight:.bold,design:.rounded)).tracking(1.2)
                                    .padding(10).background(.black.opacity(0.45),in:Capsule()).padding(12)
                            }
                            .overlay(alignment:.bottomTrailing) {
                                Text("示意模型 · 非临床解剖数据").font(.system(size:10,weight:.medium))
                                    .padding(8).background(.black.opacity(0.55),in:Capsule()).padding(10)
                            }
                        cameraPanel
                        layerPanel
                        pointPanel
                        referencePanel
                        disclaimer
                    }.padding(16)
                }
            }.preferredColorScheme(.dark).navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .onChange(of: bodyLayer) { _ in updateLayers() }
        .onChange(of: boneLayer) { _ in updateLayers() }
        .onChange(of: organLayer) { _ in updateLayers() }
        .onChange(of: meridianLayer) { _ in updateLayers() }
        .onAppear { updateLayers() }
    }

    private var header: some View {
        HStack {
            VStack(alignment:.leading,spacing:4) {
                Text("MERIDIAN 3D").font(.system(size:12,weight:.black,design:.rounded)).tracking(3).foregroundColor(.cyan)
                Text("经络 · 数字人体").font(.system(size:26,weight:.bold,design:.rounded))
                Text("传统经络知识的三维交互探索").font(.system(size:12)).foregroundColor(.white.opacity(0.55))
            }
            Spacer()
            Image(systemName:"waveform.path.ecg").font(.system(size:28,weight:.light)).foregroundColor(.cyan)
        }.foregroundColor(.white)
    }

    private var cameraPanel: some View {
        HStack(spacing:8) {
            cameraButton("正面","viewfinder") { anatomy.showFront() }
            cameraButton("背面","arrow.uturn.backward") { anatomy.showBack() }
            cameraButton("左侧","arrow.left") { anatomy.showLeft() }
            cameraButton("右侧","arrow.right") { anatomy.showRight() }
        }
        .padding(10)
        .background(Color.white.opacity(0.055),in:RoundedRectangle(cornerRadius:16))
    }

    private func cameraButton(_ title:String,_ icon:String,action:@escaping () -> Void) -> some View {
        Button(action:action) {
            VStack(spacing:5) {
                Image(systemName:icon).font(.system(size:14,weight:.semibold))
                Text(title).font(.system(size:11,weight:.semibold))
            }
            .foregroundColor(.cyan)
            .frame(maxWidth:.infinity)
            .padding(.vertical,8)
            .background(Color.cyan.opacity(0.08),in:RoundedRectangle(cornerRadius:11))
        }
        .buttonStyle(.plain)
    }

    private var layerPanel: some View {
        VStack(alignment:.leading,spacing:12) {
            sectionTitle("人体图层","LAYERS")
            LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:10) {
                layerToggle("全息轮廓",icon:"person.fill",value:$bodyLayer,color:.cyan)
                layerToggle("骨骼示意",icon:"figure.stand",value:$boneLayer,color:.white)
                layerToggle("脏器示意",icon:"heart.fill",value:$organLayer,color:.orange)
                layerToggle("经络穴位",icon:"point.topleft.down.curvedto.point.bottomright.up",value:$meridianLayer,color:.yellow)
            }
            Text("模型由程序化几何体构成，用于交互与空间关系演示；不代表经临床验证的解剖结构。")
                .font(.system(size:11)).foregroundColor(.white.opacity(0.48))
        }.padding(15).background(Color.white.opacity(0.055),in:RoundedRectangle(cornerRadius:18))
    }

    private func layerToggle(_ title:String,icon:String,value:Binding<Bool>,color:Color) -> some View {
        Toggle(isOn:value) { Label(title,systemImage:icon).font(.system(size:12,weight:.semibold)).foregroundColor(color) }
            .toggleStyle(SwitchToggleStyle(tint:.cyan))
    }

    private var pointPanel: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack { sectionTitle("穴位知识库","ACUPOINTS"); Spacer(); Text("\(Acupoint.catalog.count) 个示例").font(.caption2).foregroundColor(.cyan) }
            HStack {
                Image(systemName:"magnifyingglass").foregroundColor(.cyan)
                TextField("搜索穴位、编号或经络",text:$query).font(.system(size:13))
            }.padding(11).background(Color.black.opacity(0.24),in:RoundedRectangle(cornerRadius:12))
            ScrollView(.horizontal,showsIndicators:false) {
                HStack(spacing:8) {
                    ForEach(filteredPoints) { point in
                        Button { selectedID = point.id } label: {
                            VStack(spacing:3) {
                                Text(point.name).font(.system(size:13,weight:.bold))
                                Text(point.code).font(.system(size:9,weight:.medium)).opacity(0.65)
                            }
                            .foregroundColor(selectedID == point.id ? .black : .white)
                            .padding(.horizontal,13).padding(.vertical,9)
                            .background(selectedID == point.id ? Color.cyan : Color.white.opacity(0.08),in:RoundedRectangle(cornerRadius:12))
                        }
                    }
                }
            }
            VStack(alignment:.leading,spacing:9) {
                HStack {
                    Text(selectedPoint.name).font(.system(size:23,weight:.bold))
                    Text(selectedPoint.code).font(.system(size:11,weight:.bold)).foregroundColor(.cyan).padding(5).background(.cyan.opacity(0.12),in:Capsule())
                    Spacer()
                }
                Text(selectedPoint.meridian).font(.system(size:12,weight:.semibold)).foregroundColor(.cyan)
                infoRow("传统定位",selectedPoint.location)
                infoRow("传统应用",selectedPoint.traditionalUse)
                infoRow("注意事项",selectedPoint.caution)
            }.padding(14).background(Color.cyan.opacity(0.07),in:RoundedRectangle(cornerRadius:14))
        }.padding(15).background(Color.white.opacity(0.055),in:RoundedRectangle(cornerRadius:18))
    }

    private var referencePanel: some View {
        VStack(alignment:.leading,spacing:10) {
            sectionTitle("疼痛与传统理论","REFERENCE")
            Text("可将身体不适部位作为学习入口，了解传统经络理论中常见的相关讨论。当前版本仅展示穴位资料，不进行病因推断、自动诊断或治疗推荐。")
                .font(.system(size:12)).foregroundColor(.white.opacity(0.72)).fixedSize(horizontal:false,vertical:true)
            HStack(spacing:8) {
                Label("经络理论",systemImage:"book.closed").font(.system(size:11,weight:.semibold))
                Label("辨证讨论",systemImage:"text.book.closed").font(.system(size:11,weight:.semibold))
                Label("安全提示",systemImage:"cross.case").font(.system(size:11,weight:.semibold))
            }.foregroundColor(.cyan)
        }.padding(15).background(Color.white.opacity(0.055),in:RoundedRectangle(cornerRadius:18))
    }

    private var disclaimer: some View {
        Text("重要说明：本应用是传统文化与三维交互学习工具，不是医疗器械或诊疗服务。穴位定位为文字学习参考，三维点位未经人体测量校准；疼痛部位与经络对应不等于现代医学诊断。请勿据此自行针刺、艾灸或延误就医。")
            .font(.system(size:11)).foregroundColor(.white.opacity(0.55)).padding(.horizontal,3).padding(.bottom,18)
    }

    private func sectionTitle(_ title:String,_ english:String) -> some View {
        VStack(alignment:.leading,spacing:2) {
            Text(english).font(.system(size:9,weight:.black,design:.rounded)).tracking(2).foregroundColor(.cyan.opacity(0.7))
            Text(title).font(.system(size:17,weight:.bold))
        }.foregroundColor(.white)
    }

    private func infoRow(_ title:String,_ detail:String) -> some View {
        VStack(alignment:.leading,spacing:3) {
            Text(title).font(.system(size:11,weight:.bold)).foregroundColor(.white.opacity(0.52))
            Text(detail).font(.system(size:12)).foregroundColor(.white.opacity(0.88)).fixedSize(horizontal:false,vertical:true)
        }
    }

    private func updateLayers() {
        anatomy.setLayers(bodyVisible:bodyLayer,bonesVisible:boneLayer,organsVisible:organLayer,meridiansVisible:meridianLayer)
    }
}