-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- Business Question: Rank vehicles by total alerts and HIGH-severity alerts
--                    to prioritize safety interventions.
-- ============================================================================
SELECT
    v.vehicle_id,
    v.plate_number,
    v.model,
    COUNT(a.alert_id) AS total_alerts,
    NVL(SUM(CASE WHEN a.severity = 'HIGH' THEN 1 ELSE 0 END), 0) AS high_severity_alerts,
    RANK() OVER (
        ORDER BY NVL(SUM(CASE WHEN a.severity = 'HIGH' THEN 1 ELSE 0 END), 0) DESC,
                 COUNT(a.alert_id) DESC
    ) AS risk_rank,
    DENSE_RANK() OVER (
        ORDER BY COUNT(a.alert_id) DESC
    ) AS alert_volume_rank
FROM vehicles v
LEFT JOIN alerts a ON v.vehicle_id = a.vehicle_id
GROUP BY v.vehicle_id, v.plate_number, v.model
ORDER BY risk_rank, v.vehicle_id;