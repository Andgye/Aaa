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

// glTF normals must use the inverse-transpose of the world transform.
function transformNormal(m, x, y, z) {
  const a=m[0], b=m[4], c=m[8], d=m[1], e=m[5], f=m[9], g=m[2], h=m[6], i=m[10];
  const A=e*i-f*h, B=f*g-d*i, C=d*h-e*g;
  const D=c*h-b*i, E=a*i-c*g, F=b*g-a*h;
  const G=b*f-c*e, H=c*d-a*f, I=a*e-b*d;
  const det=a*A+b*B+c*C;
  let nx, ny, nz;
  if (Math.abs(det) > 1e-12) {
    nx=(A*x+B*y+C*z)/det;
    ny=(D*x+E*y+F*z)/det;
    nz=(G*x+H*y+I*z)/det;
  } else {
    nx=a*x+b*y+c*z; ny=d*x+e*y+f*z; nz=g*x+h*y+i*z;
  }
  const len=Math.hypot(nx,ny,nz)||1;
  return [nx/len,ny/len,nz/len];
}

const groups = new Map(GROUPS.map((g) => [g, { positions: [], normals: [], indices: [] }]));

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
      const localPositions = [];
      for (let i = 0; i < count; i++) {
        const [px, py, pz] = transform(mat, arr[i * 3] * norm, arr[i * 3 + 1] * norm, arr[i * 3 + 2] * norm);
        localPositions.push(px, py, pz);
        target.positions.push(px, py, pz);
      }

      const localIndices = idx
        ? Array.from(idx.getArray())
        : Array.from({ length: count }, (_, i) => i);
      for (const index of localIndices) target.indices.push(base + index);

      const normalAttr = prim.getAttribute('NORMAL');
      if (normalAttr) {
        const na = normalAttr.getArray();
        const normalType = normalAttr.getComponentType();
        const normalNorm = normalAttr.getNormalized() ? (
          normalType === 5122 ? 1 / 32767 :
          normalType === 5120 ? 1 / 127 :
          normalType === 5123 ? 1 / 65535 :
          normalType === 5121 ? 1 / 255 : 1
        ) : 1;
        for (let i = 0; i < count; i++) {
          const [nx, ny, nz] = transformNormal(
            mat, na[i * 3] * normalNorm, na[i * 3 + 1] * normalNorm, na[i * 3 + 2] * normalNorm
          );
          target.normals.push(nx, ny, nz);
        }
      } else {
        // Fallback: accumulate adjacent face normals for smooth shading.
        const smooth = Array.from({ length: count }, () => [0, 0, 0]);
        for (let i = 0; i + 2 < localIndices.length; i += 3) {
          const ia = localIndices[i], ib = localIndices[i + 1], ic = localIndices[i + 2];
          const ax=localPositions[ia*3], ay=localPositions[ia*3+1], az=localPositions[ia*3+2];
          const bx=localPositions[ib*3], by=localPositions[ib*3+1], bz=localPositions[ib*3+2];
          const cx=localPositions[ic*3], cy=localPositions[ic*3+1], cz=localPositions[ic*3+2];
          const ux=bx-ax, uy=by-ay, uz=bz-az, vx=cx-ax, vy=cy-ay, vz=cz-az;
          const face=[uy*vz-uz*vy, uz*vx-ux*vz, ux*vy-uy*vx];
          for (const vi of [ia,ib,ic]) {
            smooth[vi][0]+=face[0]; smooth[vi][1]+=face[1]; smooth[vi][2]+=face[2];
          }
        }
        for (const n of smooth) {
          const len=Math.hypot(...n)||1;
          target.normals.push(n[0]/len,n[1]/len,n[2]/len);
        }
      }
    }
  }
  for (const child of node.listChildren()) walk(child, mat, group);
}

for (const child of scene.listChildren()) walk(child, identity(), null);

const chunks = [];
const header = Buffer.alloc(12);
header.write('ANAT', 0, 'ascii');
header.writeUInt32LE(2, 4);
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

  const normalBuf = Buffer.alloc(t.normals.length * 4);
  for (let i = 0; i < t.normals.length; i++) normalBuf.writeFloatLE(t.normals[i], i * 4);
  chunks.push(normalBuf);

  const idxBuf = Buffer.alloc(t.indices.length * 4);
  for (let i = 0; i < t.indices.length; i++) idxBuf.writeUInt32LE(t.indices[i], i * 4);
  chunks.push(idxBuf);
  console.log(`${g}: ${t.positions.length / 3} vertices, ${t.indices.length / 3} triangles, normals=${t.normals.length / 3}`);
}

fs.writeFileSync(output, Buffer.concat(chunks));
console.log(`wrote ${output} (${(fs.statSync(output).size / 1048576).toFixed(2)} MB)`);
