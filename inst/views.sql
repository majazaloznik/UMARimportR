-- ============================================================================
-- Latest data points
--
-- mat_latest_data_points        all non-daily series (interval_id <> 'D')
-- mat_latest_data_points_daily  daily series (interval_id = 'D'), refreshed
--                               CONCURRENTLY (needs the unique index)
-- latest_data_points_view /     plain copies of the two, for Power Query
-- latest_data_points_daily_view (its navigator does not list mat views)
--
-- Refresh with UMARimportR::refresh_latest_views().
-- Dependent views on mat_latest_data_points (mat_annual_yoy,
-- mat_quarterly_yoy, mat_kumulative, jf_*) mean any change to it is a
-- drop/recreate of the whole tree.
-- Split into main/daily on 2026-12-30.
-- ============================================================================

CREATE MATERIALIZED VIEW "views".mat_latest_data_points
TABLESPACE pg_default
AS WITH latest_vintages AS (
  SELECT DISTINCT ON (v.series_id) v.id AS vintage_id,
    v.series_id
  FROM platform.vintage v
    JOIN platform.series s0 ON s0.id = v.series_id
  WHERE s0.interval_id IS DISTINCT FROM 'D'
  ORDER BY v.series_id, v.published DESC
)
SELECT s.code AS series_code,
  t.code AS table_code,
  t.name AS table_name,
  src.name AS source,
  s.name_long,
  dp.period_id,
  dp.value,
  -- Extract interval (last character from series_code)
  RIGHT(s.code, 1) as interval,
  -- Year parsing
  CASE
    WHEN dp.period_id ~ '^\d{4}M\d{2}$' THEN CAST(LEFT(dp.period_id, 4) AS INTEGER)
    WHEN dp.period_id ~ '^\d{4}Q[1-4]$' THEN CAST(LEFT(dp.period_id, 4) AS INTEGER)
    WHEN dp.period_id ~ '^\d{4}$' THEN CAST(dp.period_id AS INTEGER)
    WHEN dp.period_id ~ '^\d{1,2}\.\d{1,2}\.\d{4}$' THEN CAST(RIGHT(dp.period_id, 4) AS INTEGER)
    ELSE NULL
  END as year,
  -- Month parsing
  CASE
    WHEN dp.period_id ~ '^\d{4}M\d{2}$' THEN CAST(RIGHT(dp.period_id, 2) AS INTEGER)
    WHEN dp.period_id ~ '^\d{4}Q1$' THEN 1
    WHEN dp.period_id ~ '^\d{4}Q2$' THEN 4
    WHEN dp.period_id ~ '^\d{4}Q3$' THEN 7
    WHEN dp.period_id ~ '^\d{4}Q4$' THEN 10
    WHEN dp.period_id ~ '^\d{4}$' THEN 1
    WHEN dp.period_id ~ '^\d{1,2}\.\d{1,2}\.\d{4}$' THEN 1
    ELSE NULL
  END as month,
  -- Date parsing
  CASE
    WHEN dp.period_id ~ '^\d{4}M\d{2}$' THEN
      MAKE_DATE(CAST(LEFT(dp.period_id, 4) AS INTEGER), CAST(RIGHT(dp.period_id, 2) AS INTEGER), 1)
    WHEN dp.period_id ~ '^\d{4}Q1$' THEN
      MAKE_DATE(CAST(LEFT(dp.period_id, 4) AS INTEGER), 1, 1)
    WHEN dp.period_id ~ '^\d{4}Q2$' THEN
      MAKE_DATE(CAST(LEFT(dp.period_id, 4) AS INTEGER), 4, 1)
    WHEN dp.period_id ~ '^\d{4}Q3$' THEN
      MAKE_DATE(CAST(LEFT(dp.period_id, 4) AS INTEGER), 7, 1)
    WHEN dp.period_id ~ '^\d{4}Q4$' THEN
      MAKE_DATE(CAST(LEFT(dp.period_id, 4) AS INTEGER), 10, 1)
    WHEN dp.period_id ~ '^\d{4}$' THEN
      MAKE_DATE(CAST(dp.period_id AS INTEGER), 1, 1)
    WHEN dp.period_id ~ '^\d{1,2}\.\d{1,2}\.\d{4}$' THEN
      MAKE_DATE(CAST(RIGHT(dp.period_id, 4) AS INTEGER), 1, 1)
    ELSE NULL
  END as date
