-- =============================================================================
-- 04 - Properties in a flood overlay with no recent building consent
-- =============================================================================
-- SCENARIO
-- Properties inside the High Flood Hazard Management Area are subject to
-- specific building rules meant to keep new and replacement buildings out of
-- harm's way. The building team wants to focus proactive advice and inspection
-- on flood-overlay properties that have NOT had a building consent in the last
-- five years, on the reasoning that these are the ones least likely to have had
-- their flood resilience looked at recently. This query finds them.
--
-- KEY FUNCTIONS
-- ST_Intersects(parcel, overlay) selects the parcels that fall in the flood
-- overlay. A NOT EXISTS subquery with a date test then removes any parcel that
-- has a recent consent, leaving only the ones with a gap.
-- =============================================================================

SELECT
    p.parcel_id,
    p.appellation
FROM parcel p
JOIN flood_overlay f
    -- Keep parcels that sit within the flood overlay.
    ON ST_Intersects(p.geom, f.geom)
WHERE f.overlay_name = 'High Flood Hazard Management Area'
  -- ...and among those, keep only parcels with no consent in the last 5 years.
  AND NOT EXISTS (
        SELECT 1
        FROM building_consent bc
        WHERE bc.parcel_id = p.parcel_id
          AND bc.issued_date >= (CURRENT_DATE - INTERVAL '5 years')
  )
ORDER BY p.parcel_id;

-- Expected against the sample data: parcels 2, 4 and 5.
--   Parcel 1 has a 2024 consent, so it is excluded (recent consent on file).
--   Parcel 2 has only a 2019 consent, which is older than 5 years, so it stays.
--   Parcels 4 and 5 have no consent at all, so they stay.
-- Parcel 3 is outside the flood overlay and never enters the picture.
