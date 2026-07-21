-- =============================================================================
-- 01_schema.sql
-- Creates the PostGIS schema used by every query in this repo.
--
-- Everything is modelled on data that a New Zealand territorial authority
-- actually holds, drawn from LINZ Data Service and the Christchurch City
-- Council Open Data Portal. See DATA_SOURCES.md for the exact real-world layer
-- that each table stands in for.
--
-- Coordinate system: NZGD2000 / New Zealand Transverse Mercator 2000
-- (EPSG:2193). This is the projection LINZ and CCC publish in. It is a metric
-- projection, so distances passed to ST_DWithin and ST_Buffer are in metres.
-- That is the whole reason we do not reproject to lat/long: 100 means 100 m.
--
-- Run order:
--   psql -d council -f setup/01_schema.sql
--   psql -d council -f setup/02_sample_data.sql
-- Then run any file in queries/.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS postgis;

-- Start clean so the script is safe to re-run.
DROP TABLE IF EXISTS
    parcel, address, building, building_consent, resource_consent,
    proposed_cycleway, proposed_designation, park, playground,
    road_segment, school_zone, flood_overlay, fire_hydrant, bus_stop,
    heritage_area, reserve, street_tree, suburb
CASCADE;

-- -----------------------------------------------------------------------------
-- Cadastre and property
-- -----------------------------------------------------------------------------

-- Land parcels. Stands in for LINZ "NZ Primary Parcels" (layer 51571).
-- Real parcels are MultiPolygon; single Polygon is fine for a sample.
CREATE TABLE parcel (
    parcel_id     integer PRIMARY KEY,
    appellation   text,               -- e.g. "Lot 3 DP 12345"
    parcel_intent text,               -- e.g. "Fee Simple Title", "Road"
    geom          geometry(Polygon, 2193)
);

-- Address points. Stands in for LINZ "NZ Addresses" (layer 53353).
CREATE TABLE address (
    address_id    integer PRIMARY KEY,
    full_address  text,
    parcel_id     integer REFERENCES parcel(parcel_id),
    is_residential boolean DEFAULT true,
    geom          geometry(Point, 2193)
);

-- Building outlines. Stands in for LINZ "NZ Building Outlines" (layer 101290).
CREATE TABLE building (
    building_id   integer PRIMARY KEY,
    use_category  text,
    geom          geometry(Polygon, 2193)
);

-- -----------------------------------------------------------------------------
-- Consents (attribute-rich, joined to space by parcel or point)
-- -----------------------------------------------------------------------------

-- Building consents. Stands in for a council building consent register.
CREATE TABLE building_consent (
    consent_id    text PRIMARY KEY,   -- e.g. "BC/2024/1042"
    parcel_id     integer REFERENCES parcel(parcel_id),
    work_type     text,
    issued_date   date,
    geom          geometry(Point, 2193)
);

-- Resource consents. Stands in for a council resource consent register.
CREATE TABLE resource_consent (
    consent_id    text PRIMARY KEY,   -- e.g. "RMA/2026/88"
    activity      text,
    status        text,               -- e.g. "Lodged", "Under assessment"
    lodged_date   date,
    geom          geometry(Point, 2193)
);

-- -----------------------------------------------------------------------------
-- Proposals (draft infrastructure, not yet built)
-- -----------------------------------------------------------------------------

-- A proposed cycleway centreline going out for public consultation.
CREATE TABLE proposed_cycleway (
    cycleway_id   integer PRIMARY KEY,
    route_name    text,
    geom          geometry(LineString, 2193)
);

-- A proposed designation, e.g. a future road corridor safeguarded in the plan.
CREATE TABLE proposed_designation (
    designation_id integer PRIMARY KEY,
    purpose       text,
    geom          geometry(LineString, 2193)
);

-- -----------------------------------------------------------------------------
-- Green assets and recreation. CCC Open Data "Green Assets" / "Recreation".
-- -----------------------------------------------------------------------------

CREATE TABLE park (
    park_id       integer PRIMARY KEY,
    park_name     text,
    geom          geometry(Polygon, 2193)
);

