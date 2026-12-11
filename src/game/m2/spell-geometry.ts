// Shared by the existing spell effects and their read-only command preview.
export const stormHammerRadius = 400;

export function heroSweepGeometry(skillId: string, rank: number) {
  switch (skillId) {
    case 'A344': return { range: 630 + 250 * rank, radiusStart: 150, radiusEnd: 150 };
    case 'A342': return { range: 800, radiusStart: 400, radiusEnd: 400 };
    case 'A008': return { range: 600, radiusStart: rank === 2 ? 120 : 125, radiusEnd: 600 };
    case 'A019': return { range: 1500, radiusStart: 200 + (rank - 1) * 50, radiusEnd: 200 };
    case 'A076': return { range: 1500, radiusStart: 500, radiusEnd: 500 };
    case 'A162': return { range: 2000, radiusStart: 200, radiusEnd: 200 };
    case 'A170': return { range: 700, radiusStart: 200, radiusEnd: 400 };
    case 'A186': return { range: 1000, radiusStart: 300, radiusEnd: 500 };
    case 'A064': return { range: 1000, radiusStart: 300, radiusEnd: 500 };
    case 'A189': case 'A191': return { range: 1500, radiusStart: 400, radiusEnd: 400 };
    case 'A223': return { range: 1000, radiusStart: 225, radiusEnd: 100 };
  }
}

export function transverseSpellWave(name: string) {
  return name === 'i279' || name === 'A170' || name === 'A001' || name === 'A008' || name === 'A162';
}

// These radii are consumed by both the authoritative effects and their preview.
export const pointSpellRadii = {
  A376: 300, A368: 375, A369: 500, A363: 400, A367: 400, A316: 500, A322: 300, A323: 400, A327: 600, A328: 500, A335: 400, A358: 400, A337: 800, A338: 600, A339: 2000, A343: 400,
  A237: 600, A233: 600, A234: 600, A108: 500, A174: 500, A175: 500,
  A205: 400, A197: 600, A208: 400, A132: 500, A080: 350, A085: 550,
  A101: 800, A102: 300, A065: 300, T313: 500, T315: 400, T323: 300, A106: 500, A191: 600, A198: 500,
} as const;
export function pointSpellRadius(skillId: string, rank: number, distance = 0): number | undefined {
  if (skillId === 'A367') return 400 + 100 * Math.min(4, Math.floor(distance / 1000));
  if (skillId === 'A180') return [250, 300, 350, 400, 450, 500][rank - 1];
  if (skillId === 'A201') return 390 + 10 * rank;
  if (skillId === 'A203') return 400 + 20 * rank;
  if (skillId === 'A028') return [300, 350, 400, 450, 500, 600][rank - 1];
  return pointSpellRadii[skillId as keyof typeof pointSpellRadii];
}
export const zoneGeometry = {
  A236: { distances: [200, 400, 600, 800, 1000, 1200], radius: 200 },
  A171: { distances: [220, 440, 660, 880, 1100, 1320, 1540], radius: 200 },
  A172: { distances: [300, 600, 900, 1200, 1500], radius: 150 },
  A152: { distances: [300, 600, 900], radius: 300 },
} as const;
export const monkeyFormation = [[5, 400], [9, 800]] as const;
export const serpentWardRadius = 300;
export const marchGeometry = { halfWidth: 450, range: 900, radius: 50 };
export const wildAxesGeometry = { range: 1200, turnDistance: 400, turnOffset: 150, radius: 200 };

export const ghostFleetGeometry = { startDistance: 1800, range: 1400, radius: 425 };
export const calldownSlowRadius = 500;