FROM platform.data_points dp
  JOIN latest_vintages lv ON dp.vintage_id = lv.vintage_id
  JOIN platform.series s ON lv.series_id = s.id
  JOIN platform."table" t ON s.table_id = t.id
  JOIN platform.source src ON t.source_id = src.id
ORDER BY s.code, dp.period_id
WITH DATA;

-- View indexes:
CREATE INDEX idx_mat_latest_data_points_period ON views.mat_latest_data_points USING btree (period_id);
CREATE INDEX idx_mat_latest_data_points_series ON views.mat_latest_data_points USING btree (series_code);
CREATE INDEX idx_mat_latest_data_points_table ON views.mat_latest_data_points USING btree (table_code);
CREATE INDEX idx_mat_latest_data_points_source ON views.mat_latest_data_points USING btree (source);


-- "views".mat_latest_data_points_daily source

CREATE MATERIALIZED VIEW "views".mat_latest_data_points_daily
TABLESPACE pg_default
AS WITH latest_vintages AS (
  SELECT DISTINCT ON (v.series_id) v.id AS vintage_id,
    v.series_id
  FROM platform.vintage v
    JOIN platform.series s0 ON s0.id = v.series_id
  WHERE s0.interval_id = 'D'
  ORDER BY v.series_id, v.published DESC
)
SELECT s.code AS series_code,
  t.code AS table_code,
  t.name AS table_name,
  src.name AS source,
  s.name_long,
  dp.period_id,
  dp.value,
  s.interval_id::text AS interval,
  EXTRACT(YEAR FROM d.date)::integer AS year,
  EXTRACT(MONTH FROM d.date)::integer AS month,
  d.date
FROM platform.data_points dp
  JOIN latest_vintages lv ON dp.vintage_id = lv.vintage_id
  JOIN platform.series s ON lv.series_id = s.id
  JOIN platform."table" t ON s.table_id = t.id
  JOIN platform.source src ON t.source_id = src.id
  -- daily period_ids are ISO dates (YYYY-MM-DD)
  CROSS JOIN LATERAL (SELECT dp.period_id::date AS date) d
WITH DATA;

-- View indexes (the unique one is required for REFRESH ... CONCURRENTLY):
CREATE UNIQUE INDEX idx_mat_latest_data_points_daily_uq ON views.mat_latest_data_points_daily USING btree (series_code, period_id);
CREATE INDEX idx_mat_latest_data_points_daily_table ON views.mat_latest_data_points_daily USING btree (table_code);
CREATE INDEX idx_mat_latest_data_points_daily_date ON views.mat_latest_data_points_daily USING btree (date);







-- "views".mat_latest_series_data_table_74 source

CREATE MATERIALIZED VIEW "views".mat_latest_series_data_table_74
TABLESPACE pg_default
AS SELECT d.period_id,
split_part(split_part(s.code::text, '--'::text, 3), '-'::text, 1) AS postopek,
split_part(split_part(s.code::text, '--'::text, 4), '-'::text, 1) AS oblika,
split_part(split_part(s.code::text, '--'::text, 5), '-'::text, 1) AS skd,
d.value,
s.code AS series_code,
s.name_long
FROM platform.series s
JOIN platform.vintage v ON s.id = v.series_id
JOIN platform.data_points d ON v.id = d.vintage_id
JOIN ( SELECT vintage.series_id,
       max(vintage.published) AS max_date
       FROM platform.vintage
       GROUP BY vintage.series_id) latest ON v.series_id = latest.series_id AND v.published = latest.max_date
WHERE s.table_id = 74
ORDER BY s.code, d.period_id
WITH DATA;

-- View indexes:
  CREATE INDEX idx_mat_latest_series_data_table_74_code ON views.mat_latest_series_data_table_74 USING btree (series_code);


-- "views".mat_latest_series_data_table_80 source

