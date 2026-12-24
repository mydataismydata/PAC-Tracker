-- Keep 21 special-election rows out, because the general already holds them.
--
-- Run on the ingest machine only. Sixteen were recorded before the special
-- elections were swept, and never came in. Five spelled the payee another way
-- ("NATHAN, BRYAN" for "NATHAN, BRIAN"), came in, and are deleted here. The
-- next delta carries both to the deployment box.
--
-- What happened. The state lists some committee filings under a special
-- election and again under the 2026 general. The ingest drops a second listing
-- that is alike in every field. These 21, worth $24,708.78, were retyped by the
-- filer between the two: a missing ZIP code, a street number spelled out, a
-- purpose worded another way. Payer, payee, day and amount all agree, but for
-- the spelling of five payees.
--
-- Left alone, because they are payments of their own: the shares of one
-- invoice the Florida Republican Senatorial Campaign Committee filed per
-- candidate, and the second $250.00 the State Council of Machinists filed to
-- Brian Nathan on 2026-02-02.
--
-- Safe to run twice: a hash already recorded is skipped.
BEGIN;

INSERT INTO transaction_tombstones (id, source_row_hash, source_id, reason)
SELECT gen_random_uuid(), v.hash, (SELECT id FROM sources WHERE key = 'fl-doe'),
       'listed under another election too'
  FROM (VALUES
  ('916c2e8224305e177cfac4ed31092c71'), -- 20260324-S01  78 Political Committee (PAC) / NATHAN, BRYAN  2026-02-23  $1,000.00
  ('aa041c4fbfa0a6a188b44a70d30eb105'), -- 20260324-S01  Engage Y'all PAC Florida, Inc. (PAC) / BLUE WAVE POLITICAL PARTNERS LLC  2026-02-23  $2,000.00
  ('2165e7ae297944f3c51c5a35bce14038'), -- 20260324-S01  Florida House Democratic Campaign Commit (PAP) / HANCOCK WHITNEY BANK  2026-02-17  $30.00
  ('e8490b9d490beabefacb5c4e1cff98c5'), -- 20260324-S01  Northern Palm Beach County Political Act (PAC) / MAPLES, JON  2026-01-30  $500.00
  ('26673828c6dd839d545603c96d13e3d6'), -- 20261103-S01  Palm Beach Patriots (PAC) / PALM BEACH PARKING  2026-10-07  $6.65
  ('347345c8862a61399337432f60672e26'), -- 20260324-S01  Business Political Action Committee of P (PAC) / JON MAPLES CAMPAIGN  2025-12-08  $1,000.00
  ('7ba73de33a2c8f6ce04c138170bfed8f'), -- 20260324-S01  Engage Y'all PAC Florida, Inc. (PAC) / BRIAN NATHAN CAMPAIGN FUND  2026-02-17  $1,000.00
  ('f60d89702fb033377efdba810d3606be'), -- 20260324-S01  Florida Democratic Party (PTY) / BLUE VELOCITY CONSULTING, LLC  2026-03-06  $4,722.59
  ('953063a8272524401a12d460a54ec721'), -- 20260324-S01  Florida Democratic Party (PTY) / BLUE VELOCITY CONSULTING, LLC  2026-03-06  $8,810.67
  ('309971fc53979399dc28496b860e791c'), -- 20260324-S03  78 Political Committee (PAC) / BROWARD DEMOCRATIC PARTY  2026-01-13  $3,000.00
  ('78b58f93ef00c21ea181fe9e0036c335'), -- 20260324-S03  78 Political Committee (PAC) / INTUIT QBOOKS  2026-02-10  $38.00
  ('91a396ea48363588380c8b467930fe94'), -- 20260324-S03  78 Political Committee (PAC) / INTUIT QBOOKS  2026-01-12  $38.00
  ('3ad797b8665641d0814c84d40dbe2b0b'), -- 20260324-S03  Florida State Council of Machinist (PAC) / NATHAN, BRIAN  2026-02-02  $250.00
  ('2b780b51ab7b335044ad7b5b95838868'), -- 20260324-S03  Polk County Firefighters PAC (PAC) / HOLLEY HILARY  2026-03-07  $1,000.00
  ('472ef7f4eb030b99bcaa0c25b6ed5124'), -- 20261103-S01  Committee of Automotive Retailers Politi (PAC) / CHRIS NOCCO CAMPAIGN FUND  2026-09-30  $1,000.00
  ('d4849fba3cec0fe70b61d525514e0287'), -- 20261103-S01  Palm Beach Patriots (PAC) / STARLINK  2026-10-27  $55.00
  ('0ea80a9fbc88b185889036a52dbcf12d'), -- 20261103-S01  Palm Beach Patriots (PAC) / PALM BEACH PARKING  2026-10-27  $17.90
  ('c55f4745c2be671d1b1547ab5b74686b'), -- 20261103-S01  Palm Beach Patriots (PAC) / ROJAS CANDACE  2026-10-07  $200.00
  ('67542e2ed72020cb21ce6ae5ffd7a35c'), -- 20261103-S01  Palm Beach Patriots (PAC) / GOOGLE  2026-10-13  $1.99
  ('16acb390a527f47b6a74148602036496'), -- 20261103-S01  Palm Beach Patriots (PAC) / GODADDY  2026-10-07  $32.98
  ('57701bdf20050ab019928dbe2a5cba5f')  -- 20261103-S01  Palm Beach Patriots (PAC) / PNC BANK  2026-10-07  $5.00
  ) AS v(hash)
 WHERE NOT EXISTS (
   SELECT 1 FROM transaction_tombstones d
    WHERE d.source_row_hash = v.hash AND d.reason = 'listed under another election too'
 );

SELECT set_config('pactracker.delete_reason', 'listed under another election too', true);
DELETE FROM transactions t USING transaction_tombstones d
 WHERE t.source_row_hash = d.source_row_hash AND d.reason = 'listed under another election too';

COMMIT;
