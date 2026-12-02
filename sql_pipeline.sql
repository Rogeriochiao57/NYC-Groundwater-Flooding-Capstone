-- 1. Drop the old table if it exists
DROP TABLE IF EXISTS final_sensor_stats_verified;

-- 2. Create the final table with strict dry-day classification
CREATE TABLE final_sensor_stats_verified AS
WITH joined_data AS (
    SELECT 
        s.sensor_id,
        s.borough,
        s.water_table_depth_ft,
        s.latitude,
        s.longitude,
        f.event_start::date AS event_date,
        p.prcp
    FROM flood_events f
    INNER JOIN sensors s ON f.sensor_id = s.sensor_id
    LEFT JOIN precipitation p ON f.event_start::date = p.date
    WHERE s.water_table_depth_ft IS NOT NULL
),
classified AS (
    SELECT 
        *,
        -- STRICT CLASSIFICATION: 
        -- 1 = Confirmed Dry (0.0 mm)
        -- 0 = Confirmed Wet (> 0.0 mm)
        -- NULL = Missing Data (We do NOT assume this is dry)
        CASE 
            WHEN prcp = 0.0 THEN 1 
            WHEN prcp > 0.0 THEN 0
            ELSE NULL 
        END AS is_dry_strict
    FROM joined_data
)
SELECT 
    sensor_id,
    borough,
    water_table_depth_ft,
    latitude,
    longitude,
    COUNT(*) AS total_floods,
    
    -- Count only the strict dry days
    COUNT(is_dry_strict) AS valid_rainfall_records,
    SUM(is_dry_strict) AS confirmed_dry_floods,
    
    -- Calculate ratio only using valid records (ignoring NULLs)
    ROUND(SUM(is_dry_strict)::numeric / NULLIF(COUNT(is_dry_strict), 0), 4) AS strict_dry_ratio,
    
    CASE 
        WHEN water_table_depth_ft < 10 THEN '1_Shallow'
        WHEN water_table_depth_ft < 20 THEN '2_Medium'
        ELSE '3_Deep'
    END AS zone
FROM classified
GROUP BY 
    sensor_id, borough, water_table_depth_ft, latitude, longitude
HAVING COUNT(*) >= 5
ORDER BY water_table_depth_ft;

-- 3. Export the new verified table to CSV
COPY final_sensor_stats_verified 
TO 'C:/nyc_data/tableau_sensor_stats_verified.csv' 
WITH CSV HEADER;

-- 4. Run the summary query to see the new verified ratios
SELECT 
    zone, 
    COUNT(*) AS sensor_count,
    SUM(total_floods) AS total_floods,
    SUM(confirmed_dry_floods) AS confirmed_dry_floods,
    -- The new ratio, which excludes missing data from the denominator
    ROUND(SUM(confirmed_dry_floods)::numeric / SUM(valid_rainfall_records), 4) AS verified_zone_dry_ratio
FROM final_sensor_stats_verified
GROUP BY zone
ORDER BY zone;