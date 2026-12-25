import SwiftUI

private enum HomeTab: String, CaseIterable {
    case home = "首页"
    case meridian = "经络"
    case acupoint = "穴位"
    case profile = "我的"

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .meridian: return "bolt.circle"
        case .acupoint: return "circle.fill"
        case .profile: return "person.fill"
        }
    }
}

struct ContentView: View {
    @State private var anatomy = AnatomyScene()
    @State private var mode: ViewMode = .holo
    @State private var selectedID = "LI4"
    @State private var visibleMeridians: Set<String> = Set(MeridianGroup.catalog.map { $0.code })
    @State private var showMeridianPanel = true
    @State private var bodyLayer = true
    @State private var boneLayer = false
    @State private var muscleLayer = false
    @State private var organLayer = true
    @State private var vesselLayer = true
    @State private var nerveLayer = false
    @State private var autoRotating = false
    @State private var immersive = false
    @State private var showLeftPanel = true
    @State private var showRightPanel = true
    @State private var activeTab: HomeTab = .home
    @State private var showDetail = false
    @State private var query = ""
    @State private var selectedSex: AnatomySex = .male
    @State private var modelStatus = "正在准备高清人体模型…"

    private var selectedPoint: Acupoint {
        Acupoint.catalog.first(where: { $0.id == selectedID }) ?? Acupoint.catalog[0]
    }
    private var filteredPoints: [Acupoint] {
        guard !query.isEmpty else { return Acupoint.catalog }
        return Acupoint.catalog.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.code.localizedCaseInsensitiveContains(query) ||
            $0.meridian.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        ZStack {
            backgroundGradient
            SceneHost(anatomy: anatomy) { id in
                selectedID = id
                if mode != .holo { switchMode(.holo) }
                anatomy.highlight(pointID: id)
            }
            .ignoresSafeArea()

            if immersive {
                VStack {
                    HStack { Spacer(); exitImmersiveButton }
                    Spacer()
                }.padding(16)
            } else {
                GeometryReader { geo in
                    let wide = geo.size.width >= 680
                    VStack(spacing: 0) {
                        topBar(wide: wide)
                        if wide {
                            HStack(alignment: .top, spacing: 12) {
                                if showLeftPanel { wideLeftMenu }
                                Spacer(minLength: 0)
                                if showRightPanel { wideRightPanel }
                            }
                            .padding(.horizontal, 18)
                            Spacer()
                            HStack(alignment: .bottom, spacing: 14) {
                                pointCard
                                Spacer()
                                toolStack
                            }.padding(.horizontal, 18).padding(.bottom, 10)
                        } else {
                            compactModeBar
                            Spacer()
                            HStack(alignment: .bottom, spacing: 8) {
                                pointCard
                                toolStack
                            }.padding(.horizontal, 12).padding(.bottom, 8)
                        }
                        if activeTab != .home {
                            drawer
                        }
                        tabBar
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showDetail) { detailSheet }
        .onAppear {
            anatomy.onModelStatusChanged = { modelStatus = $0 }
            switchMode(.holo)
            anatomy.setSex(selectedSex)
            anatomy.resetCamera()
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        ZStack {
            LinearGradient(colors: [
                Color(red: 0.01, green: 0.045, blue: 0.13),
                Color(red: 0.02, green: 0.09, blue: 0.24),
                Color(red: 0.01, green: 0.035, blue: 0.10)
            ], startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Color.cyan.opacity(0.16), Color.clear], center: .init(x: 0.5, y: 0.72), startRadius: 0, endRadius: 260)
            Ellipse()
                .fill(Color.blue.opacity(0.10))
                .blur(radius: 40)
                .frame(width: 420, height: 90)
                .offset(y: 240)
        }
        .ignoresSafeArea()
    }

    // MARK: - Top Bar

    private func topBar(wide: Bool) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("MERIDIAN 3D").font(.system(size: wide ? 12 : 10, weight: .black, design: .rounded)).tracking(3).foregroundColor(.cyan)
                Text(wide ? "经络 · 数字人体" : "经络数字人体").font(.system(size: wide ? 22 : 18, weight: .bold, design: .rounded))
                Text(modelStatus).font(.system(size: 9)).foregroundColor(.cyan.opacity(0.75)).lineLimit(1)
            }
            Spacer()
            HStack(spacing: 6) {
                ForEach(AnatomySex.allCases, id: \.self) { sex in
                    Button {
                        selectedSex = sex
                        anatomy.setSex(sex)
                    } label: {
                        Text(sex.title).font(.system(size: 11, weight: .semibold))
                            .foregroundColor(selectedSex == sex ? .black : .white.opacity(0.75))
                            .padding(.horizontal, 9).padding(.vertical, 6)
                            .background(selectedSex == sex ? Color.cyan : Color.white.opacity(0.10), in: Capsule())
                    }.buttonStyle(.plain)
                }
                if wide {
                    Button { showLeftPanel.toggle() } label: {
                        Image(systemName: "sidebar.left").font(.system(size: 14, weight: .semibold))
                            .foregroundColor(showLeftPanel ? .cyan : .white.opacity(0.55)).frame(width: 30, height: 30)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }.buttonStyle(.plain)
                    Button { showRightPanel.toggle() } label: {
                        Image(systemName: "sidebar.right").font(.system(size: 14, weight: .semibold))
                            .foregroundColor(showRightPanel ? .cyan : .white.opacity(0.55)).frame(width: 30, height: 30)
                            .background(Color.white.opacity(0.08), in: Circle())
                    }.buttonStyle(.plain)
                }
                Button { immersive = true } label: {
                    Image(systemName: "viewfinder").font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.cyan).frame(width: 30, height: 30)
                        .background(Color.white.opacity(0.08), in: Circle())
                }.buttonStyle(.plain)
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, wide ? 18 : 14)
        .padding(.top, 8)
    }

