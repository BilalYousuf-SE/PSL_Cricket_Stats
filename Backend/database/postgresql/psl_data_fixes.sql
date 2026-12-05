-- PSL Cricket Stats — PostgreSQL Data Fixes & Backfill (Seasons 2016-2025)
-- Safe, transactional, and idempotent (can be re-run safely).
-- Apply with:
--   psql "YOUR_NEON_DIRECT_URL" -v ON_ERROR_STOP=1 -f Backend/database/postgresql/psl_data_fixes.sql

BEGIN;

-- 1. Ensure schema columns & FK exist
ALTER TABLE public.matches ADD COLUMN IF NOT EXISTS stage character varying(20);
ALTER TABLE public.deliveries ADD COLUMN IF NOT EXISTS fielder_id bigint;
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conrelid = 'public.deliveries'::regclass
      AND confrelid = 'public.player'::regclass
      AND conkey = ARRAY[(SELECT attnum FROM pg_attribute WHERE attrelid = 'public.deliveries'::regclass AND attname = 'fielder_id')]
  ) THEN
    ALTER TABLE public.deliveries ADD CONSTRAINT fk_deliveries_fielder FOREIGN KEY (fielder_id) REFERENCES public.player(id);
  END IF;
END $$;

-- 2. Remove bogus placeholder player id=8 ('None') created from null POTM values
UPDATE public.matches SET player_of_match = NULL WHERE player_of_match = 8;
DELETE FROM public.mysql_migration_legacy WHERE table_name = 'player' AND source_key = '{"id": 8}'::jsonb;
DELETE FROM public.player WHERE id = 8 AND full_name = 'None';

-- 3. Merge all 3 Cricsheet-proven split player careers across every table
UPDATE public.player
SET age = COALESCE(age, 32), nationality = COALESCE(nationality, 'Pakistan'),
    playing_style = COALESCE(playing_style, 'Left'), bowling_style = COALESCE(bowling_style, 'LeftArmOrthodox'),
    role = 'Allrounder'
WHERE id = 257;
UPDATE public.player
SET nationality = COALESCE(nationality, 'Pakistan'), playing_style = COALESCE(playing_style, 'Right'),
    bowling_style = COALESCE(bowling_style, 'MediumFast'), role = 'Baller'
WHERE id IN (162, 185) AND role = 'Batsman';

-- Merge Mohammad Nawaz (3) -> Mohammad Nawaz (cricsheet 3086f7a4)
UPDATE public.matches SET player_of_match = 257 WHERE player_of_match = 259;
UPDATE public.deliveries SET batter_id = 257 WHERE batter_id = 259;
UPDATE public.deliveries SET non_striker_id = 257 WHERE non_striker_id = 259;
UPDATE public.deliveries SET bowler_id = 257 WHERE bowler_id = 259;
UPDATE public.deliveries SET player_dismissed_id = 257 WHERE player_dismissed_id = 259;
UPDATE public.deliveries SET fielder_id = 257 WHERE fielder_id = 259;
UPDATE public.partnerships SET batter1_id = 257 WHERE batter1_id = 259;
UPDATE public.partnerships SET batter2_id = 257 WHERE batter2_id = 259;
DELETE FROM public.match_squads s_old WHERE s_old.player_id = 259
  AND EXISTS (SELECT 1 FROM public.match_squads s_keep WHERE s_keep.match_id = s_old.match_id AND s_keep.player_id = 257);
UPDATE public.match_squads SET player_id = 257 WHERE player_id = 259;
DELETE FROM public.scorecard_batters b_old WHERE b_old.player_id = 259
  AND EXISTS (SELECT 1 FROM public.scorecard_batters b_keep WHERE b_keep.match_id = b_old.match_id AND b_keep.player_id = 257);
UPDATE public.scorecard_batters SET player_id = 257 WHERE player_id = 259;
DELETE FROM public.scorecard_bowlers w_old WHERE w_old.player_id = 259
  AND EXISTS (SELECT 1 FROM public.scorecard_bowlers w_keep WHERE w_keep.match_id = w_old.match_id AND w_keep.player_id = 257);
UPDATE public.scorecard_bowlers SET player_id = 257 WHERE player_id = 259;
DELETE FROM public.mysql_migration_legacy WHERE table_name = 'player' AND source_key = '{"id": 259}'::jsonb;
DELETE FROM public.player WHERE id = 259;

-- Merge Imran Khan (2) -> Imran Khan (cricsheet 2b0f2af3)
UPDATE public.matches SET player_of_match = 185 WHERE player_of_match = 203;
UPDATE public.deliveries SET batter_id = 185 WHERE batter_id = 203;
UPDATE public.deliveries SET non_striker_id = 185 WHERE non_striker_id = 203;
UPDATE public.deliveries SET bowler_id = 185 WHERE bowler_id = 203;
UPDATE public.deliveries SET player_dismissed_id = 185 WHERE player_dismissed_id = 203;
UPDATE public.deliveries SET fielder_id = 185 WHERE fielder_id = 203;
UPDATE public.partnerships SET batter1_id = 185 WHERE batter1_id = 203;
UPDATE public.partnerships SET batter2_id = 185 WHERE batter2_id = 203;
DELETE FROM public.match_squads s_old WHERE s_old.player_id = 203
  AND EXISTS (SELECT 1 FROM public.match_squads s_keep WHERE s_keep.match_id = s_old.match_id AND s_keep.player_id = 185);
UPDATE public.match_squads SET player_id = 185 WHERE player_id = 203;
DELETE FROM public.scorecard_batters b_old WHERE b_old.player_id = 203
  AND EXISTS (SELECT 1 FROM public.scorecard_batters b_keep WHERE b_keep.match_id = b_old.match_id AND b_keep.player_id = 185);
UPDATE public.scorecard_batters SET player_id = 185 WHERE player_id = 203;
DELETE FROM public.scorecard_bowlers w_old WHERE w_old.player_id = 203
  AND EXISTS (SELECT 1 FROM public.scorecard_bowlers w_keep WHERE w_keep.match_id = w_old.match_id AND w_keep.player_id = 185);
UPDATE public.scorecard_bowlers SET player_id = 185 WHERE player_id = 203;
DELETE FROM public.mysql_migration_legacy WHERE table_name = 'player' AND source_key = '{"id": 203}'::jsonb;
DELETE FROM public.player WHERE id = 203;

-- Merge Mohammad Imran (2) -> Mohammad Imran (cricsheet 687e20b3)
UPDATE public.matches SET player_of_match = 162 WHERE player_of_match = 163;
UPDATE public.deliveries SET batter_id = 162 WHERE batter_id = 163;
UPDATE public.deliveries SET non_striker_id = 162 WHERE non_striker_id = 163;
UPDATE public.deliveries SET bowler_id = 162 WHERE bowler_id = 163;
UPDATE public.deliveries SET player_dismissed_id = 162 WHERE player_dismissed_id = 163;
UPDATE public.deliveries SET fielder_id = 162 WHERE fielder_id = 163;
UPDATE public.partnerships SET batter1_id = 162 WHERE batter1_id = 163;
UPDATE public.partnerships SET batter2_id = 162 WHERE batter2_id = 163;
DELETE FROM public.match_squads s_old WHERE s_old.player_id = 163
  AND EXISTS (SELECT 1 FROM public.match_squads s_keep WHERE s_keep.match_id = s_old.match_id AND s_keep.player_id = 162);