CREATE MATERIALIZED VIEW "views".mat_latest_series_data_table_80
TABLESPACE pg_default
AS SELECT d.period_id,
split_part(split_part(s.code::text, '--'::text, 3), '-'::text, 1) AS postopek,
split_part(split_part(s.code::text, '--'::text, 4), '-'::text, 1) AS oblika,
split_part(split_part(s.code::text, '--'::text, 5), '-'::text, 1) AS skd,
d.value,
s.code AS series_code,
s.name_long
FROM platform.series s
JOIN platform.vintage v ON s.id = v.series_id
JOIN platform.data_points d ON v.id = d.vintage_id
JOIN ( SELECT vintage.series_id,
       max(vintage.published) AS max_date
       FROM platform.vintage
       GROUP BY vintage.series_id) latest ON v.series_id = latest.series_id AND v.published = latest.max_date
WHERE s.table_id = 80
ORDER BY s.code, d.period_id
WITH DATA;

-- View indexes:
  CREATE INDEX idx_mat_latest_series_data_table_80_code ON views.mat_latest_series_data_table_80 USING btree (series_code);

-- "views".ajpes_insolventnosti source

CREATE OR REPLACE VIEW "views".ajpes_insolventnosti
AS SELECT mat_latest_series_data_table_74.period_id,
mat_latest_series_data_table_74.postopek,
mat_latest_series_data_table_74.oblika,
mat_latest_series_data_table_74.skd,
mat_latest_series_data_table_74.value,
mat_latest_series_data_table_74.series_code,
mat_latest_series_data_table_74.name_long
FROM views.mat_latest_series_data_table_74;

-- "views".ajpes_stecaji source

CREATE OR REPLACE VIEW "views".ajpes_stecaji
AS SELECT mat_latest_series_data_table_80.period_id,
mat_latest_series_data_table_80.postopek,
mat_latest_series_data_table_80.oblika,
mat_latest_series_data_table_80.skd,
mat_latest_series_data_table_80.value,
mat_latest_series_data_table_80.series_code,
mat_latest_series_data_table_80.name_long
FROM views.mat_latest_series_data_table_80;

-- "views".latest_data_points_view source

CREATE OR REPLACE VIEW "views".latest_data_points_view
AS SELECT series_code, table_code, table_name, source, name_long, period_id,
  value, interval, year, month, date
FROM views.mat_latest_data_points;

-- "views".latest_data_points_daily_view source

CREATE OR REPLACE VIEW "views".latest_data_points_daily_view
AS SELECT series_code, table_code, table_name, source, name_long, period_id,
  value, interval, year, month, date
FROM views.mat_latest_data_points_daily;

-- "views".mat_annual_yoy source

