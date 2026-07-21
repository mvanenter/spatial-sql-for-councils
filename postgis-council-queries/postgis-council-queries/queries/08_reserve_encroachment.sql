-- =============================================================================
-- 08 - Buildings encroaching onto reserve land
-- =============================================================================
-- SCENARIO
-- Reserve land is public land, and buildings are not meant to sit on it. Over
-- the years, sheds, garages and fences creep across boundaries. The property
-- team wants to find building footprints that overlap a reserve so each can be
-- checked, whether it turns out to be an unlawful encroachment, an easement, or
-- a mapping error that needs fixing. This query surfaces the candidates.
--
-- KEY FUNCTION
-- ST_Intersects(building, reserve) catches any building that shares space with
-- the reserve, including one that only partly crosses the boundary. If you
-- wanted strictly the partial cases (crossing the boundary rather than sitting
-- wholly inside), ST_Overlaps would be the tool; a note below shows how.
-- =============================================================================

SELECT
    b.building_id,
    b.use_category,
    r.reserve_name,
    -- How much of the building footprint lands on the reserve, in square metres.
    ROUND(ST_Area(ST_Intersection(b.geom, r.geom))::numeric, 1) AS overlap_sqm
FROM building b
JOIN reserve r
    ON ST_Intersects(b.geom, r.geom)
ORDER BY overlap_sqm DESC;

-- Expected against the sample data: building 3 (a shed) overlapping "Otakaro
-- Reserve". Building 4 sits entirely outside the reserve and is not returned.
--
-- VARIANT: only buildings that straddle the boundary (not those wholly inside)
--   ... JOIN reserve r ON ST_Overlaps(b.geom, r.geom)
-- ST_Overlaps is true only when the two shapes share some space AND each has
-- some space the other does not, which is exactly a boundary-crossing case.
