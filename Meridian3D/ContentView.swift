import SwiftUI

struct ContentView: View {
    @State private var anatomy = AnatomyScene()
    @State private var mode: ViewMode = .hologram
    @State private var selectedID = "ST36"
    @State private var skinLayer = true
    @State private var boneLayer = false
    @State private var muscleLayer = false
    @State private var organLayer = true
    @State private var vesselLayer = true
    @State private var nerveLayer = false
    @State private var selectedSex: AnatomySex = .male
    @State private var modelStatus = "正在准备高清人体模型…"
    @State private var query = ""

    private var selectedPoint: Acupoint { Acupoint.catalog.first(where: { $0.id == selectedID }) ?? Acupoint.catalog[0] }
    private var filteredPoints: [Acupoint] {
        guard !query.isEmpty else { return Acupoint.catalog }
        return Acupoint.catalog.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.code.localizedCaseInsensitiveContains(query) ||
            $0.meridian.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.012, green: 0.028, blue: 0.062).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header
                        modeSelector
                        SceneHost(anatomy: anatomy) { id in
                            selectedID = id
                            if mode != .hologram { switchMode(.hologram) }
                        }
                        .frame(height: 430)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .overlay(alignment: .topLeading) {
                            Text(mode == .hologram ? "HOLOGRAM MODE • 全息数字人体" : "ANATOMY MODE • 真实解剖结构")
                                .font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.0)
                                .padding(10).background(.black.opacity(0.5), in: Capsule()).padding(12)
                        }
                        .overlay(alignment: .bottomTrailing) {
                            Text("真实解剖资产 · 教育可视化用途").font(.system(size: 10, weight: .medium))
                                .padding(8).background(.black.opacity(0.55), in: Capsule()).padding(10)
                        }
                        Text(modelStatus).font(.system(size: 11, weight: .semibold)).foregroundColor(.cyan).frame(maxWidth: .infinity, alignment: .leading)
                        sexSelector
                        cameraPanel
                        layerPanel
                        if mode == .hologram {
                            pointPanel
                            referencePanel
                        } else {
                            skeletonPanel
                        }
                        disclaimer
                    }.padding(16)
                }
            }.preferredColorScheme(.dark).navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .onChange(of: skinLayer) { _ in updateLayers() }
        .onChange(of: boneLayer) { _ in updateLayers() }
        .onChange(of: muscleLayer) { _ in updateLayers() }
        .onChange(of: organLayer) { _ in updateLayers() }
        .onChange(of: vesselLayer) { _ in updateLayers() }
        .onChange(of: nerveLayer) { _ in updateLayers() }
        .onChange(of: selectedSex) { newSex in anatomy.setSex(newSex) }
        .onAppear {
            anatomy.onModelStatusChanged = { status in modelStatus = status }
            anatomy.setMode(mode)
            updateLayers()
        }
    }

    // MARK: - Header & Mode Switch

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("MERIDIAN 3D").font(.system(size: 12, weight: .black, design: .rounded)).tracking(3).foregroundColor(.cyan)
                Text("经络 · 数字人体").font(.system(size: 26, weight: .bold, design: .rounded))
                Text("全息经络与人体骨骼三维探索").font(.system(size: 12)).foregroundColor(.white.opacity(0.55))
            }
            Spacer()
            Image(systemName: "waveform.path.ecg").font(.system(size: 28, weight: .light)).foregroundColor(.cyan)
        }.foregroundColor(.white)
    }

    private var modeSelector: some View {
        HStack(spacing: 10) {
            modeButton("全息数字人", subtitle: "HOLOGRAM", icon: "sparkles", active: mode == .hologram, tint: .cyan) {
                switchMode(.hologram)
            }
            modeButton("真实解剖", subtitle: "ANATOMY", icon: "figure.stand", active: mode == .anatomy, tint: .yellow) {
                switchMode(.anatomy)
            }
        }
    }

    private func modeButton(_ title: String, subtitle: String, icon: String, active: Bool, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(active ? tint : .white.opacity(0.55))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 14, weight: .bold)).foregroundColor(active ? .white : .white.opacity(0.65))
                    Text(subtitle).font(.system(size: 9, weight: .black, design: .rounded)).tracking(1.5)
                        .foregroundColor(active ? tint : .white.opacity(0.35))
                }
                Spacer()
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(active ? tint.opacity(0.16) : Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(active ? tint.opacity(0.75) : Color.white.opacity(0.08), lineWidth: active ? 1.5 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func switchMode(_ newMode: ViewMode) {
        mode = newMode
        let anatomyMode = (newMode == .anatomy)
        skinLayer = !anatomyMode
        boneLayer = anatomyMode
        muscleLayer = anatomyMode
        organLayer = true
        vesselLayer = !anatomyMode
        nerveLayer = false
        anatomy.setMode(newMode)
        updateLayers()
    }

    private var sexSelector: some View {
        HStack(spacing: 8) {
            Text("人体模型").font(.system(size: 12, weight: .bold)).foregroundColor(.white.opacity(0.65))
            Spacer()
            ForEach(AnatomySex.allCases, id: \.self) { sex in
                Button { selectedSex = sex } label: {
                    Text(sex.title).font(.system(size: 12, weight: .bold))
                        .foregroundColor(selectedSex == sex ? .black : .white)
                        .padding(.horizontal, 15).padding(.vertical, 8)
                        .background(selectedSex == sex ? Color.cyan : Color.white.opacity(0.08), in: Capsule())
                }.buttonStyle(.plain)
            }
        }.padding(12).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Camera & Layers

    private var cameraPanel: some View {
        HStack(spacing: 8) {
            cameraButton("正面", "viewfinder") { anatomy.showFront() }
            cameraButton("背面", "arrow.uturn.backward") { anatomy.showBack() }
            cameraButton("左侧", "arrow.left") { anatomy.showLeft() }
            cameraButton("右侧", "arrow.right") { anatomy.showRight() }
        }
        .padding(10)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
    }

    private func cameraButton(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 14, weight: .semibold))
                Text(title).font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(.cyan)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color.cyan.opacity(0.08), in: RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(.plain)
    }

    private var layerPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("人体图层", "LAYERS")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                layerToggle("皮肤", icon: "person.fill", value: $skinLayer, color: .cyan)
                layerToggle("骨骼", icon: "figure.stand", value: $boneLayer, color: .yellow)
                layerToggle("肌肉", icon: "figure.arms.open", value: $muscleLayer, color: .orange)
                layerToggle("五脏六腑", icon: "heart.fill", value: $organLayer, color: .pink)
                layerToggle("血管", icon: "point.3.connected.trianglepath.dotted", value: $vesselLayer, color: .red)
                layerToggle("神经", icon: "brain.head.profile", value: $nerveLayer, color: .purple)
            }
            Text("采用独立命名的高精度解剖网格；经络与穴位层将在完成标准坐标配准后叠加，避免错误定位。")
                .font(.system(size: 11)).foregroundColor(.white.opacity(0.48))
        }.padding(15).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private func layerToggle(_ title: String, icon: String, value: Binding<Bool>, color: Color) -> some View {
        Toggle(isOn: value) {
            Label(title, systemImage: icon).font(.system(size: 11, weight: .semibold)).foregroundColor(color)
        }
        .toggleStyle(SwitchToggleStyle(tint: .cyan))
    }

    // MARK: - Meridian Mode Panels

    private var pointPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionTitle("穴位知识库", "ACUPOINTS")
                Spacer()
                Text("\(Acupoint.catalog.count) 个常用穴").font(.caption2).foregroundColor(.cyan)
            }
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(.cyan)
                TextField("搜索穴位、编号或经络", text: $query).font(.system(size: 13))
            }.padding(11).background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 12))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filteredPoints) { point in
                        Button { selectedID = point.id } label: {
                            VStack(spacing: 3) {
                                Text(point.name).font(.system(size: 13, weight: .bold))
                                Text(point.code).font(.system(size: 9, weight: .medium)).opacity(0.65)
                            }
                            .foregroundColor(selectedID == point.id ? .black : .white)
                            .padding(.horizontal, 13).padding(.vertical, 9)
                            .background(selectedID == point.id ? Color.cyan : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text(selectedPoint.name).font(.system(size: 23, weight: .bold))
                    Text(selectedPoint.code).font(.system(size: 11, weight: .bold)).foregroundColor(.cyan)
                        .padding(5).background(.cyan.opacity(0.12), in: Capsule())
                    Spacer()
                }
                Text(selectedPoint.meridian).font(.system(size: 12, weight: .semibold)).foregroundColor(.cyan)
                infoRow("传统定位", selectedPoint.location)
                infoRow("传统应用", selectedPoint.traditionalUse)
                if let classical = selectedPoint.classicalText {
                    infoRow("经典原文", classical)
                }
                infoRow("现代说明", selectedPoint.modernNote)
                infoRow("注意事项", selectedPoint.caution)
                infoRow("资料出处", selectedPoint.source)
            }.padding(14).background(Color.cyan.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
            Text("资料版本：\(Acupoint.datasetVersion) · 原文与现代解释分列，未经专家审校与临床校准。")
                .font(.system(size: 10)).foregroundColor(.white.opacity(0.45))
        }.padding(15).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private var referencePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("疼痛与传统理论", "REFERENCE")
            Text("可将身体不适部位作为学习入口，了解传统经络理论中常见的相关讨论。当前版本仅展示穴位资料，不进行病因推断、自动诊断或治疗推荐。")
                .font(.system(size: 12)).foregroundColor(.white.opacity(0.72)).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Label("经络理论", systemImage: "book.closed").font(.system(size: 11, weight: .semibold))
                Label("辨证讨论", systemImage: "text.book.closed").font(.system(size: 11, weight: .semibold))
                Label("安全提示", systemImage: "cross.case").font(.system(size: 11, weight: .semibold))
            }.foregroundColor(.cyan)
        }.padding(15).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    // MARK: - Skeleton Mode Panel

    private var skeletonPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("真实解剖结构", "ANATOMY ATLAS")
            Text("当前显示经授权的高精度人体解剖模型，可分别查看骨骼、肌肉、器官、血管与神经。点击图层开关即可独立显隐；模型用于教育与可视化，不用于诊断。")
                .font(.system(size: 12)).foregroundColor(.white.opacity(0.72)).fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 8) {
                skeletonRow("颅骨与下颌", "person.crop.circle", "头颅与下颌骨示意")
                skeletonRow("分段脊柱", "chevron.up", "颈椎 7 节 · 胸椎 12 节 · 腰椎 5 节 · 骶骨")
                skeletonRow("胸廓与肋骨", "heart.fill", "12 对肋骨 · 胸骨 · 锁骨 · 肩胛骨")
                skeletonRow("骨盆", "square.grid.2x2", "髂骨 · 耻骨 · 坐骨与骶骨连接")
                skeletonRow("四肢与关节", "figure.walk", "肱尺桡骨 · 股胫腓骨 · 手足骨与关节高亮")
            }
        }.padding(15).background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 18))
    }

    private func skeletonRow(_ title: String, _ icon: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundColor(.yellow).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                Text(detail).font(.system(size: 11)).foregroundColor(.white.opacity(0.58))
            }
            Spacer()
        }.padding(10).background(Color.yellow.opacity(0.06), in: RoundedRectangle(cornerRadius: 11))
    }

    // MARK: - Common

    private var disclaimer: some View {
        Text("解剖模型来源：BodyParts3D © DBCLS（CC BY 4.0）、Human Reference Atlas / HuBMAP（CC BY 4.0）、MakeHuman（CC0），由 open-anatomy-3d 整合修改（CC BY 4.0）。本应用用于教育与可视化，不用于诊断或治疗。穴位三维坐标将在完成标准资料与模型表面校准后才开放显示。")
            .font(.system(size: 11)).foregroundColor(.white.opacity(0.55)).padding(.horizontal, 3).padding(.bottom, 18)
    }

    private func sectionTitle(_ title: String, _ english: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(english).font(.system(size: 9, weight: .black, design: .rounded)).tracking(2).foregroundColor(.cyan.opacity(0.7))
            Text(title).font(.system(size: 17, weight: .bold))
        }.foregroundColor(.white)
    }

    private func infoRow(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 11, weight: .bold)).foregroundColor(.white.opacity(0.52))
            Text(detail).font(.system(size: 12)).foregroundColor(.white.opacity(0.88)).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func updateLayers() {
        anatomy.setLayers(
            skin: skinLayer,
            skeleton: boneLayer,
            muscles: muscleLayer,
            organs: organLayer,
            vessels: vesselLayer,
            nerves: nerveLayer
        )
    }
}