    private var exitImmersiveButton: some View {
        Button { immersive = false } label: {
            Label("退出全屏", systemImage: "xmark")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white).padding(10)
                .background(.black.opacity(0.55), in: Capsule())
        }.buttonStyle(.plain)
    }

    // MARK: - Mode Switching

    private var compactModeBar: some View {
        HStack(spacing: 6) {
            ForEach([ViewMode.holo, .skeleton, .muscle, .organ], id: \.self) { m in
                modeCard(m, compact: true)
            }
        }.padding(.horizontal, 12)
    }

    private func modeCard(_ m: ViewMode, compact: Bool) -> some View {
        let active = (mode == m)
        return Button { switchMode(m) } label: {
            VStack(spacing: compact ? 3 : 6) {
                Image(systemName: modeIcon(m))
                    .font(.system(size: compact ? 15 : 18, weight: .semibold))
                Text(m.title)
                    .font(.system(size: compact ? 10 : 11, weight: .semibold))
            }
            .foregroundColor(active ? .cyan : .white.opacity(0.65))
            .frame(maxWidth: .infinity)
            .padding(.vertical, compact ? 8 : 10)
            .background(active ? Color.cyan.opacity(0.18) : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(active ? Color.cyan.opacity(0.8) : Color.white.opacity(0.08), lineWidth: active ? 1.5 : 1))
        }.buttonStyle(.plain)
    }

    private func modeIcon(_ m: ViewMode) -> String {
        switch m {
        case .holo: return "bolt.circle"
        case .skeleton: return "figure.stand"
        case .muscle: return "figure.walk"
        case .organ: return "heart.fill"
        }
    }

    private func switchMode(_ newMode: ViewMode) {
        mode = newMode
        bodyLayer = true
        boneLayer = (newMode == .skeleton || newMode == .muscle || newMode == .organ)
        muscleLayer = (newMode == .muscle)
        organLayer = (newMode == .holo || newMode == .organ)
        vesselLayer = (newMode == .holo || newMode == .organ)
        nerveLayer = false
        anatomy.setMode(newMode)
        anatomy.setLayers(
            skin: bodyLayer,
            skeleton: boneLayer,
            muscles: muscleLayer,
            organs: organLayer,
            vessels: vesselLayer,
            nerves: nerveLayer
        )
        anatomy.setVisibleMeridians(visibleMeridians)
        anatomy.highlight(pointID: selectedID)
    }

    // MARK: - Wide Layout Panels

    private var wideLeftMenu: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<5, id: \.self) { i in
                let item = leftItems[i]
                Button { item.action() } label: {
                    HStack(spacing: 10) {
                        Image(systemName: item.icon).font(.system(size: 18, weight: .semibold))
                            .foregroundColor(item.tint).frame(width: 26)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                            Text(item.subtitle).font(.system(size: 10)).foregroundColor(.white.opacity(0.5))
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 11)).foregroundColor(.white.opacity(0.4))
                    }
                    .padding(11)
                    .background(item.active ? Color.cyan.opacity(0.20) : Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(item.active ? Color.cyan.opacity(0.7) : Color.clear, lineWidth: 1))
                }.buttonStyle(.plain)
            }
        }
        .frame(width: 205)
    }

    private var leftItems: [(title: String, subtitle: String, icon: String, tint: Color, active: Bool, action: () -> Void)] {
        [
            ("数字人体", "全息显现", "person.fill", .cyan, mode == .holo, { switchMode(.holo) }),
            ("骨骼系统", "骨架立示", "figure.stand", .yellow, mode == .skeleton, { switchMode(.skeleton) }),
            ("肌肉系统", "肌群示意", "figure.walk", .red, mode == .muscle, { switchMode(.muscle) }),
            ("内脏器官", "脏腑示意", "heart.fill", .orange, mode == .organ, { switchMode(.organ) }),
            ("经络系统", "循行筛选", "bolt.circle", .green, activeTab == .meridian, { activeTab = .meridian })
        ]
    }

    private var wideRightPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach([("arrow.triangle.2.circlepath", "旋转"), ("plus.magnifyingglass", "放大"), ("minus.magnifyingglass", "缩小"), ("arrow.counterclockwise", "重置")], id: \.0) { item in
                    Button {
                        if item.0 == "arrow.triangle.2.circlepath" { toggleRotate() }
                        else if item.0 == "plus.magnifyingglass" { anatomy.zoom(factor: 0.85) }
                        else if item.0 == "minus.magnifyingglass" { anatomy.zoom(factor: 1.18) }
                        else { resetView() }
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: item.0).font(.system(size: 14, weight: .semibold)).foregroundColor(.cyan)
                            Text(item.1).font(.system(size: 10)).foregroundColor(.white.opacity(0.75))
                        }.frame(width: 54, height: 52).background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                    }.buttonStyle(.plain)
                }
            }
            glassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("模式切换").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach([ViewMode.holo, .skeleton, .muscle, .organ], id: \.self) { m in modeCard(m, compact: false) }
                    }
                }
            }
            if mode == .holo {
                glassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("经络显示").font(.system(size: 12, weight: .bold))
                            Spacer()
                            Toggle("", isOn: Binding(get: { showMeridianPanel }, set: { new in
                                showMeridianPanel = new
                                visibleMeridians = new ? Set(MeridianGroup.catalog.map { $0.code }) : []
                                anatomy.setVisibleMeridians(visibleMeridians)
                            })).toggleStyle(SwitchToggleStyle(tint: .cyan)).labelsHidden()
                        }
                        if showMeridianPanel {
                            ForEach(MeridianGroup.catalog) { group in
                                Button {
                                    if visibleMeridians.contains(group.code) { visibleMeridians.remove(group.code) }
                                    else { visibleMeridians.insert(group.code) }
                                    anatomy.setVisibleMeridians(visibleMeridians)
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: visibleMeridians.contains(group.code) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(Color(group.color))
                                        Circle().fill(Color(group.color)).frame(width: 8, height: 8)
                                        Text(group.name).font(.system(size: 11)).foregroundColor(.white.opacity(0.88))
                                        Spacer()
                                        if group.paths.isEmpty {
                                            Text("待校准").font(.system(size: 9, weight: .medium)).foregroundColor(.orange.opacity(0.9))
                                        }
                                    }
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .frame(width: 240)
    }

    private func glassCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content().padding(12).background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 15))
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    // MARK: - Compact Tools & Point Card

    private var toolStack: some View {
        VStack(spacing: 8) {
            toolButton("arrow.triangle.2.circlepath") { toggleRotate() }
            toolButton("plus.magnifyingglass") { anatomy.zoom(factor: 0.85) }
            toolButton("minus.magnifyingglass") { anatomy.zoom(factor: 1.18) }
            toolButton("arrow.counterclockwise") { resetView() }
            toolButton("bolt.circle") { activeTab = (activeTab == .meridian ? .home : .meridian) }
        }
    }

    private func toolButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold))
                .foregroundColor(.cyan).frame(width: 36, height: 36)
                .background(Color.white.opacity(0.10), in: Circle())
                .overlay(Circle().stroke(Color.cyan.opacity(0.25), lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private var pointCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Circle().fill(Color(MeridianGroup.color(forMeridian: selectedPoint.meridian))).frame(width: 10, height: 10)
                Text(selectedPoint.name).font(.system(size: 18, weight: .bold)).foregroundColor(.yellow)
                Text("(\(selectedPoint.code))").font(.system(size: 12, weight: .semibold)).foregroundColor(.white.opacity(0.85))
                Spacer()
            }
            Text(selectedPoint.meridian).font(.system(size: 11, weight: .semibold)).foregroundColor(.cyan)
            Text(selectedPoint.traditionalUse).font(.system(size: 10)).foregroundColor(.white.opacity(0.72)).lineLimit(1)
            Button { showDetail = true } label: {
                HStack(spacing: 4) {
                    Text("查看详情").font(.system(size: 11, weight: .bold))
                    Image(systemName: "chevron.right").font(.system(size: 10))
                }.foregroundColor(.cyan)
            }.buttonStyle(.plain)
        }
        .padding(9)
        .frame(width: 198, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.cyan.opacity(0.25), lineWidth: 1))
    }

    // MARK: - Drawer & Tab Bar

    private var drawer: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(activeTab == .meridian ? "经络显示" : (activeTab == .acupoint ? "穴位速查" : "关于本应用"))
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                Button { activeTab = .home } label: {
                    Image(systemName: "xmark").font(.system(size: 13)).foregroundColor(.white.opacity(0.7))
                }.buttonStyle(.plain)
            }
            if activeTab == .meridian {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(MeridianGroup.catalog) { group in
                            let on = visibleMeridians.contains(group.code)
                            Button {
                                if on { visibleMeridians.remove(group.code) } else { visibleMeridians.insert(group.code) }
                                anatomy.setVisibleMeridians(visibleMeridians)
                            } label: {
                                HStack(spacing: 6) {
                                    Circle().fill(Color(group.color)).frame(width: 8, height: 8)
                                    Text(group.shortName + (group.paths.isEmpty ? " ·" : "")).font(.system(size: 11, weight: .semibold))
                                }
                                .foregroundColor(on ? .white : .white.opacity(0.45))
                                .padding(.horizontal, 10).padding(.vertical, 7)
                                .background(on ? Color(group.color).opacity(0.22) : Color.white.opacity(0.06), in: Capsule())
                            }.buttonStyle(.plain)
                        }
                    }
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        drawerToggle("皮肤", isOn: $bodyLayer) { applyLayerToggles() }
                        drawerToggle("骨骼", isOn: $boneLayer) { applyLayerToggles() }
                        drawerToggle("肌肉", isOn: $muscleLayer) { applyLayerToggles() }
                        drawerToggle("脏器", isOn: $organLayer) { applyLayerToggles() }
                        drawerToggle("血管", isOn: $vesselLayer) { applyLayerToggles() }
                        drawerToggle("神经", isOn: $nerveLayer) { applyLayerToggles() }
                    }
                }
            } else if activeTab == .acupoint {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.cyan)
                    TextField("搜索穴位、编号或经络", text: $query).font(.system(size: 13))
                }.padding(9).background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(filteredPoints) { point in
                            Button {
                                selectedID = point.id
                                switchMode(.holo)
                                anatomy.highlight(pointID: point.id)
                                activeTab = .home
                            } label: {
                                VStack(spacing: 2) {
                                    Text(point.name).font(.system(size: 12, weight: .bold))
                                    Text(point.code).font(.system(size: 9)).opacity(0.65)
                                }
                                .foregroundColor(selectedID == point.id ? .black : .white)
                                .padding(.horizontal, 10).padding(.vertical, 7)
                                .background(selectedID == point.id ? Color.cyan : Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
                            }.buttonStyle(.plain)
                        }
                    }
                }
            } else {
                Text("经络 · 数字人体 \(Acupoint.datasetVersion)　\(Acupoint.catalog.count) 个常用穴。人体解剖网格来自 open-anatomy-3d 授权 GLB 资源（六类独立图层）；经络路径与穴位三维点位为程序化示意，未经临床校准，不得用于诊断、针刺或艾灸。")
                    .font(.system(size: 11)).foregroundColor(.white.opacity(0.72))
            }
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 12)
    }

    private func drawerToggle(_ title: String, isOn: Binding<Bool>, onChange: @escaping () -> Void) -> some View {
        Toggle(isOn: Binding(get: { isOn.wrappedValue }, set: { isOn.wrappedValue = $0; onChange() })) {
            Text(title).font(.system(size: 11, weight: .semibold))
        }.toggleStyle(SwitchToggleStyle(tint: .cyan))
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(HomeTab.allCases, id: \.self) { tab in
                Button { activeTab = (activeTab == tab ? .home : tab) } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon).font(.system(size: 17, weight: activeTab == tab ? .bold : .regular))
                        Text(tab.rawValue).font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(activeTab == tab ? .cyan : .white.opacity(0.55))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(activeTab == tab ? Color.cyan.opacity(0.10) : Color.clear)
                }.buttonStyle(.plain)
            }
        }
        .background(.ultraThinMaterial)
        .overlay(Rectangle().fill(Color.white.opacity(0.10)).frame(height: 1), alignment: .top)
    }

    // MARK: - Detail Sheet

    private var detailSheet: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(selectedPoint.name).font(.system(size: 28, weight: .bold))
                        Text(selectedPoint.code).font(.system(size: 12, weight: .bold)).foregroundColor(.cyan)
                            .padding(6).background(Color.cyan.opacity(0.14), in: Capsule())
                    }
                    Text(selectedPoint.meridian).font(.system(size: 13, weight: .semibold)).foregroundColor(.cyan)
                    infoRow("传统定位", selectedPoint.location)
                    infoRow("传统应用", selectedPoint.traditionalUse)
                    if let classical = selectedPoint.classicalText {
                        infoRow("经典原文", classical)
                    }
                    infoRow("现代说明", selectedPoint.modernNote)
                    infoRow("注意事项", selectedPoint.caution)
                    infoRow("资料出处", selectedPoint.source)
                    Text("资料版本：\(Acupoint.datasetVersion) · 原文与现代解释分列，未经专家审校与临床校准。")
                        .font(.system(size: 10)).foregroundColor(.white.opacity(0.45))
                }.padding(18)
            }
            .navigationTitle("穴位详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { showDetail = false }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func infoRow(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 11, weight: .bold)).foregroundColor(.white.opacity(0.52))
            Text(detail).font(.system(size: 13)).foregroundColor(.white.opacity(0.90)).fixedSize(horizontal: false, vertical: true)
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Actions

    private func applyLayerToggles() {
        anatomy.setLayers(
            skin: bodyLayer,
            skeleton: boneLayer,
            muscles: muscleLayer,
            organs: organLayer,
            vessels: vesselLayer,
            nerves: nerveLayer
        )
    }

    private func toggleRotate() {
        autoRotating = anatomy.toggleAutoRotate()
    }

    private func resetView() {
        autoRotating = false
        anatomy.resetCamera()
        switchMode(.holo)
    }
}
