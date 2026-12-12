-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- Business Question: Track cumulative maintenance cost per vehicle over time
--                    to identify aging vehicles exceeding replacement value.
-- ============================================================================
SELECT
    m.ticket_id,
    m.vehicle_id,
    v.plate_number,
    m.issue_type,
    m.created_at,
    m.estimated_cost,
    SUM(m.estimated_cost) OVER (
        PARTITION BY m.vehicle_id
        ORDER BY m.created_at, m.ticket_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_vehicle_cost,
    SUM(m.estimated_cost) OVER () AS total_fleet_maint_cost
FROM maintenance_tickets m
JOIN vehicles v ON m.vehicle_id = v.vehicle_id
ORDER BY m.vehicle_id, m.created_at;