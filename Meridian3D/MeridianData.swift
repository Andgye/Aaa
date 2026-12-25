import Foundation
import SceneKit
import UIKit

/// 经络分组示意数据：路径为程序化几何示意，非临床经络循行定位。
struct MeridianGroup: Identifiable {
    var id: String { code }
    let code: String
    let name: String
    let shortName: String
    let color: UIColor
    let paths: [[SCNVector3]]

    static let catalog: [MeridianGroup] = [
        MeridianGroup(code: "LU", name: "手太阴肺经", shortName: "肺经", color: UIColor(red: 0.35, green: 0.78, blue: 1.00, alpha: 1), paths: [
            [SCNVector3(-0.26, 1.14, 0.10), SCNVector3(-0.40, 0.90, 0.12), SCNVector3(-0.50, 0.40, 0.10), SCNVector3(-0.54, 0.22, 0.07)]
        ]),
        MeridianGroup(code: "LI", name: "手阳明大肠经", shortName: "大肠经", color: UIColor(red: 1.00, green: 0.42, blue: 0.55, alpha: 1), paths: [
            [SCNVector3(-0.56, 0.08, 0.08), SCNVector3(-0.50, 0.44, 0.08), SCNVector3(-0.48, 0.67, 0.04), SCNVector3(-0.38, 1.00, 0.08), SCNVector3(-0.18, 1.35, 0.10), SCNVector3(-0.10, 1.62, 0.14)]
        ]),
        MeridianGroup(code: "ST", name: "足阳明胃经", shortName: "胃经", color: UIColor(red: 1.00, green: 0.82, blue: 0.28, alpha: 1), paths: [
            [SCNVector3(0.10, 1.48, 0.12), SCNVector3(0.14, 1.10, 0.18), SCNVector3(0.14, 0.52, 0.18), SCNVector3(0.18, -0.55, 0.13), SCNVector3(0.13, -0.73, 0.14), SCNVector3(0.21, -1.30, 0.14)]
        ]),
        MeridianGroup(code: "SP", name: "足太阴脾经", shortName: "脾经", color: UIColor(red: 1.00, green: 0.60, blue: 0.26, alpha: 1), paths: [
            [SCNVector3(-0.14, -1.30, 0.10), SCNVector3(-0.13, -0.77, 0.11), SCNVector3(-0.19, -0.65, 0.10), SCNVector3(-0.18, 0.10, 0.12), SCNVector3(-0.14, 0.52, 0.14)]
        ]),
        MeridianGroup(code: "GV", name: "督脉", shortName: "督脉", color: UIColor(red: 1.00, green: 0.90, blue: 0.42, alpha: 1), paths: [
            [SCNVector3(0, 1.84, 0.02), SCNVector3(0, 1.48, -0.10), SCNVector3(0, 1.20, -0.14), SCNVector3(0, 0.50, -0.15), SCNVector3(0, 0.08, -0.12)]
        ]),
        MeridianGroup(code: "CV", name: "任脉", shortName: "任脉", color: UIColor(red: 0.30, green: 0.90, blue: 0.82, alpha: 1), paths: [
            [SCNVector3(0, 1.30, 0.15), SCNVector3(0, 1.02, 0.19), SCNVector3(0, 0.78, 0.20), SCNVector3(0, 0.38, 0.20), SCNVector3(0, 0.25, 0.20)]
        ]),
        MeridianGroup(code: "BL", name: "足太阳膀胱经", shortName: "膀胱经", color: UIColor(red: 0.72, green: 0.55, blue: 1.00, alpha: 1), paths: [
            [SCNVector3(-0.16, 1.40, -0.16), SCNVector3(-0.18, 1.08, -0.18), SCNVector3(-0.16, 0.62, -0.18), SCNVector3(0.18, 0.35, -0.18), SCNVector3(0.16, 0.24, -0.18), SCNVector3(0.20, -0.67, -0.10), SCNVector3(0.18, -1.30, -0.06)]
        ])
    ]

    static func code(forMeridian name: String) -> String? {
        if name.contains("肺经") { return "LU" }
        if name.contains("大肠经") { return "LI" }
        if name.contains("胃经") { return "ST" }
        if name.contains("脾经") { return "SP" }
        if name.contains("膀胱经") { return "BL" }
        if name == "督脉" { return "GV" }
        if name == "任脉" { return "CV" }
        return nil
    }

    static func color(forMeridian name: String) -> UIColor {
        guard let code = code(forMeridian: name),
              let group = catalog.first(where: { $0.code == code }) else { return .systemYellow }
        return group.color
    }
}
