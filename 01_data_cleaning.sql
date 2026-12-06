USE StudentDigitalBehavior;
GO

-- total rows
SELECT COUNT_BIG(*) AS total_rows
FROM dbo.StudentDigitalRaw;

-- top 10 rows
SELECT TOP (10) *
FROM dbo.StudentDigitalRaw;

-- total columns
SELECT COUNT(*) AS total_columns
FROM sys.columns
WHERE object_id = OBJECT_ID(N'dbo.StudentDigitalRaw');

-- ============================================================================

-- ======================== cleaning =========================


-- =====================================================
-- STEP 1: Inspect missing values in every column
-- =====================================================

SELECT
    c.column_name,

    SUM(CASE
        WHEN c.column_value IS NULL THEN 1
        ELSE 0
    END) AS actual_null_count,

    SUM(CASE
        WHEN LOWER(LTRIM(RTRIM(c.column_value))) = N'none' THEN 1
        ELSE 0
    END) AS none_count,

    SUM(CASE
        WHEN c.column_value IS NULL
          OR LOWER(LTRIM(RTRIM(c.column_value))) = N'none'
        THEN 1
        ELSE 0
    END) AS null_count_including_none

    

FROM dbo.StudentDigitalRaw AS r

CROSS APPLY (
    VALUES
        ('student_id', r.student_id),
        ('country', r.country),
        ('development_level', r.development_level),
        ('poverty_rate_percent', r.poverty_rate_percent),
        ('internet_infrastructure_index', r.internet_infrastructure_index),
        ('average_internet_speed_mbps', r.average_internet_speed_mbps),
        ('age', r.age),
        ('gender', r.gender),
        ('urban_rural', r.urban_rural),
        ('family_income_level', r.family_income_level),
        ('device_access', r.device_access),
        ('internet_access_hours', r.internet_access_hours),
        ('education_level', r.education_level),
        ('field_of_study', r.field_of_study),
        ('academic_motivation', r.academic_motivation),
        ('online_learning_hours', r.online_learning_hours),
        ('social_media_hours', r.social_media_hours),
        ('sessions_per_day', r.sessions_per_day),
        ('average_session_length_minutes', r.average_session_length_minutes),
        ('late_night_usage', r.late_night_usage),
        ('education_content_hours', r.education_content_hours),
        ('short_video_hours', r.short_video_hours),
        ('entertainment_content_hours', r.entertainment_content_hours),
        ('news_content_hours', r.news_content_hours),
        ('likes_given_per_day', r.likes_given_per_day),
        ('comments_written_per_day', r.comments_written_per_day),
        ('posts_created_per_week', r.posts_created_per_week),
        ('late_night_score', r.late_night_score),
        ('brain_rot_index', r.brain_rot_index),
        ('brain_rot_level', r.brain_rot_level),
        ('attention_span_minutes', r.attention_span_minutes),
        ('study_hours_per_week', r.study_hours_per_week),
        ('class_attendance_rate', r.class_attendance_rate),
        ('productivity_score', r.productivity_score),
        ('sleep_hours', r.sleep_hours),
        ('stress_level', r.stress_level),
        ('anxiety_score', r.anxiety_score),
        ('depression_score', r.depression_score),
        ('ads_viewed_per_day', r.ads_viewed_per_day),
        ('ads_clicked_per_week', r.ads_clicked_per_week),
        ('impulse_purchase_score', r.impulse_purchase_score),
        ('digital_spending_per_month', r.digital_spending_per_month),
        ('cyberbullying_exposure', r.cyberbullying_exposure),
        ('adult_content_exposure', r.adult_content_exposure),
        ('digital_addiction_score', r.digital_addiction_score),
        ('wellbeing_index', r.wellbeing_index),
        ('academic_risk_score', r.academic_risk_score),
        ('financial_risk_score', r.financial_risk_score)
) AS c(column_name, column_value)

GROUP BY c.column_name
ORDER BY c.column_name;