CREATE TABLE playground (
    playground_id integer PRIMARY KEY,
    playground_name text,
    geom          geometry(Point, 2193)
);

CREATE TABLE reserve (
    reserve_id    integer PRIMARY KEY,
    reserve_name  text,
    geom          geometry(Polygon, 2193)
);

CREATE TABLE street_tree (
    tree_id       integer PRIMARY KEY,
    species       text,
    geom          geometry(Point, 2193)
);

-- -----------------------------------------------------------------------------
-- Transportation. CCC Open Data "Transportation".
-- -----------------------------------------------------------------------------

CREATE TABLE road_segment (
    road_id           integer PRIMARY KEY,
    road_name         text,
    surface           text,           -- e.g. "Asphalt", "Chipseal"
    last_resurfaced   date,
    geom              geometry(LineString, 2193)
);

CREATE TABLE bus_stop (
    stop_id       integer PRIMARY KEY,
    stop_name     text,
    geom          geometry(Point, 2193)
);

-- Utility asset used for fire-fighting coverage checks.
CREATE TABLE fire_hydrant (
    hydrant_id    integer PRIMARY KEY,
    geom          geometry(Point, 2193)
);

-- -----------------------------------------------------------------------------
-- Planning overlays and administrative areas. CCC Open Data "District Plan".
-- -----------------------------------------------------------------------------

-- Modelled on the CCC "High Flood Hazard Management Area" overlay.
CREATE TABLE flood_overlay (
    overlay_id    integer PRIMARY KEY,
    overlay_name  text,
    geom          geometry(Polygon, 2193)
);

CREATE TABLE heritage_area (
    heritage_id   integer PRIMARY KEY,
    heritage_name text,
    geom          geometry(Polygon, 2193)
);

-- School enrolment zones, used to prioritise safety work near schools.
CREATE TABLE school_zone (
    zone_id       integer PRIMARY KEY,
    school_name   text,
    geom          geometry(Polygon, 2193)
);

-- Suburb / locality boundaries. Stands in for LINZ "NZ Suburbs and Localities".
CREATE TABLE suburb (
    suburb_id     integer PRIMARY KEY,
    suburb_name   text,
    geom          geometry(Polygon, 2193)
);

-- -----------------------------------------------------------------------------
-- Spatial indexes.
-- A GiST index on each geometry column is what makes ST_DWithin, ST_Intersects
-- and the rest fast on real data volumes. Without these, every spatial query
-- is a full table scan. Council datasets are large enough that this matters,
-- so the indexes are part of the schema, not an afterthought.
-- -----------------------------------------------------------------------------

CREATE INDEX parcel_geom_gix           ON parcel            USING GIST (geom);
CREATE INDEX address_geom_gix          ON address           USING GIST (geom);
CREATE INDEX building_geom_gix         ON building          USING GIST (geom);
CREATE INDEX building_consent_geom_gix ON building_consent  USING GIST (geom);
CREATE INDEX resource_consent_geom_gix ON resource_consent  USING GIST (geom);
CREATE INDEX proposed_cycleway_geom_gix ON proposed_cycleway USING GIST (geom);
CREATE INDEX proposed_designation_geom_gix ON proposed_designation USING GIST (geom);
CREATE INDEX park_geom_gix             ON park              USING GIST (geom);
CREATE INDEX playground_geom_gix       ON playground        USING GIST (geom);
CREATE INDEX reserve_geom_gix          ON reserve           USING GIST (geom);
CREATE INDEX street_tree_geom_gix      ON street_tree       USING GIST (geom);
CREATE INDEX road_segment_geom_gix     ON road_segment      USING GIST (geom);
CREATE INDEX bus_stop_geom_gix         ON bus_stop          USING GIST (geom);
CREATE INDEX fire_hydrant_geom_gix     ON fire_hydrant      USING GIST (geom);
CREATE INDEX flood_overlay_geom_gix    ON flood_overlay     USING GIST (geom);
CREATE INDEX heritage_area_geom_gix    ON heritage_area     USING GIST (geom);
CREATE INDEX school_zone_geom_gix      ON school_zone       USING GIST (geom);
CREATE INDEX suburb_geom_gix           ON suburb            USING GIST (geom);
