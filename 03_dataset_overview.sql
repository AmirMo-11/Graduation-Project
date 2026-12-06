USE StudentDigitalBehavior;
GO

-- =====================================
-- Describe the dataset size
-- =====================================

SELECT
    COUNT_BIG(*) AS total_students,
    COUNT(DISTINCT country_key) AS countries_represented
FROM dbo.FactStudentBehavior;

-- =====================================
-- 2. Describe the categorical columns
-- =====================================

SELECT
    v.column_name,
    v.category,
    COUNT_BIG(*) AS number_of_students,

    CAST(
        100.0 * COUNT_BIG(*)
        / SUM(COUNT_BIG(*)) OVER (
            PARTITION BY v.column_name
        )
        AS decimal(6,2)
    ) AS percentage

FROM dbo.FactStudentBehavior AS f

INNER JOIN dbo.CountryContext AS c
    ON f.country_key = c.country_key

INNER JOIN dbo.DimDemographics AS d
    ON f.demographics_key = d.demographics_key

INNER JOIN dbo.DimEducation AS e
    ON f.education_key = e.education_key

INNER JOIN dbo.DimDevice AS dv
    ON f.device_key = dv.device_key

INNER JOIN dbo.DimLateNight AS ln
    ON f.late_night_key = ln.late_night_key

INNER JOIN dbo.DimBrainRotLevel AS br
    ON f.brain_rot_level_key = br.brain_rot_level_key

INNER JOIN dbo.DimExposure AS ex
    ON f.exposure_key = ex.exposure_key

CROSS APPLY (
    VALUES
        ('country', c.country),
        ('development_level', c.development_level),
        ('gender', d.gender),
        ('urban_rural', d.urban_rural),
        ('family_income_level', d.family_income_level),
        ('education_level', e.education_level),
        ('field_of_study', e.field_of_study),
        ('device_access', dv.device_access),
        ('late_night_usage', ln.late_night_usage),
        ('brain_rot_level', br.brain_rot_level),
        ('cyberbullying_exposure', ex.cyberbullying_exposure),
        ('adult_content_exposure', ex.adult_content_exposure)
) AS v(column_name, category)

GROUP BY v.column_name, v.category
ORDER BY v.column_name, number_of_students DESC;

-- ======================================================
-- 3. Describe the student-level numeric columns
-- ======================================================

SELECT
    v.column_name,

    COUNT_BIG(v.numeric_value) AS available_count,

    COUNT_BIG(*) - COUNT_BIG(v.numeric_value)
        AS missing_count,

    MIN(v.numeric_value) AS minimum_value,
    MAX(v.numeric_value) AS maximum_value,

    CAST(
        AVG(v.numeric_value) AS decimal(18,2)
    ) AS average_value,

    CAST(
        STDEV(v.numeric_value) AS decimal(18,2)
    ) AS standard_deviation

FROM dbo.FactStudentBehavior AS f

INNER JOIN dbo.DimDemographics AS d
    ON f.demographics_key = d.demographics_key

INNER JOIN dbo.DimLateNight AS ln
    ON f.late_night_key = ln.late_night_key

CROSS APPLY (
    VALUES
        ('age', d.age),
        ('internet_access_hours', f.internet_access_hours),
        ('academic_motivation', f.academic_motivation),
        ('online_learning_hours', f.online_learning_hours),
        ('social_media_hours', f.social_media_hours),
        ('sessions_per_day', f.sessions_per_day),
        ('average_session_length_minutes', f.average_session_length_minutes),
        ('education_content_hours', f.education_content_hours),
        ('short_video_hours', f.short_video_hours),
        ('entertainment_content_hours', f.entertainment_content_hours),
        ('news_content_hours', f.news_content_hours),
        ('likes_given_per_day', f.likes_given_per_day),
        ('comments_written_per_day', f.comments_written_per_day),
        ('posts_created_per_week', f.posts_created_per_week),
        ('late_night_score', ln.late_night_score),
        ('brain_rot_index', f.brain_rot_index),
        ('attention_span_minutes', f.attention_span_minutes),
        ('study_hours_per_week', f.study_hours_per_week),
        ('class_attendance_rate', f.class_attendance_rate),
        ('productivity_score', f.productivity_score),
        ('sleep_hours', f.sleep_hours),
        ('stress_level', f.stress_level),
        ('anxiety_score', f.anxiety_score),
        ('depression_score', f.depression_score),
        ('ads_viewed_per_day', f.ads_viewed_per_day),
        ('ads_clicked_per_week', f.ads_clicked_per_week),
        ('impulse_purchase_score', f.impulse_purchase_score),
        ('digital_spending_per_month', f.digital_spending_per_month),
        ('digital_addiction_score', f.digital_addiction_score),
        ('wellbeing_index', f.wellbeing_index),
        ('academic_risk_score', f.academic_risk_score),
        ('financial_risk_score', f.financial_risk_score)
) AS v(column_name, numeric_value)

GROUP BY v.column_name
ORDER BY v.column_name;

-- ======================================================
-- 4. Describe country-level numeric attributes
-- ======================================================

SELECT
    v.column_name,
    COUNT_BIG(v.numeric_value) AS available_countries,
    MIN(v.numeric_value) AS minimum_value,
    MAX(v.numeric_value) AS maximum_value,

    CAST(
        AVG(v.numeric_value) AS decimal(18,2)
    ) AS average_value

FROM dbo.CountryContext AS c

CROSS APPLY (
    VALUES
        ('poverty_rate_percent', c.poverty_rate_percent),
        ('internet_infrastructure_index', c.internet_infrastructure_index),
        ('average_internet_speed_mbps', c.average_internet_speed_mbps)
) AS v(column_name, numeric_value)

GROUP BY v.column_name
ORDER BY v.column_name;