-- =====================================================
-- STEP 2: Locate missing field-of-study values
-- Show their distribution by education level
-- =====================================================

SELECT
    education_level,

    SUM(CASE
        WHEN field_of_study IS NULL THEN 1
        ELSE 0
    END) AS actual_null_count,

    SUM(CASE
        WHEN LOWER(LTRIM(RTRIM(field_of_study))) = N'none'
        THEN 1
        ELSE 0
    END) AS none_count,

    COUNT_BIG(*) AS total_missing

FROM dbo.StudentDigitalRaw

WHERE field_of_study IS NULL
   OR LOWER(LTRIM(RTRIM(field_of_study))) = N'none'

GROUP BY education_level
ORDER BY total_missing DESC;


-- =====================================================
-- STEP 3: Convert 'None' to actual NULL
-- Only field_of_study is changed
-- =====================================================

UPDATE dbo.StudentDigitalRaw
SET field_of_study = NULL
WHERE LOWER(LTRIM(RTRIM(field_of_study))) = N'none';

SELECT @@ROWCOUNT AS rows_changed;


-- =====================================================
-- STEP 4: Verify the result after cleaning
-- =====================================================

SELECT
    COUNT_BIG(*) AS total_rows,

    SUM(CASE
        WHEN field_of_study IS NULL THEN 1
        ELSE 0
    END) AS actual_null_count,

    SUM(CASE
        WHEN LOWER(LTRIM(RTRIM(field_of_study))) = N'none'
        THEN 1
        ELSE 0
    END) AS remaining_none_count,

    SUM(CASE
        WHEN field_of_study IS NOT NULL
         AND LTRIM(RTRIM(field_of_study)) = N''
        THEN 1
        ELSE 0
    END) AS blank_count

FROM dbo.StudentDigitalRaw;


-- =====================================================

-- ======cleaning brain root coulmn=====================

-- =====================================================

-- 1.Check which index values have missing labels

-- =====================================================

SELECT
    brain_rot_index,
    COUNT_BIG(*) AS missing_label_count
FROM dbo.StudentDigitalRaw
WHERE brain_rot_level IS NULL
   OR LTRIM(RTRIM(brain_rot_level)) = N''
GROUP BY brain_rot_index
ORDER BY missing_label_count DESC;


-- =====================================================

-- ==2. Check the index range for each existing label==

-- =====================================================

SELECT
    brain_rot_level,
    COUNT_BIG(*) AS number_of_students,

    MIN(TRY_CONVERT(decimal(28,12), brain_rot_index))
        AS minimum_index,

    MAX(TRY_CONVERT(decimal(28,12), brain_rot_index))
        AS maximum_index

FROM dbo.StudentDigitalRaw

WHERE brain_rot_level IS NOT NULL
  AND LTRIM(RTRIM(brain_rot_level)) <> N''

GROUP BY brain_rot_level
ORDER BY minimum_index;

-- ===============================================

-- Fill only missing labels whose index is zero.

-- ===============================================

UPDATE dbo.StudentDigitalRaw
SET brain_rot_level = N'Low'
WHERE (
        brain_rot_level IS NULL
        OR LTRIM(RTRIM(brain_rot_level)) = N''
      )
  AND TRY_CONVERT(decimal(28,12), brain_rot_index) = 0;


SELECT @@ROWCOUNT AS rows_changed;

-- veirfying

SELECT
    brain_rot_level,
    COUNT_BIG(*) AS number_of_students
FROM dbo.StudentDigitalRaw
GROUP BY brain_rot_level
ORDER BY number_of_students DESC;

-- ===========================================

-- changing nulls in field of study

-- ===========================================

UPDATE dbo.StudentDigitalRaw
SET field_of_study = N'Not specified'
WHERE field_of_study IS NULL;

-- Show how many rows changed.
SELECT @@ROWCOUNT AS rows_changed;

-- Verify the categories.
SELECT
    field_of_study,
    COUNT_BIG(*) AS number_of_students