UPDATE public.match_squads SET player_id = 162 WHERE player_id = 163;
DELETE FROM public.scorecard_batters b_old WHERE b_old.player_id = 163
  AND EXISTS (SELECT 1 FROM public.scorecard_batters b_keep WHERE b_keep.match_id = b_old.match_id AND b_keep.player_id = 162);
UPDATE public.scorecard_batters SET player_id = 162 WHERE player_id = 163;
DELETE FROM public.scorecard_bowlers w_old WHERE w_old.player_id = 163
  AND EXISTS (SELECT 1 FROM public.scorecard_bowlers w_keep WHERE w_keep.match_id = w_old.match_id AND w_keep.player_id = 162);
UPDATE public.scorecard_bowlers SET player_id = 162 WHERE player_id = 163;
DELETE FROM public.mysql_migration_legacy WHERE table_name = 'player' AND source_key = '{"id": 163}'::jsonb;
DELETE FROM public.player WHERE id = 163;

-- 4. Backfill matches.stage for all 2016-2024 matches (League, Qualifier, Eliminator, Final)
UPDATE public.matches AS m
SET stage = v.stage
FROM (VALUES
  (959215, 'Qualifier'),
  (959217, 'Eliminator'),
  (959219, 'Eliminator'),
  (959221, 'Final'),
  (1076006, 'Qualifier'),
  (1076007, 'Eliminator'),
  (1076008, 'Eliminator'),
  (1076009, 'Final'),
  (1128848, 'Qualifier'),
  (1128849, 'Eliminator'),
  (1128850, 'Eliminator'),
  (1128851, 'Final'),
  (1168850, 'Eliminator'),
  (1168851, 'Qualifier'),
  (1168852, 'Eliminator'),
  (1168853, 'Final'),
  (1211672, 'Qualifier'),
  (1211673, 'Eliminator'),
  (1211675, 'Eliminator'),
  (1231146, 'Final'),
  (1247041, 'Qualifier'),
  (1247042, 'Eliminator'),
  (1247043, 'Eliminator'),
  (1247044, 'Final'),
  (1293030, 'Qualifier'),
  (1293031, 'Eliminator'),
  (1293032, 'Eliminator'),
  (1293033, 'Final'),
  (1354954, 'Qualifier'),
  (1354955, 'Eliminator'),
  (1354956, 'Eliminator'),
  (1354957, 'Final'),
  (1416502, 'Qualifier'),
  (1416503, 'Eliminator'),
  (1416504, 'Eliminator'),
  (1416505, 'Final'),
  (1416522, 'Qualifier')
) AS v(match_id, stage)
WHERE m.match_id = v.match_id AND (m.stage IS NULL OR m.stage <> v.stage);

UPDATE public.matches SET stage = 'League' WHERE stage IS NULL;