CREATE MATERIALIZED VIEW "views".mat_annual_yoy
TABLESPACE pg_default
AS WITH annual_data AS (
         SELECT ldp.series_code,
            ldp.table_code,
            ldp.name_long,
            ldp.period_id,
            ldp.value AS annual_value,
            ldp.year,
            ldp.date,
            split_part(ldp.series_code::text, '--'::text, 3) AS konto
           FROM views.mat_latest_data_points ldp
          WHERE ldp.year IS NOT NULL AND ldp."interval" = 'A'::text AND (ldp.table_code::text = ANY (ARRAY['ZPIZ'::character varying::text, 'ZZZS'::character varying::text, 'OB'::character varying::text, 'KBJF'::character varying::text, 'DP'::character varying::text]))
        ), with_yoy_calculations AS (
         SELECT ad.series_code,
            ad.table_code,
            ad.name_long,
            ad.period_id,
            ad.annual_value,
            ad.year,
            ad.date,
            ad.konto,
            jkl.group_code,
            lag(ad.annual_value, 1) OVER (PARTITION BY ad.series_code ORDER BY ad.year) AS prev_year_value
           FROM annual_data ad
             LEFT JOIN views."JF_konto_lookup" jkl ON ad.konto = jkl.konto
        ), final_calculations AS (
         SELECT wyc.series_code,
            wyc.table_code,
            wyc.name_long,
            wyc.period_id,
            wyc.annual_value,
            wyc.year,
            wyc.date,
            wyc.konto,
            wyc.group_code,
            wyc.prev_year_value,
            wyc.annual_value - wyc.prev_year_value AS yoy_change,
            (wyc.annual_value / NULLIF(wyc.prev_year_value, 0::numeric) - 1::numeric) * 100::numeric AS yoy_pct_change
           FROM with_yoy_calculations wyc
        ), group_totals AS (
         SELECT final_calculations.table_code,
            final_calculations.year,
            final_calculations.konto AS group_code,
            final_calculations.prev_year_value AS group_prev_year_value
           FROM final_calculations
          WHERE final_calculations.konto = ANY (ARRAY['4'::text, '7'::text])
        )
 SELECT fc.series_code,
    fc.table_code,
    fc.konto,
    fc.group_code,
    fc.name_long,
    fc.period_id,
    fc.date,
    fc.year,
    fc.annual_value,
    fc.prev_year_value,
    fc.yoy_change,
    fc.yoy_pct_change,
        CASE
            WHEN fc.group_code IS NOT NULL THEN fc.yoy_pct_change * (fc.prev_year_value / NULLIF(gt.group_prev_year_value, 0::numeric))
            ELSE NULL::numeric
        END AS contribution
   FROM final_calculations fc
     LEFT JOIN group_totals gt ON fc.table_code::text = gt.table_code::text AND fc.year = gt.year AND fc.group_code = gt.group_code
  ORDER BY fc.series_code, fc.year
WITH DATA;


-- "views".mat_quarterly_yoy source