FROM dbo.StudentDigitalRaw
GROUP BY field_of_study
ORDER BY number_of_students DESC;

-- ===========================================

--1. Check for duplicate IDs

-- ===========================================

SELECT
    student_id,
    COUNT_BIG(*) AS number_of_records
FROM dbo.StudentDigitalRaw
GROUP BY student_id
HAVING COUNT_BIG(*) > 1;

-- =====================================================

-- 2. Check for missing, nonnumeric, or nonpositive IDs:

-- =====================================================

SELECT student_id
FROM dbo.StudentDigitalRaw
WHERE TRY_CONVERT(bigint, NULLIF(LTRIM(RTRIM(student_id)), N'')) IS NULL
   OR TRY_CONVERT(bigint, student_id) <= 0;

-- ==========================================

--check whether the other numeric columns contain text that cannot convert to numbers. This query only inspects the data.

-- ==========================================

SELECT
    c.column_name,

    SUM(CASE
        WHEN c.column_value IS NULL
          OR LTRIM(RTRIM(c.column_value)) = N''
        THEN 1 ELSE 0
    END) AS missing_count,

    SUM(CASE
        WHEN NULLIF(LTRIM(RTRIM(c.column_value)), N'') IS NOT NULL
         AND TRY_CONVERT(decimal(28,12), c.column_value) IS NULL
        THEN 1 ELSE 0
    END) AS invalid_numeric_count,

    SUM(CASE
        WHEN TRY_CONVERT(decimal(28,12), c.column_value) < 0
        THEN 1 ELSE 0
    END) AS negative_value_count

FROM dbo.StudentDigitalRaw AS r

CROSS APPLY (
    VALUES
        ('poverty_rate_percent', r.poverty_rate_percent),
        ('internet_infrastructure_index', r.internet_infrastructure_index),
        ('average_internet_speed_mbps', r.average_internet_speed_mbps),
        ('age', r.age),
        ('internet_access_hours', r.internet_access_hours),
        ('academic_motivation', r.academic_motivation),
        ('online_learning_hours', r.online_learning_hours),
        ('social_media_hours', r.social_media_hours),
        ('sessions_per_day', r.sessions_per_day),
        ('average_session_length_minutes', r.average_session_length_minutes),
        ('education_content_hours', r.education_content_hours),
        ('short_video_hours', r.short_video_hours),
        ('entertainment_content_hours', r.entertainment_content_hours),
        ('news_content_hours', r.news_content_hours),
        ('likes_given_per_day', r.likes_given_per_day),
        ('comments_written_per_day', r.comments_written_per_day),
        ('posts_created_per_week', r.posts_created_per_week),
        ('late_night_score', r.late_night_score),
        ('brain_rot_index', r.brain_rot_index),
        ('attention_span_minutes', r.attention_span_minutes),
        ('study_hours_per_week', r.study_hours_per_week),
        ('class_attendance_rate', r.class_attendance_rate),
        ('productivity_score', r.productivity_score),
        ('sleep_hours', r.sleep_hours),
        ('stress_level', r.stress_level),
        ('anxiety_score', r.anxiety_score),
        ('depression_score', r.depression_score),
        ('ads_viewed_per_day', r.ads_viewed_per_day),
        ('ads_clicked_per_week', r.ads_clicked_per_week),
        ('impulse_purchase_score', r.impulse_purchase_score),
        ('digital_spending_per_month', r.digital_spending_per_month),
        ('digital_addiction_score', r.digital_addiction_score),
        ('wellbeing_index', r.wellbeing_index),
        ('academic_risk_score', r.academic_risk_score),
        ('financial_risk_score', r.financial_risk_score)
) AS c(column_name, column_value)

GROUP BY c.column_name
ORDER BY
    invalid_numeric_count DESC,
    negative_value_count DESC,
    c.column_name;

-- ===============================================

-- 1. Show the values that failed conversion:

-- ===============================================

