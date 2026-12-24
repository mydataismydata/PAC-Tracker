-- Move 89 committee payments onto the special-election candidates they paid.
--
-- Run on the ingest machine only, after the special elections are loaded.
-- Follow with `pnpm ingest rebuild`; the next delta carries the result.
--
-- What happened. A committee's payment to a candidate and the candidate's
-- receipt are one check, and the rebuild drops the payment when both sit
-- between the same two entities. These 89, worth $84,600.00, named the
-- candidate in a way that landed on another entity: "CHRIS NOCCO CAMPAIGN",
-- "RIZO, ALEX", or the same person's earlier House account. They stood alone
-- until the special elections brought the receipts in, and then each check
-- counted twice.
--
-- Each payment has exactly one unpaired receipt from the same payer, for the
-- same amount, at most 60 days after it or 14 before, and the payee's surname
-- is the candidate's. The other rows of those entities stay where they are.
-- Left out: the Committee of Automotive Retailers' $1,000.00 to Friends of
-- Chris Nocco, which is a committee of its own.
--
-- Reviewed as totals and approved on 2026-12-24.
--
-- Safe to run twice: a row already moved or collapsed matches nothing.
BEGIN;

UPDATE transactions t SET to_entity_id = v.candidate
  FROM (VALUES
  ('6d38601bc39ba2e1db7af2b41daf67b5', '2a244402-a396-4ac2-990a-c089e5686395'::uuid, '970830d2-e596-4374-88a6-3bb79d17839f'::uuid), -- 2026-10-28  $1,000.00  Florida Association of School Administra (PAC) / ROBERT ALONSO CAMPAIGN -> Alonso, Roberto J. (REP)(STR)
  ('f04147e05a12ce9c0b3386bef2a935a4', '2a244402-a396-4ac2-990a-c089e5686395'::uuid, '970830d2-e596-4374-88a6-3bb79d17839f'::uuid), -- 2026-12-11  $1,000.00  Florida Engineers Political Action Commi (PAC) / ROBERT J. ALONSO CAMPAIGN -> Alonso, Roberto J. (REP)(STR)
  ('6627b871a803ce00905b3c89af6f503f', 'f0a20969-07e5-44c8-8514-4c4a03f97b3f'::uuid, 'c62145da-1235-4b13-a1d0-46e1a055181e'::uuid), -- 2026-08-31  $1,000.00  Floridians For Prosperity (PAC) / DAVID BORRERO CAMPAIGN -> Borrero, David (REP)(STS)
  ('2fd27c1964ccd55acdaa9a6b48e38fbe', '8ffce924-e0c0-4194-887c-8e4d549d3d14'::uuid, 'c62145da-1235-4b13-a1d0-46e1a055181e'::uuid), -- 2026-09-01  $1,000.00  New Vision for Our Courts (PAC) / J DAVID BORRERO CAMPAIGN -> Borrero, David (REP)(STS)
  ('6e5a04d57ffa450da62d54e48d5337d5', '8ffce924-e0c0-4194-887c-8e4d549d3d14'::uuid, 'c62145da-1235-4b13-a1d0-46e1a055181e'::uuid), -- 2026-09-12  $500.00  Reaganista PAC (PAC) / DAVID BORRERO CAMPAIGN -> Borrero, David (REP)(STS)
  ('5f2c6f19f755fa53eb4abed0702ea0ea', 'f0a20969-07e5-44c8-8514-4c4a03f97b3f'::uuid, 'c62145da-1235-4b13-a1d0-46e1a055181e'::uuid), -- 2026-09-22  $1,000.00  Conservatives For Effective Government (PAC) / DAVID BORRERO CAMPAIGN -> Borrero, David (REP)(STS)
  ('b0be805a97367f1d4db3090deb92e96c', 'f0a20969-07e5-44c8-8514-4c4a03f97b3f'::uuid, 'c62145da-1235-4b13-a1d0-46e1a055181e'::uuid), -- 2026-09-24  $1,000.00  Preserving Freedom (PAC) / DAVID BORRERO CAMPAIGN (FLSD 39) -> Borrero, David (REP)(STS)
  ('4a0380cbf19ec10784bbb295534ee333', '8ffce924-e0c0-4194-887c-8e4d549d3d14'::uuid, 'c62145da-1235-4b13-a1d0-46e1a055181e'::uuid), -- 2026-10-14  $1,000.00  Florida Thoroughbred Political Action Co (PAC) / DAVID BORRERO CAMPAIGN -> Borrero, David (REP)(STS)
  ('dadfae91c9886da8ae345c4fd2b83e3d', '3387a8e4-4244-45e3-be1d-6f66916a2e69'::uuid, 'cf2c19e1-8e66-4a37-8003-00ebddc65981'::uuid), -- 2025-11-24  $1,000.00  Florida ACRE (PAC) / HOLLEY CAMPAIGN FUND, HILLARY -> Holley, Hilary (REP)(STR)
  ('92f7c3574141d40726f79f24d4516b50', '3387a8e4-4244-45e3-be1d-6f66916a2e69'::uuid, 'cf2c19e1-8e66-4a37-8003-00ebddc65981'::uuid), -- 2025-12-02  $1,000.00  Radiology Political Action Committee (PAC) / HILLARY HOLLEY CAMPAIGN -> Holley, Hilary (REP)(STR)
  ('4cecb3283a7fa4bc0f2f6fb3ad9591cc', '3387a8e4-4244-45e3-be1d-6f66916a2e69'::uuid, 'cf2c19e1-8e66-4a37-8003-00ebddc65981'::uuid), -- 2026-03-12  $500.00  BusinessVoice Inc. (PAC) / HILLARY HOLLEY CAMPAIGN -> Holley, Hilary (REP)(STR)
  ('c88f2463bbee11e2bcfce9be647a26d8', '8aaba4d4-8daa-44ac-8264-92099610d688'::uuid, '980a3158-3392-49f9-b9e3-b99c7936d4ad'::uuid), -- 2026-01-12  $500.00  Florida Recyclers Association, Inc. PC (PAC) / MAPLES, JOHN -> Maples, Jon (REP)(STR)
  ('81d2c95534bea62a60a0e9a4a04e1971', '7a564769-724a-4b07-b461-ce2c4740aa28'::uuid, 'a937c8ff-b20a-4dc5-abef-46655d6a9e90'::uuid), -- 2025-08-14  $1,000.00  Local Union 915 IBEW Political Action Co (PAC) / NATHAN, BRIAN -> Nathan, Brian (DEM)(STS)
  ('b1b5c1e1fc442bc5190b20cf88c4ee66', '7a564769-724a-4b07-b461-ce2c4740aa28'::uuid, 'a937c8ff-b20a-4dc5-abef-46655d6a9e90'::uuid), -- 2025-09-19  $1,000.00  Outside-Inside PAC Fund, Consolidated Lo (PAC) / NATHAN, BRIAN -> Nathan, Brian (DEM)(STS)
  ('9081b5d3acdf17c87c60d61769cb1ba0', '7a564769-724a-4b07-b461-ce2c4740aa28'::uuid, 'a937c8ff-b20a-4dc5-abef-46655d6a9e90'::uuid), -- 2026-02-02  $500.00  UFCW Local 1625 PAC (PAC) / NATHAN, BRIAN -> Nathan, Brian (DEM)(STS)
  ('4ced52cc2ea3b30f7ee687f356f8cea5', '7a564769-724a-4b07-b461-ce2c4740aa28'::uuid, 'a937c8ff-b20a-4dc5-abef-46655d6a9e90'::uuid), -- 2026-02-10  $1,000.00  IBEW Local 606 PAC (PAC) / NATHAN, BRIAN -> Nathan, Brian (DEM)(STS)
  ('e0c834aee198f2dda1b54855dcee734b', '7a564769-724a-4b07-b461-ce2c4740aa28'::uuid, 'a937c8ff-b20a-4dc5-abef-46655d6a9e90'::uuid), -- 2026-02-23  $1,000.00  78 Political Committee (PAC) / NATHAN, BRIAN -> Nathan, Brian (DEM)(STS)
  ('ef82ba3b817365b3201a47a22415ebf8', '7a564769-724a-4b07-b461-ce2c4740aa28'::uuid, 'a937c8ff-b20a-4dc5-abef-46655d6a9e90'::uuid), -- 2026-03-09  $100.00  Democratic Women's Club of Florida Polit (PAC) / NATHAN, BRIAN -> Nathan, Brian (DEM)(STS)
  ('3f0cde7a87074a8465308614158dd3f7', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-13  $1,000.00  Friends of Josie Tomkow (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('3df982fd0de29400f6d02464b04be8f6', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-18  $1,000.00  Helping You (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('35a14bf5c4bb16a1355f16fb98d089b7', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  East Central Florida Chamber Alliance (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('85ec78586c81fb5588e517993cc4427d', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  Florida Chamber of Commerce PAC (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('01160a5d5c9a60eda580dabd9fac5808', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  Florida Free Enterprise Fund (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('dc49aacb7e58d8a38c18da7ae31789df', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  Florida Jobs PAC (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('d08955ffe9839b92f3b2a5fed4cadca8', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  Northeast Florida Chamber Alliance (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('d09c80dffc1c879bbd1eb7327dc29e6b', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  Northwest Florida Chamber Alliance (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('de8fc7accf4d7fd4f9ce6927be0baae3', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  Southeast Florida Chamber Alliance (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('37ea6e6f2893c9adfd93af0d4032abd3', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  Southwest Florida Chamber Alliance (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('76d0c449788edafec253c2e1cd4a1e96', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-05-22  $1,000.00  West Central Florida Chamber Alliance (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('811e6b6cb1151a063a57cf6ec1aa2c94', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-06-11  $1,000.00  Florida Credit Union Political Action Co (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('11861cde814fe35ff00062890ab98475', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-06-11  $1,000.00  GrayRobinson, P.A., Florida Political Ac (PAC) / NOCCO, CHRIS -> Nocco, Chris (REP)(STS)
  ('99295c0e24ecb978445ff7b495b464e2', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-06-11  $1,000.00  The Doctors Company Florida PAC (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('250e0cac886a7ce9466ecb8fef7ad8ed', '4bd74133-8b5f-4f07-be7f-90de70c3c080'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-06-26  $1,000.00  American Fire Sprinkler Association - FL (PAC) / CHRISTOPHER NOCCO CAMPAIGN FUND -> Nocco, Chris (REP)(STS)
  ('362729264e4adbcb87571a067a16c338', '4bd74133-8b5f-4f07-be7f-90de70c3c080'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-06-29  $1,000.00  Florida ACRE (PAC) / NOCCO, CHRISTOPHER -> Nocco, Chris (REP)(STS)
  ('cca0d62dd84c8d676ca58d21e8c77be8', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-08-07  $1,000.00  Florida Bankers Association Political Ac (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('f2ea97375a71b6eb6636046ee2a2a67b', '4bd74133-8b5f-4f07-be7f-90de70c3c080'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-08-11  $1,000.00  FRF Political Committee (PAC) / CHRISTOPHER NOCCO CAMPAIGN FUND -> Nocco, Chris (REP)(STS)
  ('3c49b61b82f02df36d32a6d1e99951e5', '4bd74133-8b5f-4f07-be7f-90de70c3c080'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-08-11  $1,000.00  Orange Lake Resort Alliance (PAC) / CHRISTOPHER NOCCO CAMPAIGN FUND -> Nocco, Chris (REP)(STS)
  ('052ebbe71f7a01e0799a707d70024afc', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-08-24  $500.00  Florida Values Coalition (PAC) / CHRIS NOCCO CAMPAIGN (FLSD 21) -> Nocco, Chris (REP)(STS)
  ('49edc7cc5c1cefe858d7ccd47f8150fd', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-01  $1,000.00  FPF Fire PC (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('517fbd6a14b28fbaac8f8fbd99bd814d', '4bd74133-8b5f-4f07-be7f-90de70c3c080'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-01  $1,000.00  Florida ACRE (PAC) / NOCCO, CHRISTOPHER -> Nocco, Chris (REP)(STS)
  ('4177ba9b89cacda9fd7b390c926a36ee', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-11  $1,000.00  Florida Roofing Sheet Metal & A/C Contra (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('491c06fb4f456ffa2ec2fc5f989ae8b7', '893403a1-63dc-4c76-9fe4-8dc6085877ea'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-17  $1,000.00  Florida Attractions Political Action Com (PAC) / CHRIS NOCCO FOR STATE SENATE -> Nocco, Chris (REP)(STS)
  ('093f228b69675b3a148a0c5ffe35b45c', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-18  $1,000.00  ABC Merit Shop PC (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('024535944505c33e3a36b9803b97042e', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-18  $1,000.00  Florida Natural Gas Political Action Com (PAC) / NOCCO, CHRIS -> Nocco, Chris (REP)(STS)
  ('6e270c648eba1f8fea8eab086a6e3e0e', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-18  $1,000.00  Florida Propane Gas Political Action Com (PAC) / NOCCO, CHRIS -> Nocco, Chris (REP)(STS)
  ('126a662bf0702cf316165a9a060e59f4', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-22  $1,000.00  Florida Gulf Coast Chapter, Associated B (PAC) / NOCCO, CHRIS -> Nocco, Chris (REP)(STS)
  ('4c0d114bb7885ab3dec72112f16f1a4c', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-09-30  $1,000.00  Committee of Automotive Retailers Politi (PAC) / CHRIS NOCCO CAMPAIGN FUND -> Nocco, Chris (REP)(STS)
  ('b4ceb76943b72773fc30bbc6844fe844', '0e537202-3180-4ea8-a112-e1253746d3b1'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-10-08  $1,000.00  Associated Industries of Florida for Eco (PAC) / CHRIS NOCCO CAMPAGN -> Nocco, Chris (REP)(STS)
  ('2994c9b0e2515f050dd3772ec8131b44', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-10-09  $1,000.00  Firefighters of Pasco FIREPAC (PAC) / CHRIS NOCCO CAMPAIGN -> Nocco, Chris (REP)(STS)
  ('36e4525b2c879cb52ae1926fd871635e', '7e8d3503-cec1-442f-95ce-9ea28b0c8118'::uuid, 'abc789dd-4fbb-41e6-a4ad-04b46c2f432c'::uuid), -- 2026-10-14  $1,000.00  Florida Recyclers Association, Inc. PC (PAC) / NOCCO, CHRIS -> Nocco, Chris (REP)(STS)
  ('769661ff42d752d199c80d212a6d2714', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-02  $1,000.00  EC-PAC (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('e28081aecba7c8e2b0b862aaa0bad8a4', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-12  $500.00  Reaganista PAC (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('dd5cbb82269262d19efd1d18b043cc32', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-14  $1,000.00  GrayRobinson Employees for a Better Flor (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('d2025b984c100047ded2e7202d6ffade', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-15  $1,000.00  Floridians Solving Problems (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('5f3754ba24d323133db81fbd60d09602', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-15  $500.00  Miami-Dade Victory Coalition (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('b147695efedced025c64748fb9f9a085', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-17  $1,000.00  Conservatives for Good Government (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('88fac6d3dd691e429ec2a7e6068e09ce', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-17  $1,000.00  Floridians for Home Rule PAC (PAC) / RIZO, ALEX -> Rizo, Alex (REP)(STS)
  ('6d20c0c3de8b7606b7965313dbbf97d1', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-17  $1,000.00  Friends of Debbie Mayfield (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('37181f43284357457873e8c32de0c15f', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-22  $1,000.00  Launching Florida's Future (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('5b05ab8e89eefa143bbc3a40869d82fe', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-22  $1,000.00  Maritime Leadership Committee (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('281b41b322833b71e5c454205f25b747', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-23  $1,000.00  The Committee for Florida Justice Reform (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('3a733781e332a7d5a14d945142c609f8', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-24  $1,000.00  FPF Fire PC (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('d26bc2b90c419e23cb33687cd03eb69b', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-25  $1,000.00  Friends of Mike Giallombardo (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('0e70367b638876336267874e6b094148', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-28  $1,000.00  Floridians for Conservative Values (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('8cdff6f08dfe62bd78fad1a2cda2fdd8', '9490f991-633b-4579-999d-d5b411735297'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-28  $1,000.00  Hialeah Firefighters PAC (PAC) / RIZO, ALEX -> Rizo, Alex (REP)(STS)
  ('1d15ecb7193529d4ffba198d1cdd1256', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-29  $1,000.00  FAIAPAC (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('25fd98de30f8c4bfebd92b5291b44fe9', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-09-29  $1,000.00  IMPACT (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('77737aba611ed4d0eb4d0f0a66f87020', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-10-01  $1,000.00  Florida Beverage PAC (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('c21c318303230f89a126fcffda69def9', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-10-01  $1,000.00  Friends of Sarasota (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('5513a27a85f0f7c801bae54d186f4a64', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-10-03  $1,000.00  Growing Florida's Leadership (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('9ea158e53a49912557eb3db80d517f93', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-10-06  $1,000.00  Florida Cow PAC (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('fdd61631df0c31d7af644a1e782322d4', '687e6deb-cb94-4811-89a8-ca699119d6c7'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-10-12  $1,000.00  Florida Home Builders PAC (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('ab97d17ba1e6e51a7d1eb0bb278315a1', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-10-14  $1,000.00  Florida Chamber of Commerce PAC (PAC) / ALEX  RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('15441d6a3b7db680f7f78fe9165c7ec7', '9490f991-633b-4579-999d-d5b411735297'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-12-02  $1,000.00  Central Florida Citizens for Justice (PAC) / RIZO, ALEX -> Rizo, Alex (REP)(STS)
  ('6718d18abf3af90a108152a670229f66', '9490f991-633b-4579-999d-d5b411735297'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-12-02  $1,000.00  Florida Justice PAC (PAC) / RIZO, ALEX -> Rizo, Alex (REP)(STS)
  ('88df021e092860be8650240a1059c644', '9490f991-633b-4579-999d-d5b411735297'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-12-02  $1,000.00  North Florida Citizens for Justice (PAC) / RIZO, ALEX -> Rizo, Alex (REP)(STS)
  ('596fe7ff354aed9703e1f1fce007c684', '9490f991-633b-4579-999d-d5b411735297'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-12-02  $1,000.00  South Florida Citizens for Justice (PAC) / RIZO, ALEX -> Rizo, Alex (REP)(STS)
  ('91de260a8a770e2d2d8818b08fa83d9a', '6325f22b-c2bb-48d9-8267-9003469c51ac'::uuid, '54c50381-f80f-4edf-8b70-0266a058ecfa'::uuid), -- 2026-12-09  $1,000.00  Florida Concrete & Products Association' (PAC) / ALEX RIZO CAMPAIGN -> Rizo, Alex (REP)(STS)
  ('de84ed261fbc8a4da0c95460716655c5', '94b259c0-4d34-4a65-b718-df91bd7725ec'::uuid, '0db69ec6-1f1c-42d9-9f3c-6739f06f88b1'::uuid), -- 2026-11-30  $1,000.00  Florida Democratic Party (PTY) / RODRIGUEZ, JOHN -> Rodriguez, John (DEM)(STS)
  ('45b6dd020a0e403e30d0bb10d6835c17', '90be2e3e-8173-458a-883c-0628a5df5a8e'::uuid, '0db69ec6-1f1c-42d9-9f3c-6739f06f88b1'::uuid), -- 2026-11-30  $1,000.00  Senate Victory PC (PAC) / JOHN RODRIGUEZ CAMPAIGN -> Rodriguez, John (DEM)(STS)
  ('67e43c65ca8fa140db4bacfdb5e951f0', '6809fc48-5cdd-41c8-ada7-8c8c066f0c97'::uuid, '3b21bb99-694b-46ef-a7e0-8ce89bfee2b1'::uuid), -- 2025-11-17  $1,000.00  Florida Natural Gas Political Action Com (PAC) / TOMKOW, JOSIE -> Tomkow, Josie (REP)(STS)
  ('e4305e12694a6d3949118e017888395d', '6809fc48-5cdd-41c8-ada7-8c8c066f0c97'::uuid, '3b21bb99-694b-46ef-a7e0-8ce89bfee2b1'::uuid), -- 2025-11-24  $1,000.00  Florida ACRE (PAC) / TOMKOW CAMPAIGN FUND, JOSIE -> Tomkow, Josie (REP)(STS)
  ('5c7c002f5604005aedaa45638c7f6722', '6809fc48-5cdd-41c8-ada7-8c8c066f0c97'::uuid, '3b21bb99-694b-46ef-a7e0-8ce89bfee2b1'::uuid), -- 2025-12-01  $1,000.00  Florida Propane Gas Political Action Com (PAC) / TOMKOW, JOSIE -> Tomkow, Josie (REP)(STS)
  ('fc8f72a5888951cc728e968ed0444df0', '838edd54-df50-45e8-a097-80c66058b466'::uuid, 'b2dfd483-7c86-4839-a9a9-70910d38e241'::uuid), -- 2026-09-16  $1,000.00  Leaders of Tomorrow (PAC) / JESUS TUNDIDOR CAMPAIGN -> Tundidor, Jesus (REP)(STR)
  ('10fdbe917b022a681c32d9e0857bc06a', '838edd54-df50-45e8-a097-80c66058b466'::uuid, 'b2dfd483-7c86-4839-a9a9-70910d38e241'::uuid), -- 2026-09-22  $1,000.00  Maritime Leadership Committee (PAC) / JESUS TUNDIDOR CAMPAIGN -> Tundidor, Jesus (REP)(STR)
  ('305d8b0c34c1b71f5e66f58a18c0f3fa', '838edd54-df50-45e8-a097-80c66058b466'::uuid, 'b2dfd483-7c86-4839-a9a9-70910d38e241'::uuid), -- 2026-09-25  $1,000.00  GrayRobinson Employees for a Better Flor (PAC) / JESUS TUNDIDOR CAMPAIGN -> Tundidor, Jesus (REP)(STR)
  ('5569bc2d945991357bac1b4f4c81475b', '838edd54-df50-45e8-a097-80c66058b466'::uuid, 'b2dfd483-7c86-4839-a9a9-70910d38e241'::uuid), -- 2026-09-25  $1,000.00  The Right Path For Florida (PAC) / JESUS TUNDIDOR CAMPAIGN -> Tundidor, Jesus (REP)(STR)
  ('79cb9aece8919b2c248719c1b0705ae7', '8a8d9b6a-bc2b-4a7a-b11c-feff48c4ee67'::uuid, 'b2dfd483-7c86-4839-a9a9-70910d38e241'::uuid), -- 2026-09-28  $1,000.00  Hialeah Firefighters PAC (PAC) / TUNDIDOR, JESUS -> Tundidor, Jesus (REP)(STR)
  ('4204ddb89358d3e66cfe1a8ddb4763de', '838edd54-df50-45e8-a097-80c66058b466'::uuid, 'b2dfd483-7c86-4839-a9a9-70910d38e241'::uuid)  -- 2026-09-29  $1,000.00  By the People, for the People (PAC) / JESUS TUNDIDOR CAMPAIGN -> Tundidor, Jesus (REP)(STR)
  ) AS v(hash, held_by, candidate)
 WHERE t.source_row_hash = v.hash AND t.to_entity_id = v.held_by;

COMMIT;
