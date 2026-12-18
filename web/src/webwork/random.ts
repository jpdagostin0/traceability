/** A small seeded PRNG (mulberry32): uniform floats in [0, 1). */
export function mulberry32(seed: number): () => number {
  let state = seed >>> 0;
  return () => {
    state = (state + 0x6d2b79f5) >>> 0;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/** A fresh seed for a new version of a problem. */
export const newSeed = () => Math.floor(Math.random() * 2 ** 31);

/** PG's `random(begin, end, step)`: one of begin, begin + step, ..., not past end. */
export function pgRandom(random: () => number, begin: number, end: number, step = 1): number {
  if (!(step > 0)) throw new Error('random: the step must be positive');
  const count = Math.floor((end - begin) / step + 1e-9) + 1;
  if (count < 1) throw new Error(`random: no values between ${begin} and ${end}`);
  // Round away float noise from fractional steps (random(0.1, 0.9, 0.1)).
  return Number((begin + step * Math.floor(random() * count)).toPrecision(12));
}

/** PG's `non_zero_random`: like `random`, never 0. */
export function pgNonZeroRandom(random: () => number, begin: number, end: number, step = 1): number {
  for (let i = 0; i < 1000; i++) {
    const value = pgRandom(random, begin, end, step);
    if (value !== 0) return value;
  }
  throw new Error(`non_zero_random: only 0 lies between ${begin} and ${end}`);
}

/** PG's `list_random`: one of the items. */
export function pgListRandom<T>(random: () => number, items: T[]): T {
  if (items.length === 0) throw new Error('list_random needs at least one item');
  return items[Math.floor(random() * items.length)];
}
