// Flat shading for posters that approximates the view's lit material:
// Bevy's StandardMaterial (roughness 0.55, dielectric) under the two
// directional lights and the ambient light of crates/view/src/scene.rs, at
// the default exposure, tone mapped with Khronos PBR Neutral (style.rs).

type Vec3 = [number, number, number];

const normalize = (v: Vec3): Vec3 => {
  const length = Math.hypot(v[0], v[1], v[2]) || 1;
  return [v[0] / length, v[1] / length, v[2] / length];
};
const dot = (a: Vec3, b: Vec3) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

/** `Exposure::BLENDER` (EV100 9.7): what Bevy multiplies every light by. */
const exposure = 2 ** -9.7 / 1.2;
/** Directions towards the key and fill lights (`scene.rs`), with their illuminance in lux. */
const lights: readonly { direction: Vec3; illuminance: number }[] = [
  { direction: normalize([3, 6, 4]), illuminance: 5500 },
  { direction: normalize([-4, -1, -3]), illuminance: 1600 },
];
const ambientBrightness = 450;
const perceptualRoughness = 0.55;
const roughness = perceptualRoughness ** 2;
/** Reflectance 0.5 of a dielectric. */
const f0 = 0.04;

const fSchlick = (f0: number, f90: number, voh: number) => f0 + (f90 - f0) * (1 - voh) ** 5;

/** Bevy's `F_AB` polynomial (environment BRDF scale and bias). */
function fAB(perceptual: number, nov: number): [number, number] {
  const r = [-1 * perceptual + 1, -0.0275 * perceptual + 0.0425, -0.572 * perceptual + 1.04, 0.022 * perceptual - 0.04];
  const a004 = Math.min(r[0]! * r[0]!, 2 ** (-9.28 * nov)) * r[0]! + r[1]!;
  return [Math.max(-1.04 * a004 + r[2]!, 5e-5), Math.max(1.04 * a004 + r[3]!, 5e-5)];
}

/** Linear radiance of a surface with linear `albedo`, normal `n` (facing the viewer) seen along `v` (towards the eye). */
function radiance(albedo: Vec3, n: Vec3, v: Vec3): Vec3 {
  const nov = Math.max(dot(n, v), 1e-4);
  const [diffuseScale] = fAB(1, nov);
  const [specScale, specBias] = fAB(perceptualRoughness, nov);
  const specularAmbient = f0 * specScale + specBias;
  const out: Vec3 = albedo.map((c) => (c * diffuseScale + specularAmbient) * ambientBrightness) as Vec3;
  for (const { direction: l, illuminance } of lights) {
    const nol = dot(n, l);
    if (nol <= 0) continue;
    const h = normalize([l[0] + v[0], l[1] + v[1], l[2] + v[2]]);
    const noh = Math.max(dot(n, h), 0);
    const loh = Math.max(dot(l, h), 0);
    // Burley diffuse and GGX specular, as in Bevy's pbr_lighting.
    const f90 = 0.5 + 2 * roughness * loh * loh;
    const diffuse = (fSchlick(1, f90, nol) * fSchlick(1, f90, nov)) / Math.PI;
    const a = noh * roughness;
    const k = roughness / (1 - noh * noh + a * a);
    const d = (k * k) / Math.PI;
    const a2 = roughness * roughness;
    const lambdaV = nol * Math.sqrt((nov - a2 * nov) * nov + a2);
    const lambdaL = nov * Math.sqrt((nol - a2 * nol) * nol + a2);
    const specular = d * (0.5 / (lambdaV + lambdaL)) * fSchlick(f0, 1, loh);
    for (let i = 0; i < 3; i++) out[i] = out[i]! + (albedo[i]! * diffuse + specular) * illuminance * nol;
  }
  return out.map((c) => c * exposure) as Vec3;
}

/** Khronos PBR Neutral, as Bevy's `tonemapping_pbr_neutral`. */
export function pbrNeutral(color: Vec3): Vec3 {
  const start = 0.8 - 0.04;
  const desaturation = 0.15;
  const x = Math.min(color[0], color[1], color[2]);
  const offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
  const c = color.map((v) => v - offset) as Vec3;
  const peak = Math.max(c[0], c[1], c[2]);
  if (peak < start) return c;
  const d = 1 - start;
  const newPeak = 1 - (d * d) / (peak + d - start);
  const g = 1 - 1 / (desaturation * (peak - newPeak) + 1);
  return c.map((v) => (v * newPeak) / peak + (newPeak - (v * newPeak) / peak) * g) as Vec3;
}

/** sRGB component to linear. */
export const toLinear = (c: number) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
/** Linear component to sRGB, clamped to [0, 1]. */
export const toSrgb = (c: number) => {
  const v = Math.min(Math.max(c, 0), 1);
  return v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055;
};

/**
 * The sRGB colour the lit view shows for a triangle of linear colour
 * `albedo` with (unit) normal `normal`, seen along `view` (towards the eye).
 * Materials are double sided: a normal facing away is turned round.
 */
export function shade(albedo: Vec3, normal: Vec3, view: Vec3): Vec3 {
  const n = dot(normal, view) < 0 ? (normal.map((c) => -c) as Vec3) : normal;
  return pbrNeutral(radiance(albedo, n, view)).map(toSrgb) as Vec3;
}