CREATE MATERIALIZED VIEW "views".mat_quarterly_yoy
TABLESPACE pg_default
AS WITH quarterly_aggregated AS (
         SELECT ldp.series_code,
            ldp.table_code,
            ldp.name_long,
            ldp.year,
                CASE
                    WHEN ldp.month = ANY (ARRAY[1, 2, 3]) THEN 1
                    WHEN ldp.month = ANY (ARRAY[4, 5, 6]) THEN 2
                    WHEN ldp.month = ANY (ARRAY[7, 8, 9]) THEN 3
                    WHEN ldp.month = ANY (ARRAY[10, 11, 12]) THEN 4
                    ELSE NULL::integer
                END AS quarter,
            split_part(ldp.series_code::text, '--'::text, 3) AS konto,
            sum(ldp.value) AS quarterly_value,
            count(*) AS month_count
           FROM views.mat_latest_data_points ldp
          WHERE ldp.year IS NOT NULL AND ldp."interval" = 'M'::text AND (ldp.table_code::text = ANY (ARRAY['ZPIZ'::character varying::text, 'ZZZS'::character varying::text, 'OB'::character varying::text, 'KBJF'::character varying::text, 'DP'::character varying::text])) AND NOT (ldp.year::numeric = EXTRACT(year FROM CURRENT_DATE) AND
                CASE
                    WHEN ldp.month = ANY (ARRAY[1, 2, 3]) THEN 1
                    WHEN ldp.month = ANY (ARRAY[4, 5, 6]) THEN 2
                    WHEN ldp.month = ANY (ARRAY[7, 8, 9]) THEN 3
                    WHEN ldp.month = ANY (ARRAY[10, 11, 12]) THEN 4
                    ELSE NULL::integer
                END::numeric >= EXTRACT(quarter FROM CURRENT_DATE))
          GROUP BY ldp.series_code, ldp.table_code, ldp.name_long, ldp.year, (
                CASE
                    WHEN ldp.month = ANY (ARRAY[1, 2, 3]) THEN 1
                    WHEN ldp.month = ANY (ARRAY[4, 5, 6]) THEN 2
                    WHEN ldp.month = ANY (ARRAY[7, 8, 9]) THEN 3
                    WHEN ldp.month = ANY (ARRAY[10, 11, 12]) THEN 4
                    ELSE NULL::integer
                END), (split_part(ldp.series_code::text, '--'::text, 3))
         HAVING count(*) = 3
        ), quarterly_with_metadata AS (
         SELECT qa.series_code,
            qa.table_code,
            qa.name_long,
            qa.year,
            qa.quarter,
            qa.konto,
            qa.quarterly_value,
            qa.month_count,
            (qa.year::text || 'Q'::text) || qa.quarter::text AS period_id,
            make_date(qa.year, (qa.quarter - 1) * 3 + 1, 1) AS date
           FROM quarterly_aggregated qa
        ), with_yoy_calculations AS (
         SELECT qwm.series_code,
            qwm.table_code,
            qwm.name_long,
            qwm.year,
            qwm.quarter,
            qwm.konto,
            qwm.quarterly_value,
            qwm.month_count,
            qwm.period_id,
            qwm.date,
            jkl.group_code,
            lag(qwm.quarterly_value, 1) OVER (PARTITION BY qwm.series_code, qwm.quarter ORDER BY qwm.year) AS prev_year_value
           FROM quarterly_with_metadata qwm
             LEFT JOIN views."JF_konto_lookup" jkl ON qwm.konto = jkl.konto
        ), final_calculations AS (
         SELECT wyc.series_code,
            wyc.table_code,
            wyc.name_long,
            wyc.year,
            wyc.quarter,
            wyc.konto,
            wyc.quarterly_value,
            wyc.month_count,
            wyc.period_id,
            wyc.date,
            wyc.group_code,
            wyc.prev_year_value,
            wyc.quarterly_value - wyc.prev_year_value AS yoy_change,
            (wyc.quarterly_value / NULLIF(wyc.prev_year_value, 0::numeric) - 1::numeric) * 100::numeric AS yoy_pct_change
           FROM with_yoy_calculations wyc
        ), group_totals AS (
         SELECT final_calculations.table_code,
            final_calculations.year,
            final_calculations.quarter,
            final_calculations.konto AS group_code,
            final_calculations.prev_year_value AS group_prev_year_value
           FROM final_calculations
          WHERE final_calculations.konto = ANY (ARRAY['4'::text, '7'::text])
        )
 SELECT fc.series_code,
    fc.table_code,
    fc.konto,
    fc.group_code,
    fc.name_long,
    fc.period_id,
    fc.date,
    fc.year,
    fc.quarter,
    fc.quarterly_value,
    fc.prev_year_value,
    fc.yoy_change,
    fc.yoy_pct_change,
        CASE
            WHEN fc.group_code IS NOT NULL THEN fc.yoy_pct_change * (fc.prev_year_value / NULLIF(gt.group_prev_year_value, 0::numeric))
            ELSE NULL::numeric
        END AS contribution
   FROM final_calculations fc
     LEFT JOIN group_totals gt ON fc.table_code::text = gt.table_code::text AND fc.year = gt.year AND fc.quarter = gt.quarter AND fc.group_code = gt.group_code
  ORDER BY fc.series_code, fc.year, fc.quarter
WITH DATA;

-- View indexes:
CREATE INDEX idx_mat_quarterly_yoy_konto ON views.mat_quarterly_yoy USING btree (konto);
CREATE INDEX idx_mat_quarterly_yoy_series_year_quarter ON views.mat_quarterly_yoy USING btree (series_code, year, quarter);
CREATE INDEX idx_mat_quarterly_yoy_table_code ON views.mat_quarterly_yoy USING btree (table_code);

-- "views".mat_kumulative source