SELECT
    r.student_id,
    c.column_name,
    c.original_value

FROM dbo.StudentDigitalRaw AS r

CROSS APPLY (
    VALUES
        ('entertainment_content_hours', r.entertainment_content_hours),
        ('education_content_hours', r.education_content_hours),
        ('short_video_hours', r.short_video_hours)
) AS c(column_name, original_value)

WHERE NULLIF(LTRIM(RTRIM(c.original_value)), N'') IS NOT NULL
  AND TRY_CONVERT(decimal(28,12), c.original_value) IS NULL

ORDER BY c.column_name, r.student_id;

-- 2. Show a sample of the negative hours:

SELECT TOP (20)
    student_id,
    entertainment_content_hours

FROM dbo.StudentDigitalRaw

WHERE TRY_CONVERT(
    decimal(28,12),
    entertainment_content_hours
) < 0

ORDER BY TRY_CONVERT(
    decimal(28,12),
    entertainment_content_hours
);

-- ===============================
-- 1. Scientific notation is valid numeric data
-- ======================================

-- Normalize scientific notation in education hours.
UPDATE dbo.StudentDigitalRaw
SET education_content_hours =
    TRY_CONVERT(decimal(28,12),
        TRY_CONVERT(float, education_content_hours))
WHERE education_content_hours LIKE N'%[eE]%'
  AND TRY_CONVERT(decimal(28,12),
        TRY_CONVERT(float, education_content_hours)) IS NOT NULL;


-- Normalize scientific notation in entertainment hours.
UPDATE dbo.StudentDigitalRaw
SET entertainment_content_hours =
    TRY_CONVERT(decimal(28,12),
        TRY_CONVERT(float, entertainment_content_hours))
WHERE entertainment_content_hours LIKE N'%[eE]%'
  AND TRY_CONVERT(decimal(28,12),
        TRY_CONVERT(float, entertainment_content_hours)) IS NOT NULL;


-- Normalize scientific notation in short-video hours.
UPDATE dbo.StudentDigitalRaw
SET short_video_hours =
    TRY_CONVERT(decimal(28,12),
        TRY_CONVERT(float, short_video_hours))
WHERE short_video_hours LIKE N'%[eE]%'
  AND TRY_CONVERT(decimal(28,12),
        TRY_CONVERT(float, short_video_hours)) IS NOT NULL;

-- ======================================================

-- 2. Negative durations need a cleaning decision

-- ============================================

UPDATE dbo.StudentDigitalRaw
SET entertainment_content_hours = NULL
WHERE TRY_CONVERT(decimal(28,12),
                  entertainment_content_hours) < 0;

SELECT @@ROWCOUNT AS rows_changed;

-- =================================================

-- =================================================

-- =================================================

-- =================================================

-- modeling ========================================

-- =================================================

-- 1. checking that each country has one consistent combination of country attributes across the full dataset:

WITH CountryVersions AS (
    SELECT DISTINCT
        LTRIM(RTRIM(country)) AS country,
        LTRIM(RTRIM(development_level)) AS development_level,

        TRY_CONVERT(decimal(28,12), poverty_rate_percent)
            AS poverty_rate_percent,

        TRY_CONVERT(decimal(28,12), internet_infrastructure_index)
            AS internet_infrastructure_index,

        TRY_CONVERT(decimal(28,12), average_internet_speed_mbps)
            AS average_internet_speed_mbps

    FROM dbo.StudentDigitalRaw
)

SELECT
    country,
    COUNT(*) AS number_of_attribute_versions
FROM CountryVersions
GROUP BY country
HAVING COUNT(*) > 1;

-- Create the CountryContext table

USE StudentDigitalBehavior;
GO

CREATE TABLE dbo.CountryContext (
    country_key int IDENTITY(1,1) PRIMARY KEY,
    country nvarchar(100) NOT NULL UNIQUE,
    development_level nvarchar(100) NOT NULL,
    poverty_rate_percent decimal(28,12) NOT NULL,
    internet_infrastructure_index decimal(28,12) NOT NULL,
    average_internet_speed_mbps decimal(28,12) NOT NULL
);

