-- =============================================================================
-- 10 - Parcels affected by a proposed road designation corridor
-- =============================================================================
-- SCENARIO
-- A future road widening is being safeguarded as a designation, drawn as a
-- centreline. Planners need to know which properties fall inside the working
-- corridor around that line, because those owners have to be identified for
-- notification and potential land acquisition. The corridor is the centreline
-- plus a 20 m allowance either side. This query builds that corridor and
-- returns the parcels it touches.
--
-- KEY FUNCTIONS
-- ST_Buffer(line, 20) grows the centreline into a 20 m-wide corridor polygon
-- (metres, because of NZTM2000). ST_Intersects then finds the parcels that fall
-- within it. This is the classic "buffer then intersect" pattern, and it is
-- worth showing explicitly even though ST_DWithin(parcel, line, 20) would give
-- the same set of parcels here: the buffer approach also hands you the corridor
-- geometry itself, which planners often want to map or hand on.
-- =============================================================================

WITH corridor AS (
    SELECT
        designation_id,
        purpose,
        ST_Buffer(geom, 20) AS geom      -- 20 m either side of the centreline
    FROM proposed_designation
)
SELECT
    p.parcel_id,
    p.appellation,
    d.purpose
FROM parcel p
JOIN corridor d
    ON ST_Intersects(p.geom, d.geom)
ORDER BY p.parcel_id;

-- Expected against the sample data: parcels 3 and 6, which sit against the
-- designation centreline at easting 1,570,380. The other parcels are more than
-- 20 m away.