CREATE MATERIALIZED VIEW "views".mat_kumulative
TABLESPACE pg_default
AS WITH parsed_periods AS (
         SELECT ldp.series_code,
            ldp.table_code,
            ldp.name_long,
            ldp.period_id,
            ldp.value,
            ldp.year,
            ldp.month,
            ldp.date,
            split_part(ldp.series_code::text, '--'::text, 3) AS konto
           FROM views.mat_latest_data_points ldp
          WHERE ldp.year IS NOT NULL AND ldp."interval" = 'M'::text AND (ldp.table_code::text = ANY (ARRAY['ZPIZ'::character varying::text, 'ZZZS'::character varying::text, 'OB'::character varying::text, 'KBJF'::character varying::text, 'DP'::character varying::text]))
        ), cumulative_data AS (
         SELECT pp.series_code,
            pp.table_code,
            pp.name_long,
            pp.period_id,
            pp.value,
            pp.year,
            pp.month,
            pp.date,
            pp.konto,
            jkl.group_code,
            sum(pp.value) OVER (PARTITION BY pp.series_code, pp.year ORDER BY pp.month ROWS UNBOUNDED PRECEDING) AS cumulative_value
           FROM parsed_periods pp
             LEFT JOIN views."JF_konto_lookup" jkl ON pp.konto = jkl.konto
        ), with_lag_calculations AS (
         SELECT c.series_code,
            c.table_code,
            c.name_long,
            c.period_id,
            c.value,
            c.year,
            c.month,
            c.date,
            c.konto,
            c.group_code,
            c.cumulative_value,
            lag(c.cumulative_value, 1) OVER (PARTITION BY c.series_code, c.month ORDER BY c.year) AS prev_year_cumulative
           FROM cumulative_data c
        ), with_yoy_calculations AS (
         SELECT wlc.series_code,
            wlc.table_code,
            wlc.name_long,
            wlc.period_id,
            wlc.value,
            wlc.year,
            wlc.month,
            wlc.date,
            wlc.konto,
            wlc.group_code,
            wlc.cumulative_value,
            wlc.prev_year_cumulative,
            wlc.cumulative_value - wlc.prev_year_cumulative AS yoy_change,
            round((wlc.cumulative_value / NULLIF(wlc.prev_year_cumulative, 0::numeric) - 1::numeric) * 100::numeric, 2) AS yoy_pct_change
           FROM with_lag_calculations wlc
        ), group_totals AS (
         SELECT with_yoy_calculations.table_code,
            with_yoy_calculations.year,
            with_yoy_calculations.month,
            with_yoy_calculations.konto AS group_code,
            with_yoy_calculations.prev_year_cumulative AS group_prev_cumulative
           FROM with_yoy_calculations
          WHERE with_yoy_calculations.konto = ANY (ARRAY['4'::text, '7'::text])
        ), current_max_period AS (
         SELECT parsed_periods.series_code,
            max(parsed_periods.month) AS max_month
           FROM parsed_periods
          WHERE parsed_periods.year = (( SELECT max(parsed_periods_1.year) AS max
                   FROM parsed_periods parsed_periods_1))
          GROUP BY parsed_periods.series_code
        )
 SELECT wyc.series_code,
    wyc.table_code,
    wyc.konto,
    wyc.group_code,
    wyc.name_long,
    wyc.period_id,
    wyc.date,
    wyc.year,
    wyc.month,
    wyc.value AS monthly_value,
    wyc.cumulative_value,
    wyc.prev_year_cumulative,
    wyc.yoy_change,
    wyc.yoy_pct_change,
        CASE
            WHEN wyc.group_code IS NOT NULL THEN round(wyc.yoy_pct_change * (wyc.prev_year_cumulative / NULLIF(gt.group_prev_cumulative, 0::numeric)), 2)
            ELSE NULL::numeric
        END AS contribution,
    wyc.month = max(wyc.month) OVER () AS max_month
   FROM with_yoy_calculations wyc
     LEFT JOIN group_totals gt ON wyc.table_code::text = gt.table_code::text AND wyc.year = gt.year AND wyc.month = gt.month AND wyc.group_code = gt.group_code
     JOIN current_max_period cmp ON wyc.series_code::text = cmp.series_code::text
  WHERE wyc.month <= cmp.max_month
  ORDER BY wyc.series_code, wyc.year, wyc.month
WITH DATA;

-- View indexes:
CREATE INDEX idx_mat_kumulative_date ON views.mat_kumulative USING btree (date);
CREATE INDEX idx_mat_kumulative_group_code ON views.mat_kumulative USING btree (group_code) WHERE (group_code IS NOT NULL);
CREATE INDEX idx_mat_kumulative_konto ON views.mat_kumulative USING btree (konto);
CREATE INDEX idx_mat_kumulative_series_year_month ON views.mat_kumulative USING btree (series_code, year, month);
CREATE INDEX idx_mat_kumulative_table_code ON views.mat_kumulative USING btree (table_code);

