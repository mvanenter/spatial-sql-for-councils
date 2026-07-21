-- =============================================================================
-- 02_sample_data.sql
-- A small, hand-built sample dataset so anyone can clone this repo and get real
-- results from every query without downloading gigabytes of council data.
--
-- All coordinates are NZGD2000 / NZTM2000 (EPSG:2193), placed around central
-- Christchurch (roughly easting 1,570,000 / northing 5,180,000). Because NZTM
-- is metric, the numbers below are metres and line up with the distances used
-- in the queries.
--
-- The data is deliberately arranged so each query returns a clear "hit" and a
-- "control" row that is correctly left out. Comments below say which is which.
--
-- To run the same queries against the real thing instead, load the LINZ and
-- CCC layers listed in DATA_SOURCES.md into these same tables.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Parcels. A cluster of ten near the proposed cycleway and the flood overlay.
-- 40 m squares. Reused by the cycleway, flood-consent and designation queries.
-- -----------------------------------------------------------------------------
INSERT INTO parcel (parcel_id, appellation, parcel_intent, geom) VALUES
(1, 'Lot 1 DP 30001', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570080 5180040,1570120 5180040,1570120 5180080,1570080 5180080,1570080 5180040))', 2193)), -- PA, near cycleway, in flood overlay
(2, 'Lot 2 DP 30001', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570230 5180040,1570270 5180040,1570270 5180080,1570230 5180080,1570230 5180040))', 2193)), -- PB, near cycleway, in flood overlay
(3, 'Lot 3 DP 30001', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570380 5180040,1570420 5180040,1570420 5180080,1570380 5180080,1570380 5180040))', 2193)), -- PC, near cycleway, near designation
(4, 'Lot 4 DP 30001', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570080 5180230,1570120 5180230,1570120 5180270,1570080 5180270,1570080 5180230))', 2193)), -- PD, in flood overlay, far from cycleway
(5, 'Lot 5 DP 30001', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570230 5180230,1570270 5180230,1570270 5180270,1570230 5180270,1570230 5180230))', 2193)), -- PE, in flood overlay, far from cycleway
(6, 'Lot 6 DP 30001', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570380 5180230,1570420 5180230,1570420 5180270,1570380 5180270,1570380 5180230))', 2193)), -- PF, near designation
(7, 'Lot 7 DP 30002', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570680 5180380,1570720 5180380,1570720 5180420,1570680 5180420,1570680 5180380))', 2193)),
(8, 'Lot 8 DP 30002', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570830 5180380,1570870 5180380,1570870 5180420,1570830 5180420,1570830 5180380))', 2193)),
(9, 'Lot 9 DP 30002', 'Fee Simple Title', ST_GeomFromText('POLYGON((1570680 5180580,1570720 5180580,1570720 5180620,1570680 5180620,1570680 5180580))', 2193)),
(10,'Lot 10 DP 30002','Fee Simple Title', ST_GeomFromText('POLYGON((1570830 5180580,1570870 5180580,1570870 5180620,1570830 5180620,1570830 5180580))', 2193));

-- -----------------------------------------------------------------------------
-- Proposed cycleway centreline, running west to east along northing 5,180,000.
-- Parcels 1, 2, 3 sit about 40 m off it (within 100 m). Parcels 4, 5 are ~230 m
-- away (outside 100 m).
-- -----------------------------------------------------------------------------
INSERT INTO proposed_cycleway (cycleway_id, route_name, geom) VALUES
(1, 'Proposed Opawaho River Link', ST_GeomFromText('LINESTRING(1570000 5180000, 1571000 5180000)', 2193));

-- -----------------------------------------------------------------------------
-- Flood overlay covering the lower-left parcel cluster. Contains parcels 1, 2,
-- 4, 5. Parcel 3 sits just outside it.
-- -----------------------------------------------------------------------------
INSERT INTO flood_overlay (overlay_id, overlay_name, geom) VALUES
(1, 'High Flood Hazard Management Area', ST_GeomFromText('POLYGON((1570050 5180030,1570300 5180030,1570300 5180300,1570050 5180300,1570050 5180030))', 2193));

