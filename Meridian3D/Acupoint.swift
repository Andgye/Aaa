import Foundation
import SceneKit

struct Acupoint: Identifiable {
    /// 数据集版本；出处与原文/现代解释分离，三维点位未经临床校准。
    static let datasetVersion = "v0.2 · 2026-12-25"

    let id: String
    let name: String
    let meridian: String
    let code: String
    let location: String
    let traditionalUse: String
    let caution: String
    let source: String
    let classicalText: String?
    let modernNote: String
    let position: SCNVector3

    static let catalog: [Acupoint] = [
        // 上肢
        .init(id:"LI4",name:"合谷",meridian:"手阳明大肠经",code:"LI4",location:"手背，第1、2掌骨之间，约当第2掌骨桡侧中点附近。",traditionalUse:"传统文献常用于头面部相关证候的辨证配穴讨论。",caution:"孕期相关应用须由合格专业人员评估；本应用不提供自行针刺方法。",source:"《针灸甲乙经》；GB/T 12346-2021 腧穴名称与定位",classicalText:"《针灸甲乙经》：合谷，一名虎口，在手大指次指间。",modernNote:"三维点位仅为手背区域示意，实际取穴须以骨性标志为准。",position:SCNVector3(-0.56,0.08,0.07)),
        .init(id:"PC6",name:"内关",meridian:"手厥阴心包经",code:"PC6",location:"前臂掌侧，腕横纹上约两寸，两筋之间。",traditionalUse:"传统上用于心胸、胃脘不适等证候的配穴讨论。",caution:"胸痛、呼吸困难或持续呕吐应及时就医，不应以穴位按压替代诊疗。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为前臂掌侧示意；急症须优先就医。",position:SCNVector3(-0.53,0.40,0.06)),
        .init(id:"LU7",name:"列缺",meridian:"手太阴肺经",code:"LU7",location:"前臂桡侧，腕横纹上约1.5寸，桡骨茎突上方。",traditionalUse:"传统上用于肺系及头项部证候的配穴讨论。",caution:"穴位传统应用不替代呼吸系统疾病诊疗。",source:"《灵枢·经脉》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为前臂桡侧示意，未作人体测量校准。",position:SCNVector3(0.53,0.40,0.06)),
        .init(id:"LU9",name:"太渊",meridian:"手太阴肺经",code:"LU9",location:"腕掌侧横纹桡侧，桡动脉搏动处。",traditionalUse:"传统上为肺经原穴、脉会，用于肺系与脉象相关证候的配穴讨论。",caution:"局部有动脉，禁止自行针刺；需由受训专业人员操作。",source:"《灵枢·九针十二原》；《难经·四十五难》；GB/T 12346-2021",classicalText:nil,modernNote:"靠近桡动脉，示意点位不代表安全进针点。",position:SCNVector3(-0.54,0.23,0.07)),
        .init(id:"LI11",name:"曲池",meridian:"手阳明大肠经",code:"LI11",location:"肘横纹外侧端，屈肘时尺泽与肱骨外上髁连线中点。",traditionalUse:"传统上为大肠经合穴，常见于热病、肘臂不适等证候的配穴讨论。",caution:"肘部急性损伤或红肿热痛明显时应先就诊评估。",source:"《灵枢·本输》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位对应肘关节外侧示意区域。",position:SCNVector3(-0.48,0.67,0.03)),
        .init(id:"PC3",name:"曲泽",meridian:"手厥阴心包经",code:"PC3",location:"肘横纹中，肱二头肌腱尺侧缘。",traditionalUse:"传统上为心包经合穴，用于心胸、胃脘及肘臂相关证候的配穴讨论。",caution:"局部血管神经丰富，禁止自行针刺。",source:"《灵枢·本输》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为肘横纹示意区域。",position:SCNVector3(0.47,0.68,0.04)),
        .init(id:"HT7",name:"神门",meridian:"手少阴心经",code:"HT7",location:"腕掌侧横纹尺侧端，尺侧腕屈肌腱桡侧凹陷处。",traditionalUse:"传统上为心经原穴，用于心神相关证候的配穴讨论。",caution:"心悸、胸痛等器质性疾病表现须及时就医。",source:"《灵枢·九针十二原》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为腕部尺侧示意区域。",position:SCNVector3(0.54,0.22,0.06)),

        // 头面颈项
        .init(id:"GV20",name:"百会",meridian:"督脉",code:"GV20",location:"头顶正中线与两耳尖连线交点附近。",traditionalUse:"传统上用于神志、头部相关证候的配穴讨论。",caution:"穴位理论不能用于判断头痛病因。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:"《针灸甲乙经》：百会，一名三阳五会，在前顶后一寸五分，顶中央旋毛中。",modernNote:"三维点位为头顶正中示意，非临床定位。",position:SCNVector3(0,1.84,0)),
        .init(id:"GB20",name:"风池",meridian:"足少阳胆经",code:"GB20",location:"项后枕骨下，胸锁乳突肌与斜方肌上端之间凹陷处。",traditionalUse:"传统上常见于头项部不适相关证候的配穴讨论。",caution:"突发剧烈头痛、神经功能异常或外伤后颈痛需立即就医。",source:"《灵枢·经脉》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"深层邻近延髓，严禁自行深刺；三维点位仅作项后示意。",position:SCNVector3(0.15,1.48,-0.12)),
        .init(id:"GV14",name:"大椎",meridian:"督脉",code:"GV14",location:"后正中线上，第7颈椎棘突下凹陷中。",traditionalUse:"传统上为诸阳交会之处，常见于外感、项背相关证候的配穴讨论。",caution:"高热不退、意识改变或颈项外伤须及时就医。",source:"《针灸甲乙经》；《针灸大成》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为颈胸交界后正中线示意。",position:SCNVector3(0,1.38,-0.12)),
        .init(id:"GB21",name:"肩井",meridian:"足少阳胆经",code:"GB21",location:"肩上，大椎与肩峰端连线中点。",traditionalUse:"传统上用于肩颈、项背相关证候的配穴讨论。",caution:"深部邻近肺尖，孕期及肩颈外伤者勿自行刺激。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"严禁自行深刺；三维点位为肩部示意。",position:SCNVector3(-0.26,1.24,-0.08)),
        .init(id:"LI20",name:"迎香",meridian:"手阳明大肠经",code:"LI20",location:"鼻翼外缘中点旁，鼻唇沟中。",traditionalUse:"传统上用于鼻塞、鼽衄等鼻部相关证候的配穴讨论。",caution:"鼻出血不止、面部感染或外伤须及时就医。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为鼻旁示意，非针刺操作指引。",position:SCNVector3(-0.10,1.62,0.13)),
        .init(id:"CV22",name:"天突",meridian:"任脉",code:"CV22",location:"颈前正中线上，胸骨上窝中央。",traditionalUse:"传统上用于咽喉、咳喘相关证候的配穴讨论。",caution:"邻近气管与大血管，禁止自行针刺；呼吸困难须立即就医。",source:"《灵枢·本输》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"危险穴位之一，仅作位置学习示意。",position:SCNVector3(0,1.30,0.14)),

        // 胸腹
        .init(id:"CV17",name:"膻中",meridian:"任脉",code:"CV17",location:"前正中线上，横平第4肋间，两乳头连线中点。",traditionalUse:"传统上为气会、心包募穴，用于心胸、气机相关证候的配穴讨论。",caution:"胸痛、胸闷持续或伴呼吸困难应立即就医。",source:"《灵枢·经脉》；《难经·四十五难》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为前胸正中示意。",position:SCNVector3(0,1.02,0.19)),
        .init(id:"CV12",name:"中脘",meridian:"任脉",code:"CV12",location:"上腹部前正中线上，脐上约四寸。",traditionalUse:"传统上常用于胃脘、脾胃相关证候的配穴讨论。",caution:"持续腹痛、呕血、黑便或急腹症表现需及时就医。",source:"《针灸甲乙经》；《针灸大成》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为上腹前正中线示意。",position:SCNVector3(0,0.78,0.20)),
        .init(id:"CV6",name:"气海",meridian:"任脉",code:"CV6",location:"下腹部前正中线上，脐下约一寸半。",traditionalUse:"传统上用于气虚等证候的配穴讨论。",caution:"腹部急性疼痛或妊娠相关情况需先接受专业评估。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为下腹前正中线示意。",position:SCNVector3(0,0.38,0.20)),
        .init(id:"CV4",name:"关元",meridian:"任脉",code:"CV4",location:"下腹部前正中线上，脐下约三寸。",traditionalUse:"传统上为小肠募穴，用于元阳、下焦相关证候的配穴讨论。",caution:"妊娠期禁针禁灸；下腹急症须先就医。",source:"《灵枢·寒热病》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"孕期禁用，三维点位仅作下腹示意。",position:SCNVector3(0,0.25,0.20)),
        .init(id:"ST25",name:"天枢",meridian:"足阳明胃经",code:"ST25",location:"腹部，横平脐中，前正中线旁开约两寸。",traditionalUse:"传统上为大肠募穴，用于肠腑、脾胃相关证候的配穴讨论。",caution:"急腹症、便血或持续腹痛须及时就医。",source:"《灵枢·本输》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为脐旁示意。",position:SCNVector3(-0.14,0.52,0.17)),
        .init(id:"LR14",name:"期门",meridian:"足厥阴肝经",code:"LR14",location:"胸部，第6肋间，前正中线旁开约四寸。",traditionalUse:"传统上为肝募穴，用于胁肋、肝经相关证候的配穴讨论。",caution:"深部邻近胸廓与肝脾，禁止自行针刺；右上腹剧痛须就医。",source:"《灵枢·经脉》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为侧胸示意，非安全进针点。",position:SCNVector3(-0.20,0.82,0.14)),
        .init(id:"GB24",name:"日月",meridian:"足少阳胆经",code:"GB24",location:"胸部，第7肋间，前正中线旁开约四寸。",traditionalUse:"传统上为胆募穴，用于胁肋、胆腑相关证候的配穴讨论。",caution:"深部邻近肝胆，禁止自行针刺；黄疸或剧痛须及时就医。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为侧胸示意。",position:SCNVector3(0.20,0.84,0.14)),

        // 背腰
        .init(id:"BL13",name:"肺俞",meridian:"足太阳膀胱经",code:"BL13",location:"背部第3胸椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于肺系证候的背俞穴配穴讨论。",caution:"咳血、胸痛、呼吸困难等症状应及时就医。",source:"《灵枢·背腧》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"背俞穴深部邻近肺脏，禁止自行深刺。",position:SCNVector3(-0.18,1.08,-0.18)),
        .init(id:"BL15",name:"心俞",meridian:"足太阳膀胱经",code:"BL15",location:"背部第5胸椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于心系证候的背俞穴配穴讨论。",caution:"胸痛、心悸或呼吸困难须立即就医，不得以穴位替代诊疗。",source:"《灵枢·背腧》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为背部示意，非临床定位。",position:SCNVector3(-0.15,1.00,-0.18)),
        .init(id:"BL18",name:"肝俞",meridian:"足太阳膀胱经",code:"BL18",location:"背部第9胸椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于肝系、目疾相关证候的背俞穴配穴讨论。",caution:"肝功能异常、黄疸等须由医师诊断评估。",source:"《灵枢·背腧》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为背部示意。",position:SCNVector3(-0.16,0.78,-0.18)),
        .init(id:"BL20",name:"脾俞",meridian:"足太阳膀胱经",code:"BL20",location:"背部第11胸椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于脾胃相关证候的背俞穴配穴讨论。",caution:"持续腹痛、黑便或消瘦须及时就医。",source:"《灵枢·背腧》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为背部示意。",position:SCNVector3(-0.16,0.62,-0.18)),
        .init(id:"BL23",name:"肾俞",meridian:"足太阳膀胱经",code:"BL23",location:"腰部第2腰椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于腰部及肾系证候的背俞穴配穴讨论。",caution:"腰痛伴下肢无力、大小便异常或发热需及时就医。",source:"《灵枢·背腧》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为腰部示意，禁止自行深刺。",position:SCNVector3(0.18,0.35,-0.18)),
        .init(id:"BL25",name:"大肠俞",meridian:"足太阳膀胱经",code:"BL25",location:"腰部第4腰椎棘突下，后正中线旁开约1.5寸。",traditionalUse:"传统上用于腰骶及肠腑相关证候的配穴讨论。",caution:"腰痛伴马尾症状或大小便障碍须急诊处理。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为腰部示意。",position:SCNVector3(0.16,0.24,-0.18)),
        .init(id:"GV4",name:"命门",meridian:"督脉",code:"GV4",location:"后正中线上，第2腰椎棘突下凹陷中。",traditionalUse:"传统上用于腰脊、命门火衰相关证候的配穴讨论。",caution:"腰部外伤、发热或神经症状须先由医师评估。",source:"《针灸甲乙经》；《针灸大成》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为后正中线腰部示意。",position:SCNVector3(0,0.32,-0.17)),

        // 下肢
        .init(id:"ST34",name:"梁丘",meridian:"足阳明胃经",code:"ST34",location:"股前外侧，髌底外上缘上约两寸。",traditionalUse:"传统上为胃经郄穴，用于膝部与胃脘急性不适的配穴讨论。",caution:"膝关节红肿、外伤或无法负重须先影像与临床评估。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为大腿前外侧示意。",position:SCNVector3(0.18,-0.55,0.12)),
        .init(id:"ST36",name:"足三里",meridian:"足阳明胃经",code:"ST36",location:"小腿前外侧，犊鼻下约三寸，胫骨前嵴外一横指附近。",traditionalUse:"传统上常见于脾胃、虚劳等证候的配穴讨论。",caution:"局部皮肤破损、感染或感觉异常时勿自行刺激。",source:"《灵枢·本输》；《针灸甲乙经》；GB/T 12346-2021",classicalText:"《灵枢·本输》：胃合于三里。",modernNote:"三维点位为小腿前外侧示意，未作人体测量校准。",position:SCNVector3(0.13,-0.73,0.13)),
        .init(id:"ST40",name:"丰隆",meridian:"足阳明胃经",code:"ST40",location:"小腿前外侧，外踝尖上约八寸，条口外一寸。",traditionalUse:"传统上常用于痰湿相关证候的配穴讨论。",caution:"下肢水肿、疼痛或感觉异常须先排查器质性病因。",source:"《灵枢·经脉》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为小腿外侧示意。",position:SCNVector3(0.22,-0.95,0.13)),
        .init(id:"SP6",name:"三阴交",meridian:"足太阴脾经",code:"SP6",location:"小腿内侧，内踝尖上约三寸，胫骨内侧缘后方。",traditionalUse:"传统上用于脾、肝、肾相关证候的配穴讨论。",caution:"孕期相关应用需专业评估；不建议自行针刺。",source:"《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"孕期禁用；三维点位为小腿内侧示意。",position:SCNVector3(-0.13,-0.77,0.11)),
        .init(id:"SP9",name:"阴陵泉",meridian:"足太阴脾经",code:"SP9",location:"小腿内侧，胫骨内侧髁下缘与胫骨内侧缘之间凹陷处。",traditionalUse:"传统上为脾经合穴，用于水湿、膝内侧不适的配穴讨论。",caution:"膝关节急性肿胀或外伤须先临床评估。",source:"《灵枢·本输》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为小腿内侧近膝示意。",position:SCNVector3(-0.19,-0.65,0.10)),
        .init(id:"BL40",name:"委中",meridian:"足太阳膀胱经",code:"BL40",location:"膝后区，腘横纹中点。",traditionalUse:"传统上为膀胱经合穴、四总穴之一，用于腰背相关证候的配穴讨论。",caution:"腘窝血管神经丰富，禁止自行针刺；急性腰痛伴神经症状须就医。",source:"《灵枢·本输》；《针灸大成》；GB/T 12346-2021",classicalText:nil,modernNote:"危险区域，仅作位置示意。",position:SCNVector3(0.20,-0.67,-0.08)),
        .init(id:"KI3",name:"太溪",meridian:"足少阴肾经",code:"KI3",location:"踝区，内踝尖与跟腱之间凹陷中。",traditionalUse:"传统上为肾经原穴，用于肾系、咽干、腰膝相关证候的配穴讨论。",caution:"踝部外伤或明显肿胀须先排除骨折与韧带损伤。",source:"《灵枢·九针十二原》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为内踝后方示意。",position:SCNVector3(0.18,-1.30,0.02)),
        .init(id:"LR3",name:"太冲",meridian:"足厥阴肝经",code:"LR3",location:"足背，第1、2跖骨结合部前方凹陷处。",traditionalUse:"传统上用于肝经相关证候的配穴讨论。",caution:"定位和刺激方式应由受训专业人员判断。",source:"《灵枢·本输》；《针灸甲乙经》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为足背示意。",position:SCNVector3(0.13,-1.30,0.16)),
        .init(id:"GB34",name:"阳陵泉",meridian:"足少阳胆经",code:"GB34",location:"小腿外侧，腓骨头前下方凹陷中。",traditionalUse:"传统上为胆经合穴、筋会，用于筋脉与胁肋相关证候的配穴讨论。",caution:"膝关节外伤或腓总神经损伤表现须由医师评估。",source:"《灵枢·本输》；《难经·四十五难》；GB/T 12346-2021",classicalText:nil,modernNote:"三维点位为小腿外侧近膝示意。",position:SCNVector3(-0.22,-0.65,0.10))
    ]
}
