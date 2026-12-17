/** A measurement for display: four significant digits, scientific outside a readable range. */
export function formatValue(value: number): string {
  if (!Number.isFinite(value)) return '–';
  if (value === 0) return '0';
  const magnitude = Math.floor(Math.log10(Math.abs(value)));
  if (magnitude >= 5 || magnitude < -3) return value.toExponential(3);
  return value.toFixed(Math.max(0, 3 - magnitude));
}

export function formatSeconds(seconds: number): string {
  return `${seconds.toFixed(2)} s`;
}
