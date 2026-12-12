-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- Business Question: Retrieve the latest telemetry reading per vehicle for
--                    real-time fleet status monitoring.
-- ============================================================================
WITH ranked_logs AS (
    SELECT
        t.vehicle_id,
        v.plate_number,
        v.status,
        t.log_timestamp,
        t.speed_kmh,
        t.engine_temp,
        t.odometer_reading,
        ROW_NUMBER() OVER (
            PARTITION BY t.vehicle_id ORDER BY t.log_timestamp DESC, t.log_id DESC
        ) AS rn
    FROM telemetry_logs t
    JOIN vehicles v ON t.vehicle_id = v.vehicle_id
)
SELECT
    vehicle_id,
    plate_number,
    status,
    log_timestamp AS last_seen,
    speed_kmh,
    engine_temp,
    odometer_reading
FROM ranked_logs
WHERE rn = 1
ORDER BY vehicle_id;