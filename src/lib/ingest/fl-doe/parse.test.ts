import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseContributionTsv, parseExpenditureTsv } from './parse';

const contribution = ['78 Political Committee (PAC)', '01/16/2026', '5.00', 'CHE', 'DOE JANE', '1 MAIN ST', 'TAMPA, FL 33601', '', ''].join('\t');
const payment = ['Florida Cow PAC (PAC)', '11/05/2025', '1000.00', 'SAMANTHA SCOTT CAMPAIGN', '1 MAIN ST', 'OCALA, FL 34470', 'CONTRIBUTION', 'CAN'].join('\t');

test('one contribution listed under a special and a general points at itself', () => {
  const [special] = parseContributionTsv(contribution, { electionCycle: '20260324-S03' }).rows;
  const [general] = parseContributionTsv(contribution, { electionCycle: '20261103-GEN' }).rows;
  assert.notEqual(special.rowHash, general.rowHash);
  assert.ok(special.otherListingHashes?.includes(general.rowHash));
  assert.ok(general.otherListingHashes?.includes(special.rowHash));
});

test('one payment listed under a special and a general points at itself', () => {
  const [special] = parseExpenditureTsv(payment, { electionCycle: '20260324-S02' }).rows;
  const [general] = parseExpenditureTsv(payment, { electionCycle: '20261103-GEN' }).rows;
  assert.ok(special.otherListingHashes?.includes(general.rowHash));
  assert.ok(general.otherListingHashes?.includes(special.rowHash));
});

test('a payment with another purpose is another payment', () => {
  const [special] = parseExpenditureTsv(payment, { electionCycle: '20260324-S02' }).rows;
  const [other] = parseExpenditureTsv(payment.replace('CONTRIBUTION', 'POLLING'), { electionCycle: '20261103-GEN' }).rows;
  assert.ok(!special.otherListingHashes?.includes(other.rowHash));
});