-- 5. Backfill all 472 missing fielder_id values (147 from 2016-2021 run-outs + 325 from 2025)
UPDATE public.deliveries AS d
SET fielder_id = v.fielder_id
FROM (VALUES
  (60981::bigint, 959177::integer, 22::bigint), -- 2016 run out (Iftikhar Ahmed)
  (61269::bigint, 959179::integer, 25::bigint), -- 2016 run out (Saeed Ajmal)
  (61386::bigint, 959179::integer, 28::bigint), -- 2016 run out (Kamran Akmal)
  (61521::bigint, 959181::integer, 24::bigint), -- 2016 run out (Sarfraz Ahmed)
  (61522::bigint, 959181::integer, 34::bigint), -- 2016 run out (Anwar Ali)
  (61634::bigint, 959183::integer, 369::bigint), -- 2016 run out (Shahid Yousuf)
  (61943::bigint, 959185::integer, 80::bigint), -- 2016 run out (RS Bopara)
  (61952::bigint, 959185::integer, 349::bigint), -- 2016 run out (JM Vince)
  (61977::bigint, 959185::integer, 74::bigint), -- 2016 run out (Saifullah Bangash)
  (61990::bigint, 959185::integer, 371::bigint), -- 2016 run out (Ashar Zaidi)
  (62079::bigint, 959185::integer, 274::bigint), -- 2016 run out (Rumman Raees)
  (62098::bigint, 959185::integer, 79::bigint), -- 2016 run out (SW Billings)
  (62695::bigint, 959191::integer, 129::bigint), -- 2016 run out (Kamran Ghulam)
  (63625::bigint, 959201::integer, 67::bigint), -- 2016 run out (Zulfiqar Babar)
  (63738::bigint, 959201::integer, 349::bigint), -- 2016 run out (JM Vince)
  (63973::bigint, 959203::integer, 94::bigint), -- 2016 run out (KK Cooper)
  (64280::bigint, 959207::integer, 17::bigint), -- 2016 run out (Shahid Afridi)
  (64762::bigint, 959211::integer, 365::bigint), -- 2016 run out (Aamer Yamin)
  (64834::bigint, 959211::integer, 299::bigint), -- 2016 run out (DJG Sammy)
  (64937::bigint, 959211::integer, 80::bigint), -- 2016 run out (RS Bopara)
  (65077::bigint, 959213::integer, 140::bigint), -- 2016 run out (BJ Haddin)
  (65153::bigint, 959213::integer, 37::bigint), -- 2016 run out (Azhar Ali)
  (65167::bigint, 959213::integer, 10::bigint), -- 2016 run out (Zia-ul-Haq)
  (65311::bigint, 959215::integer, 28::bigint), -- 2016 run out (Kamran Akmal)
  (65768::bigint, 959219::integer, 285::bigint), -- 2016 run out (Wahab Riaz)
  (4590::bigint, 1076006::integer, 221::bigint), -- 2017 run out (DJ Malan)
  (4591::bigint, 1076006::integer, 40::bigint), -- 2017 run out (Hasan Ali)
  (4609::bigint, 1076006::integer, 317::bigint), -- 2017 run out (Ahmed Shehzad)
  (4725::bigint, 1076006::integer, 24::bigint), -- 2017 run out (Sarfraz Ahmed)
  (4726::bigint, 1076006::integer, 24::bigint), -- 2017 run out (Sarfraz Ahmed)
  (4824::bigint, 1076007::integer, 36::bigint), -- 2017 run out (Asif Ali)
  (5060::bigint, 1076008::integer, 80::bigint), -- 2017 run out (RS Bopara)
  (5688::bigint, 1128819::integer, 355::bigint), -- 2018 run out (SR Watson)
  (5794::bigint, 1128819::integer, 286::bigint), -- 2018 run out (Mohammad Rizwan)
  (6012::bigint, 1128820::integer, 311::bigint), -- 2018 run out (Yasir Shah)
  (6026::bigint, 1128820::integer, 29::bigint), -- 2018 run out (Umar Akmal)
  (6456::bigint, 1128822::integer, 289::bigint), -- 2018 run out (RR Rossouw)
  (6702::bigint, 1128823::integer, 298::bigint), -- 2018 run out (Mohammad Sami)
  (6708::bigint, 1128823::integer, 36::bigint), -- 2018 run out (Asif Ali)
  (6887::bigint, 1128824::integer, 169::bigint), -- 2018 run out (Mohammad Irfan (4))
  (6901::bigint, 1128824::integer, 169::bigint), -- 2018 run out (Mohammad Irfan (4))
  (6932::bigint, 1128824::integer, 106::bigint), -- 2018 run out (JL Denly)
  (7432::bigint, 1128826::integer, 257::bigint), -- 2018 run out (Mohammad Nawaz)
  (7438::bigint, 1128826::integer, 150::bigint), -- 2018 run out (JW Hastings)
  (7774::bigint, 1128827::integer, 34::bigint), -- 2018 run out (Anwar Ali)
  (7904::bigint, 1128829::integer, 311::bigint), -- 2018 run out (Yasir Shah)
  (8034::bigint, 1128829::integer, 298::bigint), -- 2018 run out (Mohammad Sami)
  (8352::bigint, 1128831::integer, 61::bigint), -- 2018 run out (Umaid Asif)
  (8556::bigint, 1128832::integer, 352::bigint), -- 2018 run out (CAK Walton)
  (8761::bigint, 1128833::integer, 61::bigint), -- 2018 run out (Umaid Asif)
  (9293::bigint, 1128835::integer, 58::bigint), -- 2018 run out (Faheem Ashraf)
  (9294::bigint, 1128835::integer, 58::bigint), -- 2018 run out (Faheem Ashraf)
  (9753::bigint, 1128837::integer, 372::bigint), -- 2018 run out (Fakhar Zaman)
  (9963::bigint, 1128838::integer, 142::bigint), -- 2018 run out (Mohammad Hafeez)
  (10004::bigint, 1128838::integer, 28::bigint), -- 2018 run out (Kamran Akmal)
  (10330::bigint, 1128839::integer, 51::bigint), -- 2018 run out (Mohammad Amir)
  (10373::bigint, 1128839::integer, 106::bigint), -- 2018 run out (JL Denly)
  (10854::bigint, 1128841::integer, 286::bigint), -- 2018 run out (Mohammad Rizwan)
  (10857::bigint, 1128841::integer, 319::bigint), -- 2018 run out (Usman Shinwari)
  (10902::bigint, 1128842::integer, 222::bigint), -- 2018 run out (Shoaib Malik)
  (11095::bigint, 1128842::integer, 298::bigint), -- 2018 run out (Mohammad Sami)
  (12745::bigint, 1128849::integer, 61::bigint), -- 2018 run out (Umaid Asif)
  (12844::bigint, 1128850::integer, 286::bigint), -- 2018 run out (Mohammad Rizwan)
  (13288::bigint, 1168820::integer, 58::bigint), -- 2019 run out (Faheem Ashraf)
  (13293::bigint, 1168820::integer, 287::bigint), -- 2019 run out (L Ronchi)
  (13538::bigint, 1168821::integer, 241::bigint), -- 2019 run out (TJ Moores)
  (13634::bigint, 1168821::integer, 286::bigint), -- 2019 run out (Mohammad Rizwan)
  (14075::bigint, 1168823::integer, 192::bigint), -- 2019 run out (Shadab Khan)
  (14233::bigint, 1168824::integer, 283::bigint), -- 2019 run out (Sikandar Raza)
  (14253::bigint, 1168824::integer, 353::bigint), -- 2019 run out (Imad Wasim)
  (14835::bigint, 1168827::integer, 21::bigint), -- 2019 run out (Fawad Ahmed)
  (14905::bigint, 1168827::integer, 21::bigint), -- 2019 run out (Fawad Ahmed)
  (15139::bigint, 1168828::integer, 365::bigint), -- 2019 run out (Aamer Yamin)
  (15160::bigint, 1168828::integer, 40::bigint), -- 2019 run out (Hasan Ali)
  (15186::bigint, 1168828::integer, 4::bigint), -- 2019 run out (Imam-ul-Haq)
  (15383::bigint, 1168829::integer, 282::bigint), -- 2019 run out (Haris Rauf)
  (15634::bigint, 1168830::integer, 125::bigint), -- 2019 run out (ADS Fletcher)
  (15953::bigint, 1168831::integer, 372::bigint), -- 2019 run out (Fakhar Zaman)
  (16054::bigint, 1168832::integer, 264::bigint), -- 2019 run out (SR Patel)
  (16127::bigint, 1168832::integer, 246::bigint), -- 2019 run out (C Munro)
  (16345::bigint, 1168833::integer, 102::bigint), -- 2019 run out (LA Dawson)
  (16348::bigint, 1168833::integer, 28::bigint), -- 2019 run out (Kamran Akmal)
  (16983::bigint, 1168836::integer, 360::bigint), -- 2019 run out (D Wiese)
  (17049::bigint, 1168836::integer, 38::bigint), -- 2019 run out (Gauhar Ali)
  (17258::bigint, 1168837::integer, 192::bigint), -- 2019 run out (Shadab Khan)
  (17276::bigint, 1168837::integer, 287::bigint), -- 2019 run out (L Ronchi)
  (17485::bigint, 1168838::integer, 4::bigint), -- 2019 run out (Imam-ul-Haq)
  (17518::bigint, 1168838::integer, 285::bigint), -- 2019 run out (Wahab Riaz)
  (17996::bigint, 1168840::integer, 285::bigint), -- 2019 run out (Wahab Riaz)
  (18001::bigint, 1168840::integer, 285::bigint), -- 2019 run out (Wahab Riaz)
  (18002::bigint, 1168840::integer, 28::bigint), -- 2019 run out (Kamran Akmal)
  (18128::bigint, 1168840::integer, 298::bigint), -- 2019 run out (Mohammad Sami)
  (18225::bigint, 1168841::integer, 21::bigint), -- 2019 run out (Fawad Ahmed)
  (18351::bigint, 1168841::integer, 161::bigint), -- 2019 run out (Mohammad Ilyas)
  (19468::bigint, 1168846::integer, 63::bigint), -- 2019 run out (Babar Azam)
  (19572::bigint, 1168846::integer, 224::bigint), -- 2019 run out (Sohaib Maqsood)
  (19814::bigint, 1168847::integer, 248::bigint), -- 2019 run out (Muhammad Musa)
  (20063::bigint, 1168848::integer, 164::bigint), -- 2019 run out (CA Ingram)
  (20191::bigint, 1168849::integer, 320::bigint), -- 2019 run out (Umar Siddiq)
  (20210::bigint, 1168849::integer, 372::bigint), -- 2019 run out (Fakhar Zaman)
  (20378::bigint, 1168850::integer, 298::bigint), -- 2019 run out (Mohammad Sami)
  (20387::bigint, 1168850::integer, 352::bigint), -- 2019 run out (CAK Walton)
  (20765::bigint, 1168851::integer, 24::bigint), -- 2019 run out (Sarfraz Ahmed)
  (20886::bigint, 1168852::integer, 274::bigint), -- 2019 run out (Rumman Raees)
  (21138::bigint, 1168853::integer, 257::bigint), -- 2019 run out (Mohammad Nawaz)
  (21155::bigint, 1168853::integer, 50::bigint), -- 2019 run out (Umar Amin)
  (21391::bigint, 1211642::integer, 174::bigint), -- 2020 run out (Akif Javed)
  (21595::bigint, 1211643::integer, 75::bigint), -- 2020 run out (T Banton)
  (21660::bigint, 1211643::integer, 165::bigint), -- 2020 run out (Arshad Iqbal)
  (21778::bigint, 1211644::integer, 17::bigint), -- 2020 run out (Shahid Afridi)
  (21890::bigint, 1211644::integer, 142::bigint), -- 2020 run out (Mohammad Hafeez)
  (21936::bigint, 1211644::integer, 282::bigint), -- 2020 run out (Haris Rauf)
  (22496::bigint, 1211647::integer, 149::bigint), -- 2020 run out (Mohammad Hasnain)
  (22525::bigint, 1211647::integer, 24::bigint), -- 2020 run out (Sarfraz Ahmed)
  (22580::bigint, 1211647::integer, 61::bigint), -- 2020 run out (Umaid Asif)
  (22592::bigint, 1211647::integer, 353::bigint), -- 2020 run out (Imad Wasim)
  (22649::bigint, 1211647::integer, 51::bigint), -- 2020 run out (Mohammad Amir)
  (23218::bigint, 1211650::integer, 317::bigint), -- 2020 run out (Ahmed Shehzad)
  (23976::bigint, 1211653::integer, 335::bigint), -- 2020 run out (Sohail Tanvir)
  (24111::bigint, 1211655::integer, 192::bigint), -- 2020 run out (Shadab Khan)
  (24196::bigint, 1211655::integer, 159::bigint), -- 2020 run out (Rizwan Hussain)
  (25666::bigint, 1211663::integer, 227::bigint), -- 2020 run out (Shan Masood)
  (25675::bigint, 1211663::integer, 349::bigint), -- 2020 run out (JM Vince)
  (25733::bigint, 1211664::integer, 360::bigint), -- 2020 run out (D Wiese)
  (25797::bigint, 1211664::integer, 372::bigint), -- 2020 run out (Fakhar Zaman)
  (26121::bigint, 1211665::integer, 39::bigint), -- 2020 run out (Haider Ali)
  (26685::bigint, 1211668::integer, 59::bigint), -- 2020 run out (Zeeshan Ashraf)
  (26793::bigint, 1211669::integer, 352::bigint), -- 2020 run out (CAK Walton)
  (27414::bigint, 1211672::integer, 51::bigint), -- 2020 run out (Mohammad Amir)
  (27428::bigint, 1211672::integer, 352::bigint), -- 2020 run out (CAK Walton)
  (27569::bigint, 1211672::integer, 308::bigint), -- 2020 run out (Khushdil Shah)
  (27625::bigint, 1211672::integer, 80::bigint), -- 2020 run out (RS Bopara)
  (28441::bigint, 1247011::integer, 225::bigint), -- 2021 run out (Waqas Maqsood)
  (28998::bigint, 1247013::integer, 17::bigint), -- 2021 run out (Shahid Afridi)
  (29502::bigint, 1247015::integer, 81::bigint), -- 2021 run out (CR Brathwaite)
  (29645::bigint, 1247016::integer, 143::bigint), -- 2021 run out (AD Hales)
  (29882::bigint, 1247017::integer, 81::bigint), -- 2021 run out (CR Brathwaite)
  (30053::bigint, 1247018::integer, 292::bigint), -- 2021 run out (SE Rutherford)
  (30263::bigint, 1247018::integer, 257::bigint), -- 2021 run out (Mohammad Nawaz)
  (30553::bigint, 1247020::integer, 4::bigint), -- 2021 run out (Imam-ul-Haq)
  (30750::bigint, 1247021::integer, 282::bigint), -- 2021 run out (Haris Rauf)
  (30834::bigint, 1247021::integer, 264::bigint), -- 2021 run out (SR Patel)
  (30851::bigint, 1247021::integer, 353::bigint), -- 2021 run out (Imad Wasim)
  (31090::bigint, 1247022::integer, 192::bigint), -- 2021 run out (Shadab Khan)
  (31697::bigint, 1247024::integer, 219::bigint), -- 2021 run out (Zahid Mahmood)
  (154210::bigint, 1416626::integer, 180::bigint), -- 2025 caught: Azam Khan
  (154227::bigint, 1416626::integer, 180::bigint), -- 2025 caught: Azam Khan
  (154247::bigint, 1416626::integer, 192::bigint), -- 2025 caught: Shadab Khan
  (154253::bigint, 1416626::integer, 296::bigint), -- 2025 caught: Agha Salman
  (154282::bigint, 1416626::integer, 380::bigint), -- 2025 caught: Muhammad Shahzad
  (154288::bigint, 1416626::integer, 377::bigint), -- 2025 caught: RP Meredith
  (154313::bigint, 1416626::integer, 246::bigint), -- 2025 caught: C Munro
  (154322::bigint, 1416626::integer, 180::bigint), -- 2025 stumped: Azam Khan
  (154375::bigint, 1416626::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (154498::bigint, 1416627::integer, 380::bigint), -- 2025 caught: Muhammad Shahzad
  (154543::bigint, 1416627::integer, 180::bigint), -- 2025 caught: Azam Khan
  (154550::bigint, 1416627::integer, 353::bigint), -- 2025 caught: Imad Wasim
  (154587::bigint, 1416627::integer, 383::bigint), -- 2025 caught: DA Warner
  (154687::bigint, 1416628::integer, 349::bigint), -- 2025 caught: JM Vince
  (154713::bigint, 1416628::integer, 186::bigint), -- 2025 caught: Irfan Khan
  (154773::bigint, 1416628::integer, 383::bigint), -- 2025 caught: DA Warner
  (154785::bigint, 1416628::integer, 144::bigint), -- 2025 caught: Mir Hamza
  (154791::bigint, 1416628::integer, 173::bigint), -- 2025 caught: Aamer Jamal
  (154816::bigint, 1416628::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (154864::bigint, 1416628::integer, 146::bigint), -- 2025 run out: Mohammad Haris
  (154879::bigint, 1416628::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (154912::bigint, 1416628::integer, 206::bigint), -- 2025 caught: T Kohler-Cadmore
  (155006::bigint, 1416629::integer, 16::bigint), -- 2025 caught: Asif Afridi
  (155011::bigint, 1416629::integer, 306::bigint), -- 2025 caught: Abdullah Shafique
  (155019::bigint, 1416629::integer, 200::bigint), -- 2025 caught: Zaman Khan
  (155032::bigint, 1416629::integer, 79::bigint), -- 2025 caught: SW Billings
  (155065::bigint, 1416629::integer, 22::bigint), -- 2025 caught: Iftikhar Ahmed
  (155076::bigint, 1416629::integer, 388::bigint), -- 2025 caught: J Little
  (155099::bigint, 1416629::integer, 196::bigint), -- 2025 caught: Usman Khan
  (155137::bigint, 1416629::integer, 129::bigint), -- 2025 caught: Kamran Ghulam
  (155140::bigint, 1416629::integer, 362::bigint), -- 2025 caught: DJ Willey
  (155156::bigint, 1416629::integer, 196::bigint), -- 2025 caught: Usman Khan
  (155163::bigint, 1416629::integer, 197::bigint), -- 2025 caught: Yasir Khan
  (155209::bigint, 1416630::integer, 380::bigint), -- 2025 caught: Muhammad Shahzad
  (155251::bigint, 1416630::integer, 226::bigint), -- 2025 caught: Saad Masood
  (155262::bigint, 1416630::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (155276::bigint, 1416630::integer, 376::bigint), -- 2025 caught: AGS Gous
  (155281::bigint, 1416630::integer, 119::bigint), -- 2025 run out: Sahibzada Farhan
  (155307::bigint, 1416630::integer, 196::bigint), -- 2025 caught: Usman Khan
  (155356::bigint, 1416630::integer, 22::bigint), -- 2025 caught: Iftikhar Ahmed
  (155395::bigint, 1416630::integer, 196::bigint), -- 2025 caught: Usman Khan
  (155413::bigint, 1416631::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (155418::bigint, 1416631::integer, 363::bigint), -- 2025 caught: L Wood
  (155430::bigint, 1416631::integer, 63::bigint), -- 2025 caught: Babar Azam
  (155440::bigint, 1416631::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (155462::bigint, 1416631::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (155513::bigint, 1416631::integer, 385::bigint), -- 2025 caught: MJ Owen
  (155518::bigint, 1416631::integer, 282::bigint), -- 2025 caught: Haris Rauf
  (155547::bigint, 1416631::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (155625::bigint, 1416632::integer, 227::bigint), -- 2025 caught: Shan Masood
  (155628::bigint, 1416632::integer, 15::bigint), -- 2025 caught: Abbas Afridi
  (155672::bigint, 1416632::integer, 349::bigint), -- 2025 caught: JM Vince
  (155719::bigint, 1416632::integer, 349::bigint), -- 2025 caught: JM Vince
  (155726::bigint, 1416632::integer, 383::bigint), -- 2025 caught: DA Warner
  (155732::bigint, 1416632::integer, 303::bigint), -- 2025 caught: TL Seifert
  (155737::bigint, 1416632::integer, 303::bigint), -- 2025 run out: TL Seifert
  (155741::bigint, 1416632::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (155790::bigint, 1416632::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (155809::bigint, 1416632::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (155819::bigint, 1416632::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (155824::bigint, 1416632::integer, 314::bigint), -- 2025 caught: Saud Shakeel
  (155830::bigint, 1416632::integer, 313::bigint), -- 2025 caught: Khurram Shahzad
  (155888::bigint, 1416633::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (155906::bigint, 1416633::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (155995::bigint, 1416633::integer, 389::bigint), -- 2025 caught: MG Bracewell
  (156022::bigint, 1416633::integer, 388::bigint), -- 2025 caught: J Little
  (156054::bigint, 1416633::integer, 196::bigint), -- 2025 caught: Usman Khan
  (156058::bigint, 1416633::integer, 66::bigint), -- 2025 caught: Aamer Azmat
  (156111::bigint, 1416634::integer, 354::bigint), -- 2025 caught: Mohammad Wasim
  (156115::bigint, 1416634::integer, 51::bigint), -- 2025 caught: Mohammad Amir
  (156124::bigint, 1416634::integer, 412::bigint), -- 2025 caught: FH Allen
  (156152::bigint, 1416634::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (156162::bigint, 1416634::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (156182::bigint, 1416634::integer, 20::bigint), -- 2025 caught: Abrar Ahmed
  (156191::bigint, 1416634::integer, 289::bigint), -- 2025 run out: RR Rossouw
  (156197::bigint, 1416634::integer, 393::bigint), -- 2025 run out: BKG Mendis
  (156208::bigint, 1416634::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (156320::bigint, 1416635::integer, 180::bigint), -- 2025 stumped: Azam Khan
  (156332::bigint, 1416635::integer, 39::bigint), -- 2025 caught: Haider Ali
  (156353::bigint, 1416635::integer, 39::bigint), -- 2025 caught: Haider Ali
  (156378::bigint, 1416635::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (156379::bigint, 1416635::integer, 296::bigint), -- 2025 caught: Agha Salman
  (156394::bigint, 1416635::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (156448::bigint, 1416635::integer, 97::bigint), -- 2025 caught: TK Curran
  (156457::bigint, 1416635::integer, 79::bigint), -- 2025 caught: SW Billings
  (156469::bigint, 1416635::integer, 312::bigint), -- 2025 caught: Shaheen Shah Afridi
  (156471::bigint, 1416635::integer, 238::bigint), -- 2025 caught: Salman Mirza
  (156475::bigint, 1416635::integer, 391::bigint), -- 2025 caught: Rishad Hossain
  (156482::bigint, 1416635::integer, 379::bigint), -- 2025 caught: Muhammad Naeem
  (156525::bigint, 1416636::integer, 385::bigint), -- 2025 caught: MJ Owen
  (156577::bigint, 1416636::integer, 63::bigint), -- 2025 caught: Babar Azam
  (156582::bigint, 1416636::integer, 62::bigint), -- 2025 caught: Saim Ayub
  (156613::bigint, 1416636::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (156629::bigint, 1416636::integer, 395::bigint), -- 2025 caught: KA Jamieson
  (156674::bigint, 1416636::integer, 58::bigint), -- 2025 caught: Faheem Ashraf
  (156701::bigint, 1416636::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (156724::bigint, 1416637::integer, 176::bigint), -- 2025 caught: CJ Jordan
  (156726::bigint, 1416637::integer, 129::bigint), -- 2025 caught: Kamran Ghulam
  (156734::bigint, 1416637::integer, 362::bigint), -- 2025 caught: DJ Willey
  (156791::bigint, 1416637::integer, 176::bigint), -- 2025 caught: CJ Jordan
  (156836::bigint, 1416637::integer, 303::bigint), -- 2025 caught: TL Seifert
  (156846::bigint, 1416637::integer, 349::bigint), -- 2025 caught: JM Vince
  (156855::bigint, 1416637::integer, 308::bigint), -- 2025 caught: Khushdil Shah
  (156893::bigint, 1416637::integer, 173::bigint), -- 2025 caught: Aamer Jamal
  (156908::bigint, 1416637::integer, 383::bigint), -- 2025 caught: DA Warner
  (156915::bigint, 1416637::integer, 303::bigint), -- 2025 stumped: TL Seifert
  (156930::bigint, 1416637::integer, 303::bigint), -- 2025 caught: TL Seifert
  (156992::bigint, 1416638::integer, 256::bigint), -- 2025 caught: Hassan Nawaz
  (157002::bigint, 1416638::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (157056::bigint, 1416639::integer, 63::bigint), -- 2025 caught: Babar Azam
  (157059::bigint, 1416639::integer, 386::bigint), -- 2025 caught: AS Joseph
  (157068::bigint, 1416639::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (157081::bigint, 1416639::integer, 397::bigint), -- 2025 caught: Maaz Sadaqat
  (157083::bigint, 1416639::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (157088::bigint, 1416639::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (157101::bigint, 1416639::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (157125::bigint, 1416639::integer, 63::bigint), -- 2025 caught: Babar Azam
  (157127::bigint, 1416639::integer, 382::bigint), -- 2025 caught: BJ Dwarshuis
  (157164::bigint, 1416639::integer, 309::bigint), -- 2025 caught: Naseem Shah
  (157230::bigint, 1416639::integer, 180::bigint), -- 2025 caught: Azam Khan
  (157286::bigint, 1416640::integer, 183::bigint), -- 2025 caught: Haseebullah Khan
  (157288::bigint, 1416640::integer, 392::bigint), -- 2025 caught: MS Chapman
  (157315::bigint, 1416640::integer, 314::bigint), -- 2025 caught: Saud Shakeel
  (157341::bigint, 1416640::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (157355::bigint, 1416640::integer, 183::bigint), -- 2025 caught: Haseebullah Khan
  (157376::bigint, 1416640::integer, 380::bigint), -- 2025 caught: Muhammad Shahzad
  (157379::bigint, 1416640::integer, 381::bigint), -- 2025 caught: JO Holder
  (157419::bigint, 1416640::integer, 257::bigint), -- 2025 run out: Mohammad Nawaz
  (157425::bigint, 1416640::integer, 39::bigint), -- 2025 caught: Haider Ali
  (157441::bigint, 1416640::integer, 376::bigint), -- 2025 caught: AGS Gous
  (157449::bigint, 1416640::integer, 381::bigint), -- 2025 caught: JO Holder
  (157458::bigint, 1416640::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (157477::bigint, 1416640::integer, 376::bigint), -- 2025 caught: AGS Gous
  (157533::bigint, 1416641::integer, 186::bigint), -- 2025 caught: Irfan Khan
  (157558::bigint, 1416641::integer, 173::bigint), -- 2025 caught: Aamer Jamal
  (157576::bigint, 1416641::integer, 15::bigint), -- 2025 caught: Abbas Afridi
  (157609::bigint, 1416641::integer, 378::bigint), -- 2025 caught: DJ Mitchell
  (157621::bigint, 1416641::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (157649::bigint, 1416641::integer, 379::bigint), -- 2025 caught: Muhammad Naeem
  (157666::bigint, 1416641::integer, 16::bigint), -- 2025 caught: Asif Afridi
  (157688::bigint, 1416642::integer, 387::bigint), -- 2025 caught: Ali Raza
  (157701::bigint, 1416642::integer, 100::bigint), -- 2025 caught: Ahmed Daniyal
  (157723::bigint, 1416642::integer, 385::bigint), -- 2025 caught: MJ Owen
  (157743::bigint, 1416642::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (157788::bigint, 1416642::integer, 100::bigint), -- 2025 caught: Ahmed Daniyal
  (157793::bigint, 1416642::integer, 66::bigint), -- 2025 caught: Aamer Azmat
  (157843::bigint, 1416642::integer, 66::bigint), -- 2025 caught: Aamer Azmat
  (157884::bigint, 1416643::integer, 180::bigint), -- 2025 run out: Azam Khan
  (157902::bigint, 1416643::integer, 39::bigint), -- 2025 caught: Haider Ali
  (157966::bigint, 1416643::integer, 381::bigint), -- 2025 caught: JO Holder
  (157998::bigint, 1416643::integer, 313::bigint), -- 2025 caught: Khurram Shahzad
  (158012::bigint, 1416643::integer, 354::bigint), -- 2025 caught: Mohammad Wasim
  (158018::bigint, 1416643::integer, 392::bigint), -- 2025 caught: MS Chapman
  (158022::bigint, 1416643::integer, 354::bigint), -- 2025 caught: Mohammad Wasim
  (158032::bigint, 1416643::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (158038::bigint, 1416643::integer, 354::bigint), -- 2025 caught: Mohammad Wasim
  (158049::bigint, 1416643::integer, 58::bigint), -- 2025 caught: Faheem Ashraf
  (158097::bigint, 1416643::integer, 251::bigint), -- 2025 caught: Khawaja Nafay
  (158208::bigint, 1416644::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (158212::bigint, 1416644::integer, 63::bigint), -- 2025 caught: Babar Azam
  (158215::bigint, 1416644::integer, 62::bigint), -- 2025 caught: Saim Ayub
  (158258::bigint, 1416644::integer, 349::bigint), -- 2025 caught: JM Vince
  (158305::bigint, 1416644::integer, 349::bigint), -- 2025 caught: JM Vince
  (158338::bigint, 1416644::integer, 383::bigint), -- 2025 caught: DA Warner
  (158345::bigint, 1416644::integer, 349::bigint), -- 2025 caught: JM Vince
  (158348::bigint, 1416644::integer, 71::bigint), -- 2025 run out: Saad Baig
  (158403::bigint, 1416645::integer, 58::bigint), -- 2025 caught: Faheem Ashraf
  (158442::bigint, 1416645::integer, 256::bigint), -- 2025 caught: Hassan Nawaz
  (158454::bigint, 1416645::integer, 65::bigint), -- 2025 caught: Danish Aziz
  (158462::bigint, 1416645::integer, 251::bigint), -- 2025 caught: Khawaja Nafay
  (158483::bigint, 1416645::integer, 256::bigint), -- 2025 caught: Hassan Nawaz
  (158542::bigint, 1416645::integer, 66::bigint), -- 2025 caught: Aamer Azmat
  (158561::bigint, 1416645::integer, 332::bigint), -- 2025 caught: Tayyab Tahir
  (158590::bigint, 1416645::integer, 404::bigint), -- 2025 caught: Jahanzaib Sultan
  (158592::bigint, 1416645::integer, 332::bigint), -- 2025 run out: Tayyab Tahir
  (158631::bigint, 1416646::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (158644::bigint, 1416646::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (158669::bigint, 1416646::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (158676::bigint, 1416646::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (158690::bigint, 1416646::integer, 146::bigint), -- 2025 run out: Mohammad Haris
  (158724::bigint, 1416646::integer, 306::bigint), -- 2025 caught: Abdullah Shafique
  (158734::bigint, 1416646::integer, 379::bigint), -- 2025 caught: Muhammad Naeem
  (158810::bigint, 1416647::integer, 303::bigint), -- 2025 caught: TL Seifert
  (158831::bigint, 1416647::integer, 303::bigint), -- 2025 stumped: TL Seifert
  (158868::bigint, 1416647::integer, 186::bigint), -- 2025 caught: Irfan Khan
  (158930::bigint, 1416647::integer, 286::bigint), -- 2025 caught: Mohammad Rizwan
  (159017::bigint, 1416647::integer, 176::bigint), -- 2025 run out: CJ Jordan
  (159099::bigint, 1416648::integer, 15::bigint), -- 2025 caught: Abbas Afridi
  (159109::bigint, 1416648::integer, 383::bigint), -- 2025 caught: DA Warner
  (159116::bigint, 1416648::integer, 308::bigint), -- 2025 run out: Khushdil Shah
  (159205::bigint, 1416648::integer, 296::bigint), -- 2025 caught: Agha Salman
  (159211::bigint, 1416648::integer, 192::bigint), -- 2025 caught: Shadab Khan
  (159228::bigint, 1416648::integer, 39::bigint), -- 2025 caught: Haider Ali
  (159237::bigint, 1416648::integer, 296::bigint), -- 2025 caught: Agha Salman
  (159255::bigint, 1416648::integer, 409::bigint), -- 2025 caught: Ghazi Ghori
  (159276::bigint, 1416649::integer, 309::bigint), -- 2025 caught: Naseem Shah
  (159296::bigint, 1416649::integer, 409::bigint), -- 2025 caught: Ghazi Ghori
  (159304::bigint, 1416649::integer, 192::bigint), -- 2025 caught: Shadab Khan
  (159336::bigint, 1416649::integer, 119::bigint), -- 2025 caught: Sahibzada Farhan
  (159390::bigint, 1416649::integer, 192::bigint), -- 2025 caught: Shadab Khan
  (159460::bigint, 1416649::integer, 251::bigint), -- 2025 caught: Khawaja Nafay
  (159477::bigint, 1416649::integer, 314::bigint), -- 2025 caught: Saud Shakeel
  (159491::bigint, 1416649::integer, 58::bigint), -- 2025 caught: Faheem Ashraf
  (159501::bigint, 1416649::integer, 412::bigint), -- 2025 caught: FH Allen
  (159502::bigint, 1416649::integer, 412::bigint), -- 2025 caught: FH Allen
  (159510::bigint, 1416649::integer, 251::bigint), -- 2025 caught: Khawaja Nafay
  (159516::bigint, 1416649::integer, 256::bigint), -- 2025 caught: Hassan Nawaz
  (159541::bigint, 1416650::integer, 36::bigint), -- 2025 caught: Asif Ali
  (159561::bigint, 1416650::integer, 379::bigint), -- 2025 caught: Muhammad Naeem
  (159585::bigint, 1416650::integer, 407::bigint), -- 2025 caught: MDKJ Perera
  (159611::bigint, 1416650::integer, 279::bigint), -- 2025 caught: PBB Rajapaksa
  (159616::bigint, 1416650::integer, 200::bigint), -- 2025 caught: Zaman Khan
  (159632::bigint, 1416650::integer, 279::bigint), -- 2025 caught: PBB Rajapaksa
  (159676::bigint, 1416650::integer, 349::bigint), -- 2025 caught: JM Vince
  (159698::bigint, 1416650::integer, 250::bigint), -- 2025 caught: Mohammad Nabi
  (159742::bigint, 1416650::integer, 349::bigint), -- 2025 caught: JM Vince
  (159759::bigint, 1416650::integer, 173::bigint), -- 2025 caught: Aamer Jamal
  (159774::bigint, 1416651::integer, 119::bigint), -- 2025 caught: Sahibzada Farhan
  (159818::bigint, 1416651::integer, 119::bigint), -- 2025 stumped: Sahibzada Farhan
  (159834::bigint, 1416651::integer, 192::bigint), -- 2025 caught: Shadab Khan
  (159879::bigint, 1416651::integer, 296::bigint), -- 2025 caught: Agha Salman
  (159885::bigint, 1416651::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (159887::bigint, 1416651::integer, 119::bigint), -- 2025 run out: Sahibzada Farhan
  (159907::bigint, 1416651::integer, 407::bigint), -- 2025 caught: MDKJ Perera
  (159925::bigint, 1416651::integer, 372::bigint), -- 2025 caught: Fakhar Zaman
  (159949::bigint, 1416651::integer, 379::bigint), -- 2025 caught: Muhammad Naeem
  (159959::bigint, 1416651::integer, 36::bigint), -- 2025 caught: Asif Ali
  (159964::bigint, 1416651::integer, 306::bigint), -- 2025 run out: Abdullah Shafique
  (159983::bigint, 1416651::integer, 238::bigint), -- 2025 caught: Salman Mirza
  (160000::bigint, 1416652::integer, 407::bigint), -- 2025 caught: MDKJ Perera
  (160003::bigint, 1416652::integer, 282::bigint), -- 2025 caught: Haris Rauf
  (160023::bigint, 1416652::integer, 312::bigint), -- 2025 caught: Shaheen Shah Afridi
  (160063::bigint, 1416652::integer, 312::bigint), -- 2025 caught: Shaheen Shah Afridi
  (160091::bigint, 1416652::integer, 414::bigint), -- 2025 caught: Mohammad Azab
  (160094::bigint, 1416652::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (160098::bigint, 1416652::integer, 312::bigint), -- 2025 caught: Shaheen Shah Afridi
  (160107::bigint, 1416652::integer, 379::bigint), -- 2025 caught: Muhammad Naeem
  (160159::bigint, 1416652::integer, 405::bigint), -- 2025 caught: WIA Fernando
  (160183::bigint, 1416652::integer, 313::bigint), -- 2025 caught: Khurram Shahzad
  (160208::bigint, 1416652::integer, 405::bigint), -- 2025 caught: WIA Fernando
  (160322::bigint, 1416653::integer, 393::bigint), -- 2025 stumped: BKG Mendis
  (160324::bigint, 1416653::integer, 58::bigint), -- 2025 caught: Faheem Ashraf
  (160337::bigint, 1416653::integer, 412::bigint), -- 2025 caught: FH Allen
  (160351::bigint, 1416653::integer, 222::bigint), -- 2025 caught: Shoaib Malik
  (160360::bigint, 1416653::integer, 372::bigint), -- 2025 caught: Fakhar Zaman
  (160363::bigint, 1416653::integer, 283::bigint), -- 2025 caught: Sikandar Raza
  (160369::bigint, 1416653::integer, 378::bigint), -- 2025 caught: DJ Mitchell
  (160388::bigint, 1416653::integer, 79::bigint), -- 2025 caught: SW Billings
  (160426::bigint, 1416653::integer, 282::bigint), -- 2025 caught: Haris Rauf
  (160428::bigint, 1416653::integer, 312::bigint), -- 2025 caught: Shaheen Shah Afridi
  (160434::bigint, 1416653::integer, 379::bigint), -- 2025 caught: Muhammad Naeem
  (160465::bigint, 1416654::integer, 62::bigint), -- 2025 run out: Saim Ayub
  (160538::bigint, 1416654::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (160541::bigint, 1416654::integer, 334::bigint), -- 2025 caught: Hussain Talat
  (160558::bigint, 1416654::integer, 62::bigint), -- 2025 caught: Saim Ayub
  (160572::bigint, 1416654::integer, 206::bigint), -- 2025 caught: T Kohler-Cadmore
  (160593::bigint, 1416654::integer, 381::bigint), -- 2025 caught: JO Holder
  (160610::bigint, 1416654::integer, 380::bigint), -- 2025 caught: Muhammad Shahzad
  (160636::bigint, 1416654::integer, 119::bigint), -- 2025 caught: Sahibzada Farhan
  (160653::bigint, 1416654::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (160665::bigint, 1416654::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (160669::bigint, 1416654::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (160689::bigint, 1416654::integer, 257::bigint), -- 2025 caught: Mohammad Nawaz
  (160708::bigint, 1416655::integer, 15::bigint), -- 2025 caught: Abbas Afridi
  (160723::bigint, 1416655::integer, 236::bigint), -- 2025 caught: Arafat Minhas
  (160795::bigint, 1416655::integer, 408::bigint), -- 2025 caught: AF Milne
  (160810::bigint, 1416655::integer, 186::bigint), -- 2025 caught: Irfan Khan
  (160814::bigint, 1416655::integer, 40::bigint), -- 2025 caught: Hasan Ali
  (160822::bigint, 1416655::integer, 383::bigint), -- 2025 run out: DA Warner
  (160824::bigint, 1416655::integer, 79::bigint), -- 2025 caught: SW Billings
  (160862::bigint, 1416655::integer, 378::bigint), -- 2025 caught: DJ Mitchell
  (160867::bigint, 1416655::integer, 79::bigint), -- 2025 caught: SW Billings
  (160871::bigint, 1416655::integer, 378::bigint), -- 2025 caught: DJ Mitchell
  (160877::bigint, 1416655::integer, 79::bigint), -- 2025 caught: SW Billings
  (160883::bigint, 1416655::integer, 200::bigint), -- 2025 caught: Zaman Khan
  (160970::bigint, 1416656::integer, 196::bigint), -- 2025 caught: Usman Khan
  (160993::bigint, 1416656::integer, 22::bigint), -- 2025 caught: Iftikhar Ahmed
  (161010::bigint, 1416656::integer, 310::bigint), -- 2025 caught: Ubaid Shah
  (161029::bigint, 1416656::integer, 154::bigint), -- 2025 caught: SD Hope
  (161035::bigint, 1416656::integer, 362::bigint), -- 2025 caught: DJ Willey
  (161058::bigint, 1416656::integer, 389::bigint), -- 2025 caught: MG Bracewell
  (161069::bigint, 1416656::integer, 119::bigint), -- 2025 caught: Sahibzada Farhan
  (161101::bigint, 1416656::integer, 377::bigint), -- 2025 caught: RP Meredith
  (161125::bigint, 1416656::integer, 246::bigint), -- 2025 caught: C Munro
  (161130::bigint, 1416656::integer, 380::bigint), -- 2025 caught: Muhammad Shahzad
  (161145::bigint, 1416656::integer, 381::bigint), -- 2025 caught: JO Holder
  (161152::bigint, 1416656::integer, 377::bigint), -- 2025 caught: RP Meredith
  (161164::bigint, 1416656::integer, 377::bigint), -- 2025 caught: RP Meredith
  (161181::bigint, 1416656::integer, 381::bigint), -- 2025 caught: JO Holder
  (161217::bigint, 1416657::integer, 58::bigint), -- 2025 caught: Faheem Ashraf
  (161274::bigint, 1416657::integer, 412::bigint), -- 2025 caught: FH Allen
  (161301::bigint, 1416657::integer, 412::bigint), -- 2025 caught: FH Allen
  (161304::bigint, 1416657::integer, 58::bigint), -- 2025 caught: Faheem Ashraf
  (161310::bigint, 1416657::integer, 250::bigint), -- 2025 caught: Mohammad Nabi
  (161312::bigint, 1416657::integer, 308::bigint), -- 2025 caught: Khushdil Shah
  (161329::bigint, 1416657::integer, 40::bigint), -- 2025 caught: Hasan Ali
  (161334::bigint, 1416657::integer, 173::bigint), -- 2025 caught: Aamer Jamal
  (161342::bigint, 1416657::integer, 173::bigint), -- 2025 caught: Aamer Jamal
  (161362::bigint, 1416657::integer, 173::bigint), -- 2025 caught: Aamer Jamal
  (161477::bigint, 1416658::integer, 22::bigint), -- 2025 caught: Iftikhar Ahmed
  (161515::bigint, 1416658::integer, 362::bigint), -- 2025 caught: DJ Willey
  (161522::bigint, 1416658::integer, 174::bigint), -- 2025 caught: Akif Javed
  (161549::bigint, 1416658::integer, 286::bigint), -- 2025 caught: Mohammad Rizwan
  (161553::bigint, 1416658::integer, 22::bigint), -- 2025 caught: Iftikhar Ahmed
  (161574::bigint, 1416658::integer, 363::bigint), -- 2025 caught: L Wood
  (161596::bigint, 1416658::integer, 385::bigint), -- 2025 caught: MJ Owen
  (161601::bigint, 1416658::integer, 386::bigint), -- 2025 caught: AS Joseph
  (161620::bigint, 1416658::integer, 62::bigint), -- 2025 caught: Saim Ayub
  (161623::bigint, 1416658::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (161631::bigint, 1416658::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (161648::bigint, 1416658::integer, 363::bigint), -- 2025 caught: L Wood
  (161650::bigint, 1416658::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (161678::bigint, 1416659::integer, 62::bigint), -- 2025 caught: Saim Ayub
  (161720::bigint, 1416659::integer, 384::bigint), -- 2025 caught: Abdul Samad
  (161755::bigint, 1416659::integer, 146::bigint), -- 2025 caught: Mohammad Haris
  (161772::bigint, 1416659::integer, 146::bigint), -- 2025 run out: Mohammad Haris
  (161773::bigint, 1416659::integer, 385::bigint), -- 2025 caught: MJ Owen
  (161785::bigint, 1416659::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (161820::bigint, 1416659::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (161824::bigint, 1416659::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (161842::bigint, 1416659::integer, 354::bigint), -- 2025 caught: Mohammad Wasim
  (161843::bigint, 1416659::integer, 393::bigint), -- 2025 caught: BKG Mendis
  (161851::bigint, 1416659::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (161868::bigint, 1416659::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (161871::bigint, 1416659::integer, 289::bigint), -- 2025 caught: RR Rossouw
  (131147::bigint, 1416520::integer, 286::bigint), -- 2018 Super Over run out (Mohammad Rizwan)
  (131154::bigint, 1416520::integer, 286::bigint) -- 2018 Super Over run out (Mohammad Rizwan)
) AS v(delivery_id, match_id, fielder_id)
WHERE d.delivery_id = v.delivery_id AND d.match_id = v.match_id AND d.fielder_id IS NULL;

-- 6. Rebuild scorecard_batters.out_description across all matches with full cricket dismissal strings
WITH last_dismissals AS (
  SELECT DISTINCT ON (d.match_id, d.player_dismissed_id)
    d.match_id,
    d.player_dismissed_id AS player_id,
    d.wicket_type,
    REPLACE(REPLACE(REPLACE(LOWER(TRIM(COALESCE(d.wicket_type, ''))), ' ', ''), '_', ''), '-', '') AS wkind,
    d.bowler_id,
    d.fielder_id,
    bp.full_name AS bowler_name,
    fp.full_name AS fielder_name
  FROM public.deliveries d
  LEFT JOIN public.player bp ON bp.id = d.bowler_id
  LEFT JOIN public.player fp ON fp.id = d.fielder_id
  WHERE d.player_dismissed_id IS NOT NULL
    AND d.wicket_type IS NOT NULL
    AND TRIM(d.wicket_type) <> ''
    AND REPLACE(REPLACE(REPLACE(LOWER(TRIM(d.wicket_type)), ' ', ''), '_', ''), '-', '') <> 'retiredhurt'
  ORDER BY d.match_id, d.player_dismissed_id, d.innings DESC, d.over_num DESC, d.ball_num DESC, d.delivery_id DESC
)
UPDATE public.scorecard_batters sb
SET out_description = CASE
  WHEN ld.wkind IN ('caughtandbowled', 'caught&bowled') AND ld.bowler_name IS NOT NULL THEN 'c & b ' || ld.bowler_name
  WHEN ld.wkind = 'caught' AND ld.fielder_id IS NOT NULL AND ld.fielder_id = ld.bowler_id AND ld.bowler_name IS NOT NULL THEN 'c & b ' || ld.bowler_name
  WHEN ld.wkind = 'caught' AND ld.fielder_name IS NOT NULL AND ld.bowler_name IS NOT NULL THEN 'c ' || ld.fielder_name || ' b ' || ld.bowler_name
  WHEN ld.wkind = 'caught' AND ld.bowler_name IS NOT NULL THEN 'c ? b ' || ld.bowler_name
  WHEN ld.wkind = 'stumped' AND ld.fielder_name IS NOT NULL AND ld.bowler_name IS NOT NULL THEN 'st ' || ld.fielder_name || ' b ' || ld.bowler_name
  WHEN ld.wkind = 'stumped' AND ld.bowler_name IS NOT NULL THEN 'st b ' || ld.bowler_name
  WHEN ld.wkind = 'bowled' AND ld.bowler_name IS NOT NULL THEN 'b ' || ld.bowler_name
  WHEN ld.wkind = 'lbw' AND ld.bowler_name IS NOT NULL THEN 'lbw b ' || ld.bowler_name
  WHEN ld.wkind = 'hitwicket' AND ld.bowler_name IS NOT NULL THEN 'hit wicket b ' || ld.bowler_name
  WHEN ld.wkind = 'runout' AND ld.fielder_name IS NOT NULL THEN 'run out (' || ld.fielder_name || ')'
  WHEN ld.wkind = 'runout' THEN 'run out'
  ELSE ld.wicket_type
END
FROM last_dismissals ld
WHERE sb.match_id = ld.match_id AND sb.player_id = ld.player_id AND sb.is_out = TRUE;

COMMIT;
