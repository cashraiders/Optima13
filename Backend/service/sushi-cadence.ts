export type RollStyle = "maki" | "uramaki" | "temaki";
export type BatchInput = { style: RollStyle; rolls: number; mats: number };
export type BatchPlan = BatchInput & {
  riceGrams: number; noriHalfSheets: number; pieces: number;
  firstPlateSeconds: number; boardDoneSeconds: number; matsDoneSeconds: number; readySeconds: number;
};
export const styles: RollStyle[] = ["maki", "uramaki", "temaki"];
const cadence = {
  maki:    { rice: 90, halfSheets: 2, pieces: 8, slice: 24, roll: 66, plate: 18 },
  uramaki: { rice: 110, halfSheets: 2, pieces: 8, slice: 30, roll: 91, plate: 22 },
  temaki:  { rice: 55, halfSheets: 1, pieces: 1, slice: 19, roll: 35, plate: 11 },
} as const;

export function readBatchInput(raw: unknown): BatchInput | undefined {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return;
  const fields = raw as Record<string, unknown>;
  if (Object.keys(fields).some(key => !["style", "rolls", "mats"].includes(key))) return;
  const { style, rolls, mats } = fields;
  if (typeof style !== "string" || !styles.includes(style as RollStyle)) return;
  if (typeof rolls !== "number" || !Number.isInteger(rolls) || rolls < 1 || rolls > 48) return;
  if (typeof mats !== "number" || !Number.isInteger(mats) || mats < 1 || mats > 4) return;
  return { style: style as RollStyle, rolls, mats };
}

/** A single board feeds parallel rolling mats. The pass plates one roll at a time. */
export function planService(input: BatchInput): BatchPlan {
  const rhythm = cadence[input.style];
  const mats = Array<number>(input.mats).fill(0);
  let board = 0, pass = 0, first = 0;
  for (let roll = 0; roll < input.rolls; roll++) {
    board += rhythm.slice;
    const free = mats.indexOf(Math.min(...mats));
    mats[free] = Math.max(board, mats[free]) + rhythm.roll;
    pass = Math.max(pass, mats[free]) + rhythm.plate;
    if (roll === 0) first = pass;
  }
  return { ...input, riceGrams: rhythm.rice * input.rolls, noriHalfSheets: rhythm.halfSheets * input.rolls,
    pieces: rhythm.pieces * input.rolls, boardDoneSeconds: board, matsDoneSeconds: Math.max(...mats),
    firstPlateSeconds: first, readySeconds: pass };
}

export function serviceWorksheet(style: RollStyle): { schemaVersion: number; plans: BatchPlan[] } {
  const plans: BatchPlan[] = [];
  for (let rolls = 1; rolls <= 48; rolls++) {
    for (let mats = 1; mats <= 4; mats++) plans.push(planService({ style, rolls, mats }));
  }
  return { schemaVersion: 1, plans };
}
