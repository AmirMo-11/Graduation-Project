-- ================================

-- analysis

-- ================================

-- ================================

-- 1. Is greater social media use associated with lower academic engagement?

-- ================================

WITH UsageGroups AS (
    SELECT
        CASE
            WHEN social_media_hours < 2 THEN '1. Under 2 hours'
            WHEN social_media_hours < 4 THEN '2. 2 to under 4 hours'
            WHEN social_media_hours < 6 THEN '3. 4 to under 6 hours'
            ELSE '4. 6 hours or more'
        END AS social_media_group,

        study_hours_per_week,
        class_attendance_rate,
        attention_span_minutes

    FROM dbo.FactStudentBehavior
    WHERE social_media_hours IS NOT NULL
)

SELECT
    social_media_group,
    COUNT_BIG(*) AS students,

    CAST(AVG(study_hours_per_week) AS decimal(10,2))
        AS average_weekly_study_hours,

    CAST(AVG(class_attendance_rate) AS decimal(10,2))
        AS average_attendance_percent,

    CAST(AVG(attention_span_minutes) AS decimal(10,2))
        AS average_attention_minutes

FROM UsageGroups
GROUP BY social_media_group
ORDER BY social_media_group;

-- ================================

-- 2. How does late-night usage relate to sleep and wellbeing?

-- ================================

SELECT
    ln.late_night_usage,
    COUNT_BIG(*) AS students,

    CAST(AVG(f.sleep_hours) AS decimal(10,2))
        AS average_sleep_hours,

    CAST(AVG(f.stress_level) AS decimal(10,2))
        AS average_stress_score,

    CAST(AVG(f.wellbeing_index) AS decimal(10,2))
        AS average_wellbeing_index

FROM dbo.FactStudentBehavior AS f

INNER JOIN dbo.DimLateNight AS ln
    ON f.late_night_key = ln.late_night_key

GROUP BY ln.late_night_usage
ORDER BY MIN(ln.late_night_score);

-- ================================

-- 3. Does digital access differ by development level and urban/rural location?

-- ================================

SELECT
    c.development_level,
    d.urban_rural,

    COUNT_BIG(*) AS students,
    COUNT(DISTINCT f.country_key) AS countries_represented,

    CAST(AVG(f.internet_access_hours) AS decimal(10,2))
        AS average_internet_access_hours,

    CAST(AVG(f.online_learning_hours) AS decimal(10,2))
        AS average_online_learning_hours,

    CAST(
        100.0 * SUM(
            CASE
                WHEN dv.device_access = N'Shared Device' THEN 1
                ELSE 0
            END
        ) / COUNT_BIG(*)
        AS decimal(6,2)
    ) AS shared_device_percent

FROM dbo.FactStudentBehavior AS f

INNER JOIN dbo.CountryContext AS c
    ON f.country_key = c.country_key

INNER JOIN dbo.DimDemographics AS d
    ON f.demographics_key = d.demographics_key

INNER JOIN dbo.DimDevice AS dv
    ON f.device_key = dv.device_key

GROUP BY c.development_level, d.urban_rural
ORDER BY c.development_level, d.urban_rural;

-- ================================

-- 4. Is greater advertising exposure associated with higher digital spending?

-- ================================

WITH AdvertisingGroups AS (
    SELECT
        CASE
            WHEN ads_viewed_per_day < 50
                THEN '1. Under 50 ads'
            WHEN ads_viewed_per_day < 100
                THEN '2. 50 to under 100 ads'
            WHEN ads_viewed_per_day < 150
                THEN '3. 100 to under 150 ads'
            ELSE '4. 150 ads or more'
        END AS advertising_group,

        ads_clicked_per_week,
        digital_spending_per_month,
        impulse_purchase_score

    FROM dbo.FactStudentBehavior
    WHERE ads_viewed_per_day IS NOT NULL
)

SELECT
    advertising_group,
    COUNT_BIG(*) AS students,

    CAST(AVG(ads_clicked_per_week) AS decimal(10,2))
        AS average_weekly_ad_clicks,

    CAST(AVG(digital_spending_per_month) AS decimal(10,2))
        AS average_monthly_spending,

    CAST(AVG(impulse_purchase_score) AS decimal(10,2))
        AS average_impulse_purchase_score

FROM AdvertisingGroups
GROUP BY advertising_group
ORDER BY advertising_group;