-- -----------------------------------------------------------------------------
-- Building consents. Parcel 1 has a recent consent (2024), parcel 2 has an old
-- one (2019). Parcels 4 and 5 have none. Used by the flood-consent-gap query.
-- Today is treated as 2026, so 2019 counts as "not recent" (older than 5 years).
-- -----------------------------------------------------------------------------
INSERT INTO building_consent (consent_id, parcel_id, work_type, issued_date, geom) VALUES
('BC/2024/1042', 1, 'New dwelling',       DATE '2024-05-10', ST_GeomFromText('POINT(1570100 5180060)', 2193)),
('BC/2019/0777', 2, 'Garage',             DATE '2019-03-01', ST_GeomFromText('POINT(1570250 5180060)', 2193)),
('BC/2025/2100', 8, 'Deck (out of area)', DATE '2025-08-20', ST_GeomFromText('POINT(1570850 5180400)', 2193));

-- -----------------------------------------------------------------------------
-- Proposed designation: a safeguarded future road corridor running north-south
-- at easting 1,570,380. A 20 m buffer clips parcels 3 and 6.
-- -----------------------------------------------------------------------------
INSERT INTO proposed_designation (designation_id, purpose, geom) VALUES
(1, 'Future arterial road widening', ST_GeomFromText('LINESTRING(1570380 5180000, 1570380 5180700)', 2193));

-- -----------------------------------------------------------------------------
-- Parks and playgrounds.
-- Park 1 has a playground inside it. Park 2 has none within 800 m.
-- -----------------------------------------------------------------------------
INSERT INTO park (park_id, park_name, geom) VALUES
(1, 'Riverside Green',  ST_GeomFromText('POLYGON((1570650 5180850,1570750 5180850,1570750 5180950,1570650 5180950,1570650 5180850))', 2193)),
(2, 'Kahikatea Reserve',ST_GeomFromText('POLYGON((1571550 5180850,1571650 5180850,1571650 5180950,1571550 5180950,1571550 5180850))', 2193)); -- ~880 m from nearest playground

INSERT INTO playground (playground_id, playground_name, geom) VALUES
(1, 'Riverside Green Playground', ST_GeomFromText('POINT(1570720 5180880)', 2193)), -- inside park 1
(2, 'Distant Play Space',         ST_GeomFromText('POINT(1572500 5180900)', 2193)); -- far from both parks

-- -----------------------------------------------------------------------------
-- Roads and school zones.
-- Road 1: last resurfaced 2009 (overdue) and crosses a school zone -> flagged.
-- Road 2: resurfaced 2023 (not overdue) though it also crosses a school zone.
-- Road 3: overdue but nowhere near a school zone.
-- -----------------------------------------------------------------------------
INSERT INTO road_segment (road_id, road_name, surface, last_resurfaced, geom) VALUES
(1, 'Kowhai Street', 'Asphalt',  DATE '2009-06-01', ST_GeomFromText('LINESTRING(1571000 5181000, 1571200 5181000)', 2193)),
(2, 'Rata Road',     'Asphalt',  DATE '2023-11-01', ST_GeomFromText('LINESTRING(1571000 5182000, 1571200 5182000)', 2193)),
(3, 'Totara Lane',   'Chipseal', DATE '2007-01-01', ST_GeomFromText('LINESTRING(1573000 5181000, 1573200 5181000)', 2193));

INSERT INTO school_zone (zone_id, school_name, geom) VALUES
(1, 'Waimairi Primary', ST_GeomFromText('POLYGON((1571050 5180950,1571250 5180950,1571250 5181100,1571050 5181100,1571050 5180950))', 2193)), -- crosses road 1
(2, 'Fendalton School', ST_GeomFromText('POLYGON((1571050 5181950,1571250 5181950,1571250 5182100,1571050 5182100,1571050 5181950))', 2193)); -- crosses road 2

-- -----------------------------------------------------------------------------
-- Buildings, fire hydrants.
-- Building 2 has no hydrant within 90 m -> flagged as a coverage gap.
-- Buildings 1, 3, 4 each have a hydrant within 90 m.
-- Building 3 also straddles a reserve boundary (see below).
-- -----------------------------------------------------------------------------
INSERT INTO building (building_id, use_category, geom) VALUES
(1, 'Residential', ST_GeomFromText('POLYGON((1571992 5180092,1572008 5180092,1572008 5180108,1571992 5180108,1571992 5180092))', 2193)),
(2, 'Residential', ST_GeomFromText('POLYGON((1571992 5180392,1572008 5180392,1572008 5180408,1571992 5180408,1571992 5180392))', 2193)), -- no hydrant within 90 m
(3, 'Shed',        ST_GeomFromText('POLYGON((1576175 5180185,1576205 5180185,1576205 5180215,1576175 5180215,1576175 5180185))', 2193)), -- crosses reserve boundary
(4, 'Residential', ST_GeomFromText('POLYGON((1576085 5180405,1576115 5180405,1576115 5180435,1576085 5180435,1576085 5180405))', 2193));