-- =========================

INSERT INTO dbo.CountryContext (
    country,
    development_level,
    poverty_rate_percent,
    internet_infrastructure_index,
    average_internet_speed_mbps
)

SELECT DISTINCT
    LTRIM(RTRIM(country)),
    LTRIM(RTRIM(development_level)),
    CONVERT(decimal(28,12), poverty_rate_percent),
    CONVERT(decimal(28,12), internet_infrastructure_index),
    CONVERT(decimal(28,12), average_internet_speed_mbps)

FROM dbo.StudentDigitalRaw;

SELECT *
FROM dbo.CountryContext
ORDER BY country;

SELECT COUNT(*) AS number_of_countries
FROM dbo.CountryContext;

-- creating students table

CREATE TABLE dbo.StudentObservation (
    student_id bigint NOT NULL PRIMARY KEY,
    country_key int NOT NULL,

    age smallint,
    gender nvarchar(100),
    urban_rural nvarchar(100),
    family_income_level nvarchar(100),
    device_access nvarchar(100),
    internet_access_hours decimal(28,12),

    education_level nvarchar(100),
    field_of_study nvarchar(100),
    academic_motivation decimal(28,12),
    online_learning_hours decimal(28,12),

    social_media_hours decimal(28,12),
    sessions_per_day decimal(28,12),
    average_session_length_minutes decimal(28,12),
    late_night_usage nvarchar(100),

    education_content_hours decimal(28,12),
    short_video_hours decimal(28,12),
    entertainment_content_hours decimal(28,12),
    news_content_hours decimal(28,12),

    likes_given_per_day decimal(28,12),
    comments_written_per_day decimal(28,12),
    posts_created_per_week decimal(28,12),
    late_night_score tinyint,

    brain_rot_index decimal(28,12),
    brain_rot_level nvarchar(100),
    attention_span_minutes decimal(28,12),
    study_hours_per_week decimal(28,12),
    class_attendance_rate decimal(28,12),
    productivity_score decimal(28,12),

    sleep_hours decimal(28,12),
    stress_level decimal(28,12),
    anxiety_score decimal(28,12),
    depression_score decimal(28,12),

    ads_viewed_per_day decimal(28,12),
    ads_clicked_per_week decimal(28,12),
    impulse_purchase_score decimal(28,12),
    digital_spending_per_month decimal(28,12),

    cyberbullying_exposure nvarchar(100),
    adult_content_exposure nvarchar(100),
    digital_addiction_score decimal(28,12),
    wellbeing_index decimal(28,12),
    academic_risk_score decimal(28,12),
    financial_risk_score decimal(28,12),

    CONSTRAINT FK_StudentObservation_Country
        FOREIGN KEY (country_key)
        REFERENCES dbo.CountryContext(country_key),

    CONSTRAINT CK_StudentObservation_Age
        CHECK (age > 0),

    CONSTRAINT CK_StudentObservation_Attendance
        CHECK (class_attendance_rate BETWEEN 0 AND 100),

    CONSTRAINT CK_StudentObservation_EntertainmentHours
        CHECK (entertainment_content_hours >= 0)
);

-- load students data

INSERT INTO dbo.StudentObservation (
    student_id, country_key,
    age, gender, urban_rural, family_income_level, device_access,
    internet_access_hours,
    education_level, field_of_study,
    academic_motivation, online_learning_hours,
    social_media_hours, sessions_per_day,
    average_session_length_minutes, late_night_usage,
    education_content_hours, short_video_hours,
    entertainment_content_hours, news_content_hours,
    likes_given_per_day, comments_written_per_day,
    posts_created_per_week, late_night_score,
    brain_rot_index, brain_rot_level,
    attention_span_minutes, study_hours_per_week,
    class_attendance_rate, productivity_score,
    sleep_hours, stress_level, anxiety_score, depression_score,
    ads_viewed_per_day, ads_clicked_per_week,
    impulse_purchase_score, digital_spending_per_month,
    cyberbullying_exposure, adult_content_exposure,
    digital_addiction_score, wellbeing_index,
    academic_risk_score, financial_risk_score
)

