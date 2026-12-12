-- ============================================================================
-- Name: Assouman | Student ID: 27191 | Group: [GROUP] | Project: TelematicsGuard
-- Business Question: Compare each telemetry reading with the previous reading
--                    for the same vehicle to detect sudden speed/temp spikes.
-- ============================================================================
SELECT
    t.vehicle_id,
    v.plate_number,
    t.log_timestamp,
    t.speed_kmh,
    LAG(t.speed_kmh) OVER (
        PARTITION BY t.vehicle_id ORDER BY t.log_timestamp
    ) AS prev_speed_kmh,
    t.speed_kmh - LAG(t.speed_kmh) OVER (
        PARTITION BY t.vehicle_id ORDER BY t.log_timestamp
    ) AS speed_delta,
    t.engine_temp,
    LAG(t.engine_temp) OVER (
        PARTITION BY t.vehicle_id ORDER BY t.log_timestamp
    ) AS prev_engine_temp,
    t.engine_temp - LAG(t.engine_temp) OVER (
        PARTITION BY t.vehicle_id ORDER BY t.log_timestamp
    ) AS temp_delta
FROM telemetry_logs t
JOIN vehicles v ON t.vehicle_id = v.vehicle_id
ORDER BY t.vehicle_id, t.log_timestamp;