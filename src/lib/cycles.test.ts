import { test } from 'node:test';
import assert from 'node:assert/strict';
import { PgDialect } from 'drizzle-orm/pg-core';
import { CYCLES, derivedCycleSql, electionsSharingFilings, isSpecialElection } from './cycles';

test('a special election is told from a general and from an IRS period', () => {
  assert.equal(isSpecialElection('20270406-S01'), true);
  assert.equal(isSpecialElection('20261103-GEN'), false);
  assert.equal(isSpecialElection('8872-2026-06-30'), false);
});

test('a special can share a filing with every general and every other special', () => {
  const others = electionsSharingFilings('20270406-S01');
  assert.ok(others.includes('20261103-GEN'));
  assert.ok(others.includes('20270406-S02'));
  assert.ok(!others.includes('20270406-S01'));
});

test('a general is compared with specials only', () => {
  const others = electionsSharingFilings('20261103-GEN');
  assert.ok(others.length > 0);
  assert.ok(others.every(isSpecialElection));
  assert.deepEqual(electionsSharingFilings('All'), []);
});

test('the cycle expression puts each special in the general its day falls in', () => {
  const text = new PgDialect().sqlToQuery(derivedCycleSql('t')).sql;
  // Text order is date order, so the first bound at or past the day wins. An
  // election held on the general's own day belongs to that general.
  const bounds = [...text.matchAll(/left\(t\.election_cycle, 8\) <= '(\d{8})' THEN '([^']+)'/g)];
  assert.equal(bounds.length, CYCLES.length);
  const cycleOf = (id: string) => bounds.find((b) => id.slice(0, 8) <= b[1])?.[2];
  assert.equal(cycleOf('20260324-S01'), '20261103-GEN');
  assert.equal(cycleOf('20261103-S01'), '20261103-GEN');
  assert.equal(cycleOf('20270406-S01'), '20281107-GEN');
});
