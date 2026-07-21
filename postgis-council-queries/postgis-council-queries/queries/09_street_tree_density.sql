-- =============================================================================
-- 09 - Street tree count and density by suburb
-- =============================================================================
-- SCENARIO
-- The council has an urban forest target and wants to see how street trees are
-- shared across suburbs, so planting budgets can go where the canopy is
-- thinnest. This query counts the street trees in each suburb and works out a
-- density per square kilometre, which is more comparable across suburbs of
-- different sizes than a raw count. The result is a simple, sortable table the
-- team can use to rank suburbs for planting.
--
-- KEY FUNCTIONS
-- ST_Contains(suburb, tree) assigns each tree to the suburb it falls in, via a
-- spatial join. ST_Area(suburb) gives the suburb size in square metres (because
-- the data is in metric NZTM2000), which is divided down to square kilometres
-- for the density figure. A LEFT JOIN makes sure suburbs with zero trees still
-- appear, since those are often the ones the team most needs to see.
-- =============================================================================

SELECT
    s.suburb_id,
    s.suburb_name,
    COUNT(t.tree_id)                                   AS tree_count,
    ROUND((ST_Area(s.geom) / 1000000)::numeric, 3)     AS area_sq_km,
    -- Trees per square kilometre. NULLIF avoids a divide-by-zero on any
    -- zero-area geometry.
    ROUND(
        (COUNT(t.tree_id) / NULLIF(ST_Area(s.geom) / 1000000, 0))::numeric,
        1
    )                                                  AS trees_per_sq_km
FROM suburb s
LEFT JOIN street_tree t
    ON ST_Contains(s.geom, t.geom)
GROUP BY s.suburb_id, s.suburb_name, s.geom
ORDER BY trees_per_sq_km;

-- Expected against the sample data:
--   Spreydon  -> 2 trees over 0.25 sq km ->  8 trees/sq km
--   Addington -> 5 trees over 0.25 sq km -> 20 trees/sq km
-- Ordering ascending puts the thinnest canopy (Spreydon) at the top, which is
-- where planting attention would go first.
