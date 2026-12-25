import Foundation
import SceneKit

struct Acupoint: Identifiable, Hashable {
    let id: String
    let name: String
    let meridian: String
    let code: String
    let location: String
    let traditionalUse: String
    let caution: String
    let position: SCNVector3

    static let catalog: [Acupoint] = [
        .init(id:"LI4",name:"合谷",meridian:"手阳明大肠经",code:"LI4",location:"手背，第1、2掌骨之间，约当第2掌骨桡侧中点附近。",traditionalUse:"传统文献常用于头面部相关证候的辨证配穴讨论。",caution:"孕期相关应用须由合格专业人员评估；本应用不提供自行针刺方法。",position:SCNVector3(-0.43,0.72,0.12)),
        .init(id:"PC6",name:"内关",meridian:"手厥阴心包经",code:"PC6",location:"前臂掌侧，腕横纹上约两寸，两筋之间。",traditionalUse:"传统上用于心胸、胃脘不适等证候的配穴讨论。",caution:"胸痛、呼吸困难或持续呕吐应及时就医，不应以穴位按压替代诊疗。",position:SCNVector3(-0.28,0.95,0.12)),
        .init(id:"ST36",name:"足三里",meridian:"足阳明胃经",code:"ST36",location:"小腿前外侧，犊鼻下约三寸，胫骨前嵴外一横指附近。",traditionalUse:"传统上常见于脾胃、虚劳等证候的配穴讨论。",caution:"局部皮肤破损、感染或感觉异常时勿自行刺激。",position:SCNVector3(0.13,-0.73,0.13)),
        .init(id:"SP6",name:"三阴交",meridian:"足太阴脾经",code:"SP6",location:"小腿内侧，内踝尖上约三寸，胫骨内侧缘后方。",traditionalUse:"传统上用于脾、肝、肾相关证候的配穴讨论。",caution:"孕期相关应用需专业评估；不建议自行针刺。",position:SCNVector3(-0.13,-0.77,0.11)),
        .init(id:"LR3",name:"太冲",meridian:"足厥阴肝经",code:"LR3",location:"足背，第1、2跖骨结合部前方凹陷处。",traditionalUse:"传统上用于肝经相关证候的配穴讨论。",caution:"定位和刺激方式应由受训专业人员判断。",position:SCNVector3(0.13,-1.30,0.16)),
        .init(id:"GB20",name:"风池",meridian:"足少阳胆经",code:"GB20",location:"项后枕骨下，胸锁乳突肌与斜方肌上端之间凹陷处。",traditionalUse:"传统上常见于头项部不适相关证候的配穴讨论。",caution:"突发剧烈头痛、神经功能异常或外伤后颈痛需立即就医。",position:SCNVector3(0.15,1.48,-0.12)),
        .init(id:"GV20",name:"百会",meridian:"督脉",code:"GV20",location:"头顶正中线与两耳尖连线交点附近。",traditionalUse:"传统上用于神志、头部相关证候的配穴讨论。",caution:"穴位理论不能用于判断头痛病因。",position:SCNVector3(0,1.84,0)),
        .init(id:"CV12",name:"中脘",meridian:"任脉",code:"CV12",location:"上腹部前正中线上，脐上约四寸。",traditionalUse:"传统上常用于胃脘、脾胃相关证候的配穴讨论。",caution:"持续腹痛、呕血、黑便或急腹症表现需及时就医。",position:SCNVector3(0,0.78,0.20)),
        .init(id:"CV6",name:"气海",meridian:"任脉",code:"CV6",location:"下腹部前正中线上，脐下约一寸半。",traditionalUse:"传统上用于气虚等证候的配穴讨论。",caution:"腹部急性疼痛或妊娠相关情况需先接受专业评估。",position:SCNVector3(0,0.38,0.20)),
        .init(id:"BL13",name:"肺俞",meridian:"足太阳膀胱经",code:"BL13",location:"背部第3胸椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于肺系证候的背俞穴配穴讨论。",caution:"咳血、胸痛、呼吸困难等症状应及时就医。",position:SCNVector3(-0.18,1.08,-0.18)),
        .init(id:"BL23",name:"肾俞",meridian:"足太阳膀胱经",code:"BL23",location:"腰部第2腰椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于腰部及肾系证候的背俞穴配穴讨论。",caution:"腰痛伴下肢无力、大小便异常或发热需及时就医。",position:SCNVector3(0.18,0.35,-0.18)),
        .init(id:"LU7",name:"列缺",meridian:"手太阴肺经",code:"LU7",location:"前臂桡侧，腕横纹上约1.5寸，桡骨茎突上方。",traditionalUse:"传统上用于肺系及头项部证候的配穴讨论。",caution:"穴位传统应用不替代呼吸系统疾病诊疗。",position:SCNVector3(0.28,0.98,0.12))
    ]
}
