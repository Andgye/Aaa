# Meridian 3D — 经络 · 数字人体 (iOS 16)

SwiftUI + SceneKit 原生 iOS 学习应用；Bundle ID `com.andgye.meridian3d`；由 GitHub Actions 云端构建 unsigned IPA，供 TrollStore 安装测试。

## 融合版特性（v0.4 · Real Anatomy + Immersive UI）

- **真实人体解剖模型**：使用 `open-anatomy-3d@0.1.0` 的 `anatomy-male.glb` / `anatomy-female.glb`，构建时由 `scripts/convert_anatomy.mjs` 解码 meshopt 压缩与量化顶点，烘焙为米制世界坐标并输出紧凑 `ANAT v1` 二进制资源；App 内由 `AnatomyModelLoader.swift` 纯 Swift 解析为 SceneKit 网格，不依赖任何第三方二进制框架。支持男女切换，六个独立图层：`skin`、`skeleton`、`muscles`、`organs`、`vessels`、`nerves`。
- **四种沉浸模式**：全息模式（经络穴位 + 蓝色半透明人体）、骨骼模式、肌肉模式、内脏模式；全屏 3D 背景 + 脚下同心发光底座与脉冲环 + 半透明浮层 + iPhone/iPad 自适应布局 + 底部 TabBar + 纯视图全屏按钮。
- **经络与穴位**：36 个常用穴，7 组彩色经络路径（`LU`、`LI`、`ST`、`SP`、`GV`、`CV`、`BL`）可单独筛选；每个穴位含 `source`、`classicalText`（仅在确有把握时录入）、`modernNote`、`caution`，原文与现代解释分列。
- **交互**：点击穴位高亮并弹出知识卡；旋转、缩放、重置、自动旋转；顶部状态栏实时显示 GLB 加载进度与结果。

## 准确性与边界

人体解剖网格来自 `open-anatomy-3d` 授权 GLB；**经络路径与穴位三维点位仍为程序化示意映射，未经人类学或临床校准**。本应用仅作学习原型，不得用于诊断、针刺、艾灸或任何医疗行为，也未经专家审校。

构建前仍待完成：
1. 依据真实 GLB 坐标逐穴校准三维点位与经络循行。
2. 补全十二正经、八脉与奇穴，并逐条核对文献出处。
3. 增加疼痛区域学习索引与非诊断声明。
4. 在目标 iPhone/iPad 上验证 iOS 版本与 TrollStore 安装兼容性。

## 构建

推送到 `main` 或手动触发 `iOS Cloud Build`。工作流使用 `macos-15` 与 `macos-15-intel` 两个 runner 池并行构建，先完成 IPA 结构与元数据校验，再发布到公开 Release `v0.4-anatomy`，最后执行模拟器冒烟测试与截图。Release 资源、构建产物均可下载；IPA 为 unsigned，能否安装取决于设备系统与 TrollStore 版本。