SELECT
    CONVERT(bigint, r.student_id),
    c.country_key,

    CONVERT(smallint, r.age),
    LTRIM(RTRIM(r.gender)),
    LTRIM(RTRIM(r.urban_rural)),
    LTRIM(RTRIM(r.family_income_level)),
    LTRIM(RTRIM(r.device_access)),
    CONVERT(decimal(28,12), r.internet_access_hours),

    LTRIM(RTRIM(r.education_level)),
    LTRIM(RTRIM(r.field_of_study)),
    CONVERT(decimal(28,12), r.academic_motivation),
    CONVERT(decimal(28,12), r.online_learning_hours),

    CONVERT(decimal(28,12), r.social_media_hours),
    CONVERT(decimal(28,12), r.sessions_per_day),
    CONVERT(decimal(28,12), r.average_session_length_minutes),
    LTRIM(RTRIM(r.late_night_usage)),

    CONVERT(decimal(28,12), r.education_content_hours),
    CONVERT(decimal(28,12), r.short_video_hours),
    CONVERT(decimal(28,12), r.entertainment_content_hours),
    CONVERT(decimal(28,12), r.news_content_hours),

    CONVERT(decimal(28,12), r.likes_given_per_day),
    CONVERT(decimal(28,12), r.comments_written_per_day),
    CONVERT(decimal(28,12), r.posts_created_per_week),
    CONVERT(tinyint, r.late_night_score),

    CONVERT(decimal(28,12), r.brain_rot_index),
    LTRIM(RTRIM(r.brain_rot_level)),
    CONVERT(decimal(28,12), r.attention_span_minutes),
    CONVERT(decimal(28,12), r.study_hours_per_week),
    CONVERT(decimal(28,12), r.class_attendance_rate),
    CONVERT(decimal(28,12), r.productivity_score),

    CONVERT(decimal(28,12), r.sleep_hours),
    CONVERT(decimal(28,12), r.stress_level),
    CONVERT(decimal(28,12), r.anxiety_score),
    CONVERT(decimal(28,12), r.depression_score),

    CONVERT(decimal(28,12), r.ads_viewed_per_day),
    CONVERT(decimal(28,12), r.ads_clicked_per_week),
    CONVERT(decimal(28,12), r.impulse_purchase_score),
    CONVERT(decimal(28,12), r.digital_spending_per_month),

    LTRIM(RTRIM(r.cyberbullying_exposure)),
    LTRIM(RTRIM(r.adult_content_exposure)),
    CONVERT(decimal(28,12), r.digital_addiction_score),
    CONVERT(decimal(28,12), r.wellbeing_index),
    CONVERT(decimal(28,12), r.academic_risk_score),
    CONVERT(decimal(28,12), r.financial_risk_score)

FROM dbo.StudentDigitalRaw AS r

INNER JOIN dbo.CountryContext AS c
    ON LTRIM(RTRIM(r.country)) = c.country;

-- verifying the load


SELECT
    (SELECT COUNT_BIG(*) FROM dbo.StudentDigitalRaw)
        AS staging_rows,

    (SELECT COUNT_BIG(*) FROM dbo.StudentObservation)
        AS modeled_rows;


-- Review students with their country names.
SELECT TOP (10)
    s.student_id,
    c.country,
    s.age,
    s.education_level,
    s.field_of_study,
    s.brain_rot_level,
    s.entertainment_content_hours

FROM dbo.StudentObservation AS s

INNER JOIN dbo.CountryContext AS c
    ON s.country_key = c.country_key

ORDER BY s.student_id;




-- =====================================================================

-- describing

-- =====================================================================

-- 1.Dataset size and age profile: