-- =============================================================================
-- 02 - Parks with no playground within walking distance
-- =============================================================================
-- SCENARIO
-- The parks team is putting together a case for the next round of playground
-- funding. Rather than spread money evenly, they want to target parks that are
-- currently a walk away from any play equipment, so the spend actually closes a
-- gap. "Walking distance" is set at 800 m, a common planning rule of thumb for
-- a roughly ten-minute walk. The output is a shortlist of parks that have no
-- playground within that distance, which becomes the evidence in the funding
-- bid.
--
-- KEY FUNCTION
-- This is an anti-join: we want parks for which no nearby playground exists.
-- NOT EXISTS with ST_DWithin(park, playground, 800) reads as "there is no
-- playground within 800 m of this park", which is exactly the policy question.
-- =============================================================================

SELECT
    pk.park_id,
    pk.park_name
FROM park pk
WHERE NOT EXISTS (
    SELECT 1
    FROM playground pg
    -- True if any playground is within 800 m of the park. NOT EXISTS keeps
    -- only the parks where this finds nothing.
    WHERE ST_DWithin(pk.geom, pg.geom, 800)
)
ORDER BY pk.park_name;

-- Expected against the sample data: "Kahikatea Reserve", whose nearest
-- playground is about 880 m away. "Riverside Green" is excluded because it has
-- a playground inside it.
