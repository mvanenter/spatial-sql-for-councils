-- =============================================================================
-- 06 - Residential addresses more than 400 m from the nearest bus stop
-- =============================================================================
-- SCENARIO
-- A public transport review is looking at which neighbourhoods are underserved.
-- A widely used accessibility measure is whether homes sit within a 400 m
-- straight-line catchment of a bus stop, roughly a five-minute walk. This query
-- flags residential addresses that fall outside every stop's 400 m catchment,
-- which points the review at the streets worth investigating for a new stop or
-- route change.
--
-- A caveat worth stating to any reviewer: 400 m as the crow flies is a proxy.
-- The real walking distance along the footpath network is longer, so this is a
-- first-pass screen, not the final word. Being upfront about that is part of
-- doing the analysis honestly.
--
-- KEY FUNCTION
-- ST_DWithin(address, stop, 400) inside a NOT EXISTS: keep addresses where no
-- stop is within 400 m.
-- =============================================================================

SELECT
    a.address_id,
    a.full_address
FROM address a
WHERE a.is_residential
  AND NOT EXISTS (
        SELECT 1
        FROM bus_stop s
        WHERE ST_DWithin(a.geom, s.geom, 400)
  )
ORDER BY a.address_id;

-- Expected against the sample data: address 2 ("48 Rata Road"), whose nearest
-- stop is about 450 m away. Address 1 has a stop about 70 m away.
