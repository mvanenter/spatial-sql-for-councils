-- =============================================================================
-- 07 - Open resource consents inside a heritage area
-- =============================================================================
-- SCENARIO
-- Work on a property inside a heritage area usually needs extra scrutiny, and
-- often a referral to a heritage advisor. The consents planners want a quick,
-- reliable way to catch any live application that lands inside a heritage area
-- so it does not slip through on the standard track. This query returns the
-- open consents that need that second look.
--
-- KEY FUNCTION
-- ST_Intersects(consent_point, heritage_polygon) is true when the consent's
-- location falls inside (or on the edge of) the heritage area. For a point in
-- a polygon, ST_Intersects and ST_Within give the same answer; ST_Intersects
-- is used here because it is index-assisted and reads naturally.
-- =============================================================================

SELECT
    rc.consent_id,
    rc.activity,
    rc.status,
    ha.heritage_name
FROM resource_consent rc
JOIN heritage_area ha
    ON ST_Intersects(rc.geom, ha.geom)
-- Only chase consents that are still in progress.
WHERE rc.status IN ('Lodged', 'Under assessment')
ORDER BY rc.consent_id;

-- Expected against the sample data: consent RMA/2026/88 ("Alterations to
-- villa") inside the Cranmer Square Heritage Area. RMA/2026/91 is outside the
-- area and is not returned.
