-- =============================================================================
-- 03 - Roads overdue for resurfacing that pass through a school zone
-- =============================================================================
-- SCENARIO
-- The roading maintenance budget never covers every overdue road in a given
-- year, so the team has to prioritise. One sensible tiebreaker is safety around
-- children: an overdue road that runs through a school zone should jump the
-- queue over one that does not. This query combines an attribute condition (due
-- for resurfacing) with a spatial condition (intersects a school zone) to
-- produce that priority list.
--
-- "Overdue" here means last resurfaced more than 15 years ago. Adjust the
-- interval to match the council's actual resurfacing cycle.
--
-- KEY FUNCTION
-- ST_Intersects(road, zone) is true when the road line and the zone polygon
-- share any space at all, which is what "passes through" means for a line and
-- an area.
-- =============================================================================

SELECT DISTINCT
    r.road_id,
    r.road_name,
    r.last_resurfaced,
    z.school_name
FROM road_segment r
JOIN school_zone z
    -- Spatial half of the test: the road actually touches the school zone.
    ON ST_Intersects(r.geom, z.geom)
-- Attribute half of the test: the road is genuinely overdue.
WHERE r.last_resurfaced < (CURRENT_DATE - INTERVAL '15 years')
ORDER BY r.last_resurfaced;

-- Expected against the sample data: "Kowhai Street" only. "Rata Road" also
-- crosses a school zone but was resurfaced in 2023, so it is not overdue.
-- "Totara Lane" is overdue but crosses no school zone.
--
-- DISTINCT guards against a road appearing twice if it happened to clip two
-- overlapping zones.