INSERT INTO fire_hydrant (hydrant_id, geom) VALUES
(1, ST_GeomFromText('POINT(1572010 5180150)', 2193)), -- ~51 m from building 1
(2, ST_GeomFromText('POINT(1576190 5180230)', 2193)), -- ~30 m from building 3
(3, ST_GeomFromText('POINT(1576100 5180450)', 2193)); -- ~30 m from building 4

-- -----------------------------------------------------------------------------
-- Residential addresses and bus stops.
-- Address 2 is ~450 m from its nearest stop -> flagged as poorly served.
-- Address 1 is ~70 m from a stop.
-- -----------------------------------------------------------------------------
INSERT INTO address (address_id, full_address, parcel_id, is_residential, geom) VALUES
(1, '12 Kowhai Street', 1, true, ST_GeomFromText('POINT(1573000 5180100)', 2193)),
(2, '48 Rata Road',     2, true, ST_GeomFromText('POINT(1573000 5180600)', 2193)); -- >400 m from nearest stop

INSERT INTO bus_stop (stop_id, stop_name, geom) VALUES
(1, 'Kowhai Street stop', ST_GeomFromText('POINT(1573050 5180150)', 2193)),
(2, 'Depot terminus',     ST_GeomFromText('POINT(1574500 5180600)', 2193));

-- -----------------------------------------------------------------------------
-- Heritage area and resource consents.
-- Consent RMA/2026/88 sits inside the heritage area -> flagged for review.
-- Consent RMA/2026/91 is outside it.
-- -----------------------------------------------------------------------------
INSERT INTO heritage_area (heritage_id, heritage_name, geom) VALUES
(1, 'Cranmer Square Heritage Area', ST_GeomFromText('POLYGON((1574000 5180100,1574200 5180100,1574200 5180300,1574000 5180300,1574000 5180100))', 2193));

INSERT INTO resource_consent (consent_id, activity, status, lodged_date, geom) VALUES
('RMA/2026/88', 'Alterations to villa', 'Under assessment', DATE '2026-06-15', ST_GeomFromText('POINT(1574100 5180200)', 2193)), -- inside heritage area
('RMA/2026/91', 'New carport',          'Lodged',           DATE '2026-07-01', ST_GeomFromText('POINT(1575000 5180200)', 2193)); -- outside

-- -----------------------------------------------------------------------------
-- Reserve and encroaching building.
-- Building 3 overlaps the eastern reserve boundary -> encroachment.
-- Building 4 is entirely outside the reserve.
-- -----------------------------------------------------------------------------
INSERT INTO reserve (reserve_id, reserve_name, geom) VALUES
(1, 'Otakaro Reserve', ST_GeomFromText('POLYGON((1576000 5180100,1576200 5180100,1576200 5180300,1576000 5180300,1576000 5180100))', 2193));

-- -----------------------------------------------------------------------------
-- Suburbs and street trees, for the canopy density query.
-- Addington holds 5 trees, Spreydon holds 2. Each suburb is 0.25 sq km.
-- -----------------------------------------------------------------------------
INSERT INTO suburb (suburb_id, suburb_name, geom) VALUES
(1, 'Addington', ST_GeomFromText('POLYGON((1577000 5180000,1577500 5180000,1577500 5180500,1577000 5180500,1577000 5180000))', 2193)),
(2, 'Spreydon',  ST_GeomFromText('POLYGON((1577500 5180000,1578000 5180000,1578000 5180500,1577500 5180500,1577500 5180000))', 2193));

INSERT INTO street_tree (tree_id, species, geom) VALUES
(1, 'Kowhai',        ST_GeomFromText('POINT(1577100 5180100)', 2193)),
(2, 'Titoki',        ST_GeomFromText('POINT(1577200 5180150)', 2193)),
(3, 'London plane',  ST_GeomFromText('POINT(1577300 5180200)', 2193)),
(4, 'Ngaio',         ST_GeomFromText('POINT(1577150 5180300)', 2193)),
(5, 'Cabbage tree',  ST_GeomFromText('POINT(1577400 5180400)', 2193)),
(6, 'Oak',           ST_GeomFromText('POINT(1577600 5180200)', 2193)),
(7, 'Kahikatea',     ST_GeomFromText('POINT(1577700 5180300)', 2193));

-- Recompute planner statistics after the bulk load.
ANALYZE;
