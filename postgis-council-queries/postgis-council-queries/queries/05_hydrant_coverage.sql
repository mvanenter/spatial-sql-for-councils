-- =============================================================================
-- 05 - Buildings with no fire hydrant within 90 m
-- =============================================================================
-- SCENARIO
-- Water supply for fire fighting depends on hydrants being close enough to the
-- buildings they protect. The three-waters asset team wants to see where that
-- coverage breaks down, so gaps can be fed into the hydrant renewal programme.
-- The threshold used here is 90 m, which stands in for a servicing standard;
-- swap in the council's actual figure as needed. The output is a list of
-- buildings that no hydrant reaches within that distance.
--
-- KEY FUNCTION
-- Same anti-join shape as the playground query, but building against hydrant.
-- NOT EXISTS with ST_DWithin(building, hydrant, 90) reads as "no hydrant lies
-- within 90 m of this building".
-- =============================================================================

SELECT
    b.building_id,
    b.use_category
FROM building b
WHERE NOT EXISTS (
    SELECT 1
    FROM fire_hydrant h
    WHERE ST_DWithin(b.geom, h.geom, 90)
)
ORDER BY b.building_id;

-- Expected against the sample data: building 2 only. Its nearest hydrant is
-- about 250 m away. Buildings 1, 3 and 4 each have a hydrant within 90 m.
--
-- NOTE ON GEOMETRY TYPE
-- ST_DWithin measures the shortest distance between the two shapes, so for a
-- building polygon it is the distance from the nearest wall, not the centroid.
-- That is what you want here: a hydrant near a corner still counts.