-- "views".jf_full source

CREATE OR REPLACE VIEW "views".jf_full
AS SELECT mat_latest_data_points.series_code,
    mat_latest_data_points.table_code,
    mat_latest_data_points.name_long,
    mat_latest_data_points.period_id,
    mat_latest_data_points.value,
    mat_latest_data_points."interval",
    mat_latest_data_points.year,
    mat_latest_data_points.month,
    mat_latest_data_points.date,
        CASE
            WHEN array_length(string_to_array(mat_latest_data_points.series_code::text, '--'::text), 1) >= 2 THEN (string_to_array(mat_latest_data_points.series_code::text, '--'::text))[array_length(string_to_array(mat_latest_data_points.series_code::text, '--'::text), 1) - 1]
            ELSE NULL::text
        END AS konto,
        CASE
            WHEN array_length(string_to_array(mat_latest_data_points.series_code::text, '--'::text), 1) >= 2 THEN
            CASE
                WHEN "left"((string_to_array(mat_latest_data_points.series_code::text, '--'::text))[array_length(string_to_array(mat_latest_data_points.series_code::text, '--'::text), 1) - 1], 1) = '9'::text THEN 9
                ELSE char_length((string_to_array(mat_latest_data_points.series_code::text, '--'::text))[array_length(string_to_array(mat_latest_data_points.series_code::text, '--'::text), 1) - 1])
            END
            ELSE NULL::integer
        END AS konto_level
   FROM views.mat_latest_data_points
  WHERE mat_latest_data_points.table_code::text = ANY (ARRAY['KBJF'::character varying::text, 'DP'::character varying::text, 'OB'::character varying::text, 'ZPIZ'::character varying::text, 'ZZZS'::character varying::text])
  ORDER BY mat_latest_data_points.series_code, mat_latest_data_points.period_id;

-- "views".jf_letni source

CREATE OR REPLACE VIEW "views".jf_letni
AS SELECT mat_annual_yoy.series_code,
    mat_annual_yoy.table_code,
    mat_annual_yoy.konto,
    mat_annual_yoy.group_code,
    mat_annual_yoy.name_long,
    mat_annual_yoy.period_id,
    mat_annual_yoy.date,
    mat_annual_yoy.year,
    mat_annual_yoy.annual_value,
    mat_annual_yoy.prev_year_value,
    mat_annual_yoy.yoy_change,
    mat_annual_yoy.yoy_pct_change,
    mat_annual_yoy.contribution
   FROM views.mat_annual_yoy;


   -- "views".jf_cetrtletni source

CREATE OR REPLACE VIEW "views".jf_cetrtletni
AS SELECT mat_quarterly_yoy.series_code,
    mat_quarterly_yoy.table_code,
    mat_quarterly_yoy.konto,
    mat_quarterly_yoy.group_code,
    mat_quarterly_yoy.name_long,
    mat_quarterly_yoy.period_id,
    mat_quarterly_yoy.date,
    mat_quarterly_yoy.year,
    mat_quarterly_yoy.quarter,
    mat_quarterly_yoy.quarterly_value,
    mat_quarterly_yoy.prev_year_value,
    mat_quarterly_yoy.yoy_change,
    mat_quarterly_yoy.yoy_pct_change,
    mat_quarterly_yoy.contribution
   FROM views.mat_quarterly_yoy;


-- "views".jf_kumulative source

CREATE OR REPLACE VIEW "views".jf_kumulative
AS SELECT mat_kumulative.series_code,
    mat_kumulative.table_code,
    mat_kumulative.konto,
    mat_kumulative.group_code,
    mat_kumulative.name_long,
    mat_kumulative.period_id,
    mat_kumulative.date,
    mat_kumulative.year,
    mat_kumulative.month,
    mat_kumulative.monthly_value,
    mat_kumulative.cumulative_value,
    mat_kumulative.prev_year_cumulative,
    mat_kumulative.yoy_change,
    mat_kumulative.yoy_pct_change,
    mat_kumulative.contribution,
    mat_kumulative.max_month
   FROM views.mat_kumulative;
