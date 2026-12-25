import Foundation
import SceneKit

/// 轻量二进制解剖网格解析器（对应 scripts/convert_anatomy.mjs 输出的 ANAT v1 格式）。
/// 格式：magic "ANAT" + version(UInt32LE) + groupCount(UInt32LE)，随后每组为
/// nameLen(UInt32LE) + name(UTF8) + vertexCount(UInt32LE) + indexCount(UInt32LE)
/// + Float32LE 顶点(x,y,z) + Float32LE 法线(x,y,z) + UInt32LE 三角索引。
/// 顶点已烘焙为米制世界坐标（脚底 y=0，身高约 1.72m），无需额外节点变换。
enum AnatomyModelError: Error {
    case invalidFile
    case unsupportedVersion
}

struct AnatomyModelLoader {
    static func load(url: URL) throws -> [String: SCNNode] {
        let data = try Data(contentsOf: url)
        var offset = 0

        func readBytes(_ count: Int) throws -> Data {
            guard count >= 0, offset + count <= data.count else { throw AnatomyModelError.invalidFile }
            let slice = data.subdata(in: offset..<(offset + count))
            offset += count
            return slice
        }
        func readUInt32() throws -> UInt32 {
            let b = try readBytes(4)
            return UInt32(b[0]) | (UInt32(b[1]) << 8) | (UInt32(b[2]) << 16) | (UInt32(b[3]) << 24)
        }

        guard try readBytes(4) == Data("ANAT".utf8) else { throw AnatomyModelError.invalidFile }
        guard try readUInt32() == 2 else { throw AnatomyModelError.unsupportedVersion }
        let groupCount = Int(try readUInt32())

        var nodes: [String: SCNNode] = [:]
        for _ in 0..<groupCount {
            let nameLength = Int(try readUInt32())
            let name = String(decoding: try readBytes(nameLength), as: UTF8.self)
            let vertexCount = Int(try readUInt32())
            let indexCount = Int(try readUInt32())
            let positions = try readBytes(vertexCount * 12)
            let normals = try readBytes(vertexCount * 12)
            let indices = try readBytes(indexCount * 4)

            let source = SCNGeometrySource(
                data: positions,
                semantic: .vertex,
                vectorCount: vertexCount,
                usesFloatComponents: true,
                componentsPerVector: 3,
                bytesPerComponent: 4,
                dataOffset: 0,
                dataStride: 12
            )
            let normalSource = SCNGeometrySource(
                data: normals,
                semantic: .normal,
                vectorCount: vertexCount,
                usesFloatComponents: true,
                componentsPerVector: 3,
                bytesPerComponent: 4,
                dataOffset: 0,
                dataStride: 12
            )
            let element = SCNGeometryElement(
                data: indices,
                primitiveType: .triangles,
                primitiveCount: indexCount / 3,
                bytesPerIndex: 4
            )
            let node = SCNNode(geometry: SCNGeometry(sources: [source, normalSource], elements: [element]))
            node.name = name
            nodes[name] = node
        }
        return nodes
    }
}
