import { NodeIO } from '@gltf-transform/core';
import { EXTMeshoptCompression, KHRMeshQuantization } from '@gltf-transform/extensions';
import { MeshoptDecoder } from 'meshoptimizer';
import fs from 'node:fs';

const [input, output] = process.argv.slice(2);
if (!input || !output) {
  console.error('Usage: node convert_anatomy.mjs <input.glb> <output.anatomy>');
  process.exit(1);
}

await MeshoptDecoder.ready;
const io = new NodeIO()
  .registerExtensions([EXTMeshoptCompression, KHRMeshQuantization])
  .registerDependencies({ 'meshopt.decoder': MeshoptDecoder });
const doc = await io.read(input);
const root = doc.getRoot();
const scene = root.getDefaultScene() || root.listScenes()[0];

const GROUPS = ['skin', 'skeleton', 'muscles', 'organs', 'vessels', 'nerves'];
function identity() { return [1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1]; }
function mul(a, b) {
  const out = new Array(16).fill(0);
  for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) {
    let s = 0;
    for (let k = 0; k < 4; k++) s += a[k * 4 + r] * b[c * 4 + k];
    out[c * 4 + r] = s;
  }
  return out;
}
function nodeMatrix(node) {
  const t = node.getTranslation() || [0, 0, 0];
  const r = node.getRotation() || [0, 0, 0, 1];
  const s = node.getScale() || [1, 1, 1];
  const [x, y, z, w] = r;
  const x2 = x + x, y2 = y + y, z2 = z + z;
  const xx = x * x2, xy = x * y2, xz = x * z2;
  const yy = y * y2, yz = y * z2, zz = z * z2;
  const wx = w * x2, wy = w * y2, wz = w * z2;
  return [
    (1 - (yy + zz)) * s[0], (xy + wz) * s[0], (xz - wy) * s[0], 0,
    (xy - wz) * s[1], (1 - (xx + zz)) * s[1], (yz + wx) * s[1], 0,
    (xz + wy) * s[2], (yz - wx) * s[2], (1 - (xx + yy)) * s[2], 0,
    t[0], t[1], t[2], 1,
  ];
}
function transform(m, x, y, z) {
  return [
    m[0] * x + m[4] * y + m[8] * z + m[12],
    m[1] * x + m[5] * y + m[9] * z + m[13],
    m[2] * x + m[6] * y + m[10] * z + m[14],
  ];
}

const groups = new Map(GROUPS.map((g) => [g, { positions: [], indices: [] }]));

function walk(node, parentMat, groupName) {
  const name = (node.getName() || '').toLowerCase();
  const group = GROUPS.includes(name) ? name : groupName;
  const mat = mul(parentMat, nodeMatrix(node));
  const mesh = node.getMesh();
  if (mesh && group) {
    const target = groups.get(group);
    for (const prim of mesh.listPrimitives()) {
      const pos = prim.getAttribute('POSITION');
      const idx = prim.getIndices();
      if (!pos) continue;
      const arr = pos.getArray();
      const count = pos.getCount();
      const compType = pos.getComponentType();
      const norm = pos.getNormalized() ? (
        compType === 5122 ? 1 / 32767 :
        compType === 5120 ? 1 / 127 :
        compType === 5123 ? 1 / 65535 :
        compType === 5121 ? 1 / 255 : 1
      ) : 1;
      const base = target.positions.length / 3;
      for (let i = 0; i < count; i++) {
        const [px, py, pz] = transform(mat, arr[i * 3] * norm, arr[i * 3 + 1] * norm, arr[i * 3 + 2] * norm);
        target.positions.push(px, py, pz);
      }
      if (idx) {
        const ia = idx.getArray();
        for (let i = 0; i < ia.length; i++) target.indices.push(base + ia[i]);
      }
    }
  }
  for (const child of node.listChildren()) walk(child, mat, group);
}

for (const child of scene.listChildren()) walk(child, identity(), null);

const chunks = [];
const header = Buffer.alloc(12);
header.write('ANAT', 0, 'ascii');
header.writeUInt32LE(1, 4);
header.writeUInt32LE(GROUPS.length, 8);
chunks.push(header);

for (const g of GROUPS) {
  const t = groups.get(g);
  const nameBuf = Buffer.from(g, 'utf8');
  const meta = Buffer.alloc(12 + nameBuf.length);
  meta.writeUInt32LE(nameBuf.length, 0);
  nameBuf.copy(meta, 4);
  meta.writeUInt32LE(t.positions.length / 3, 4 + nameBuf.length);
  meta.writeUInt32LE(t.indices.length, 8 + nameBuf.length);
  chunks.push(meta);

  const posBuf = Buffer.alloc(t.positions.length * 4);
  for (let i = 0; i < t.positions.length; i++) posBuf.writeFloatLE(t.positions[i], i * 4);
  chunks.push(posBuf);

  const idxBuf = Buffer.alloc(t.indices.length * 4);
  for (let i = 0; i < t.indices.length; i++) idxBuf.writeUInt32LE(t.indices[i], i * 4);
  chunks.push(idxBuf);
  console.log(`${g}: ${t.positions.length / 3} vertices, ${t.indices.length / 3} triangles`);
}

fs.writeFileSync(output, Buffer.concat(chunks));
console.log(`wrote ${output} (${(fs.statSync(output).size / 1048576).toFixed(2)} MB)`);
