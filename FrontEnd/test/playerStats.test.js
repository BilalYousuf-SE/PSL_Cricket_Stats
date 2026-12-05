import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  ballsFromOvers,
  computeBattingAverage,
  computeBowlingAverage,
  computeBowlingEconomy,
  computeBowlingStrikeRate,
  computeStrikeRate,
} from '../src/playerStats.js';

test('batting average uses precomputed average or dismissals, never innings', () => {
  assert.equal(computeBattingAverage({ totalRuns: 120, innings: 4, dismissals: 2, average: 60 }), '60.00');
  assert.equal(computeBattingAverage({ totalRuns: 120, innings: 4, dismissals: 3 }), '40.00');
  assert.equal(computeBattingAverage({ totalRuns: 85, innings: 2, dismissals: 0, average: null }), '—');
  assert.equal(computeStrikeRate({ totalRuns: 45, totalBallsFaced: 30 }), '150.00');
});

test('bowling rates handle base-6 overs notation and zero denominators', () => {
  assert.equal(ballsFromOvers('6.3'), 39);
  assert.equal(ballsFromOvers('0.0'), 0);
  const bowling = { totalWickets: 6, totalRunsConceded: 42, overs: '6.3' };
  assert.equal(computeBowlingEconomy(bowling), '6.46');
  assert.equal(computeBowlingAverage(bowling), '7.00');
  assert.equal(computeBowlingStrikeRate(bowling), '6.50');
  assert.equal(computeBowlingAverage({ totalWickets: 0, totalRunsConceded: 18, overs: '2.0' }), '—');
});
