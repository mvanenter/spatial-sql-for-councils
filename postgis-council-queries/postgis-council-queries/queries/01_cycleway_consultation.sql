-- =============================================================================
-- 01 - Properties within 100 m of a proposed cycleway
-- =============================================================================
-- SCENARIO
-- The transport team is consulting on a new cycleway. Under the council's own
-- engagement policy, every property within 100 m of the route has to be sent a
-- consultation letter. The team needs the mailing list, and they need it to be
-- defensible: if a resident later complains they were not notified, the council
-- has to show exactly how "nearby" was defined. "Within 100 m of the route" is
-- that definition, and this query is the record of it.
--
-- KEY FUNCTION
-- ST_DWithin(a, b, 100) is true when a and b are within 100 m of each other. It
-- is the right tool here (rather than ST_Distance(...) <= 100) because it uses
-- the GiST spatial index, so it stays fast as the parcel table grows. Distances
-- are in metres because the data is in NZTM2000 (EPSG:2193).
-- =============================================================================

SELECT
    p.parcel_id,
    p.appellation,
    -- Report the actual distance so staff can sanity-check edge cases.
    ROUND(ST_Distance(p.geom, c.geom)::numeric, 1) AS metres_from_route
FROM parcel p
JOIN proposed_cycleway c
    -- The core test: parcel edge within 100 m of the cycleway centreline.
    ON ST_DWithin(p.geom, c.geom, 100)
WHERE c.route_name = 'Proposed Opawaho River Link'
ORDER BY metres_from_route;

-- Expected against the sample data: parcels 1, 2 and 3 (about 40 m off the
-- route). Parcels 4 and 5 sit ~230 m away and are correctly left out.
