import { pick } from './fields.js';

export function formatRate(value) {
  if (value === undefined || value === null || value === '') return '—';
  const num = Number(value);
  return Number.isFinite(num) ? num.toFixed(2) : '—';
}

// Cricket batting average is runs divided by dismissals (never innings).
// When a batter has never been dismissed (0 outs), average is undefined ('—').
export function computeBattingAverage(batting) {
  const precomputed = pick(batting, ['average'], null);
  if (precomputed != null) return formatRate(precomputed);
  const runs = pick(batting, ['totalRuns'], null);
  const outs = pick(batting, ['dismissals'], null);
  if (runs == null || !outs) return '—';
  return (Number(runs) / Number(outs)).toFixed(2);
}

export function computeStrikeRate(batting) {
  const precomputed = pick(batting, ['strikeRate'], null);
  if (precomputed != null) return formatRate(precomputed);
  const runs = pick(batting, ['totalRuns'], null);
  const balls = pick(batting, ['totalBallsFaced'], null);
  if (runs == null || !balls) return '—';
  return ((Number(runs) / Number(balls)) * 100).toFixed(2);
}

// Cricket overs notation (e.g. 3.4) means 3 overs + 4 balls = 22 balls.
export function ballsFromOvers(overs) {
  if (overs == null || overs === '') return 0;
  const text = String(overs).trim();
  if (!text) return 0;
  const [wholePart, ballPart = '0'] = text.split('.');
  const whole = Number(wholePart);
  const balls = Number(ballPart.slice(0, 1) || 0);
  if (!Number.isFinite(whole) || !Number.isFinite(balls)) return 0;
  return whole * 6 + balls;
}

export function computeBowlingEconomy(bowling) {
  const precomputed = pick(bowling, ['economy'], null);
  if (precomputed != null) return formatRate(precomputed);
  const runs = pick(bowling, ['totalRunsConceded'], null);
  const balls = pick(bowling, ['ballsBowled'], null) ?? ballsFromOvers(pick(bowling, ['overs'], null));
  if (runs == null || !balls) return '—';
  return ((Number(runs) * 6) / Number(balls)).toFixed(2);
}

export function computeBowlingAverage(bowling) {
  const precomputed = pick(bowling, ['average'], null);
  if (precomputed != null) return formatRate(precomputed);
  const runs = pick(bowling, ['totalRunsConceded'], null);
  const wickets = pick(bowling, ['totalWickets'], null);
  if (runs == null || !wickets) return '—';
  return (Number(runs) / Number(wickets)).toFixed(2);
}

export function computeBowlingStrikeRate(bowling) {
  const precomputed = pick(bowling, ['strikeRate'], null);
  if (precomputed != null) return formatRate(precomputed);
  const balls = pick(bowling, ['ballsBowled'], null) ?? ballsFromOvers(pick(bowling, ['overs'], null));
  const wickets = pick(bowling, ['totalWickets'], null);
  if (!balls || !wickets) return '—';
  return (Number(balls) / Number(wickets)).toFixed(2);
}
