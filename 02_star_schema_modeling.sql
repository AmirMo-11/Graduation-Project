
-- modeling

USE StudentDigitalBehavior;
GO

SET XACT_ABORT ON;

-- Prevent accidentally recreating existing star tables.
IF OBJECT_ID(N'dbo.DimDemographics', N'U') IS NOT NULL
   OR OBJECT_ID(N'dbo.DimEducation', N'U') IS NOT NULL
   OR OBJECT_ID(N'dbo.DimDevice', N'U') IS NOT NULL
   OR OBJECT_ID(N'dbo.DimLateNight', N'U') IS NOT NULL
   OR OBJECT_ID(N'dbo.DimBrainRotLevel', N'U') IS NOT NULL
   OR OBJECT_ID(N'dbo.DimExposure', N'U') IS NOT NULL
   OR OBJECT_ID(N'dbo.FactStudentBehavior', N'U') IS NOT NULL
    THROW 50020, 'One or more star tables already exist. Review before rerunning.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    -- 1. Demographics dimension
    SELECT IDENTITY(int,1,1) AS demographics_key, v.*
    INTO dbo.DimDemographics
    FROM (
        SELECT DISTINCT
            age, gender, urban_rural, family_income_level
        FROM dbo.StudentObservation
    ) AS v;

    ALTER TABLE dbo.DimDemographics ADD
        CONSTRAINT PK_DimDemographics
            PRIMARY KEY (demographics_key),
        CONSTRAINT UQ_DimDemographics
            UNIQUE (age, gender, urban_rural, family_income_level);


    -- 2. Education dimension
    SELECT IDENTITY(int,1,1) AS education_key, v.*
    INTO dbo.DimEducation
    FROM (
        SELECT DISTINCT education_level, field_of_study
        FROM dbo.StudentObservation
    ) AS v;

    ALTER TABLE dbo.DimEducation ADD
        CONSTRAINT PK_DimEducation PRIMARY KEY (education_key),
        CONSTRAINT UQ_DimEducation
            UNIQUE (education_level, field_of_study);


    -- 3. Device dimension
    SELECT IDENTITY(int,1,1) AS device_key, v.*
    INTO dbo.DimDevice
    FROM (
        SELECT DISTINCT device_access
        FROM dbo.StudentObservation
    ) AS v;

    ALTER TABLE dbo.DimDevice ADD
        CONSTRAINT PK_DimDevice PRIMARY KEY (device_key),
        CONSTRAINT UQ_DimDevice UNIQUE (device_access);


    -- 4. Late-night dimension
    SELECT IDENTITY(int,1,1) AS late_night_key, v.*
    INTO dbo.DimLateNight
    FROM (
        SELECT DISTINCT late_night_usage, late_night_score
        FROM dbo.StudentObservation
    ) AS v;

    ALTER TABLE dbo.DimLateNight ADD
        CONSTRAINT PK_DimLateNight PRIMARY KEY (late_night_key),
        CONSTRAINT UQ_DimLateNight
            UNIQUE (late_night_usage, late_night_score);


    -- 5. Brain-rot category dimension
    SELECT IDENTITY(int,1,1) AS brain_rot_level_key, v.*
    INTO dbo.DimBrainRotLevel
    FROM (
        SELECT DISTINCT brain_rot_level
        FROM dbo.StudentObservation
    ) AS v;

    ALTER TABLE dbo.DimBrainRotLevel ADD
        CONSTRAINT PK_DimBrainRotLevel
            PRIMARY KEY (brain_rot_level_key),
        CONSTRAINT UQ_DimBrainRotLevel UNIQUE (brain_rot_level);


    -- 6. Exposure dimension
    SELECT IDENTITY(int,1,1) AS exposure_key, v.*
    INTO dbo.DimExposure
    FROM (
        SELECT DISTINCT
            cyberbullying_exposure, adult_content_exposure
        FROM dbo.StudentObservation
    ) AS v;

    ALTER TABLE dbo.DimExposure ADD
        CONSTRAINT PK_DimExposure PRIMARY KEY (exposure_key),
        CONSTRAINT UQ_DimExposure
            UNIQUE (cyberbullying_exposure, adult_content_exposure);


    -- 7. Create and populate the fact table.
    -- Numeric data types and NULL measures are preserved.
    SELECT
        s.student_id,
        s.country_key,
        dm.demographics_key,
        ed.education_key,
        dv.device_key,
        ln.late_night_key,
        br.brain_rot_level_key,
        ex.exposure_key,

        s.internet_access_hours,
        s.academic_motivation,
        s.online_learning_hours,
        s.social_media_hours,
        s.sessions_per_day,
        s.average_session_length_minutes,

        s.education_content_hours,
        s.short_video_hours,
        s.entertainment_content_hours,
        s.news_content_hours,

        s.likes_given_per_day,
        s.comments_written_per_day,
        s.posts_created_per_week,

        s.brain_rot_index,
        s.attention_span_minutes,
        s.study_hours_per_week,
        s.class_attendance_rate,
        s.productivity_score,

        s.sleep_hours,
        s.stress_level,
        s.anxiety_score,
        s.depression_score,

        s.ads_viewed_per_day,
        s.ads_clicked_per_week,
        s.impulse_purchase_score,
        s.digital_spending_per_month,

        s.digital_addiction_score,
        s.wellbeing_index,
        s.academic_risk_score,
        s.financial_risk_score

    INTO dbo.FactStudentBehavior

    FROM dbo.StudentObservation AS s

    INNER JOIN dbo.DimDemographics AS dm
        ON s.age = dm.age
       AND s.gender = dm.gender
       AND s.urban_rural = dm.urban_rural
       AND s.family_income_level = dm.family_income_level

    INNER JOIN dbo.DimEducation AS ed
        ON s.education_level = ed.education_level
       AND s.field_of_study = ed.field_of_study

    INNER JOIN dbo.DimDevice AS dv
        ON s.device_access = dv.device_access

    INNER JOIN dbo.DimLateNight AS ln
        ON s.late_night_usage = ln.late_night_usage
       AND s.late_night_score = ln.late_night_score

    INNER JOIN dbo.DimBrainRotLevel AS br
        ON s.brain_rot_level = br.brain_rot_level

    INNER JOIN dbo.DimExposure AS ex
        ON s.cyberbullying_exposure = ex.cyberbullying_exposure
       AND s.adult_content_exposure = ex.adult_content_exposure;


    -- Verify that every student mapped successfully.
    IF (SELECT COUNT_BIG(*) FROM dbo.FactStudentBehavior)
       <> (SELECT COUNT_BIG(*) FROM dbo.StudentObservation)
        THROW 50021, 'Fact row count does not match StudentObservation.', 1;


    -- Require every fact row to have its identifier and dimension keys.
    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN student_id bigint NOT NULL;

    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN country_key int NOT NULL;

    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN demographics_key int NOT NULL;

    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN education_key int NOT NULL;

    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN device_key int NOT NULL;

    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN late_night_key int NOT NULL;

    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN brain_rot_level_key int NOT NULL;

    ALTER TABLE dbo.FactStudentBehavior
        ALTER COLUMN exposure_key int NOT NULL;


    -- Create the primary key and seven dimension relationships.
    ALTER TABLE dbo.FactStudentBehavior ADD

        CONSTRAINT PK_FactStudentBehavior
            PRIMARY KEY (student_id),

        CONSTRAINT FK_Fact_Country
            FOREIGN KEY (country_key)
            REFERENCES dbo.CountryContext(country_key),

        CONSTRAINT FK_Fact_Demographics
            FOREIGN KEY (demographics_key)
            REFERENCES dbo.DimDemographics(demographics_key),

        CONSTRAINT FK_Fact_Education
            FOREIGN KEY (education_key)
            REFERENCES dbo.DimEducation(education_key),

        CONSTRAINT FK_Fact_Device
            FOREIGN KEY (device_key)
            REFERENCES dbo.DimDevice(device_key),

        CONSTRAINT FK_Fact_LateNight
            FOREIGN KEY (late_night_key)
            REFERENCES dbo.DimLateNight(late_night_key),

        CONSTRAINT FK_Fact_BrainRotLevel
            FOREIGN KEY (brain_rot_level_key)
            REFERENCES dbo.DimBrainRotLevel(brain_rot_level_key),

        CONSTRAINT FK_Fact_Exposure
            FOREIGN KEY (exposure_key)
            REFERENCES dbo.DimExposure(exposure_key),

        CONSTRAINT CK_Fact_EntertainmentHours
            CHECK (entertainment_content_hours >= 0),

        CONSTRAINT CK_Fact_Attendance
            CHECK (class_attendance_rate BETWEEN 0 AND 100);


    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;


-- Both counts should be 500,000.
SELECT
    (SELECT COUNT_BIG(*) FROM dbo.StudentObservation)
        AS source_students,

    (SELECT COUNT_BIG(*) FROM dbo.FactStudentBehavior)
        AS fact_students;