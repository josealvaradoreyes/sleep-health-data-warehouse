-- =============================================================
-- ETL: load dimensions and fact table from the staging table
-- The Kaggle CSV is first imported into dbo.stg_sleep_health
-- (SQL Server Import Flat File wizard), then:
--   1) dimensions are filled with SELECT DISTINCT
--   2) the fact table looks up each surrogate key with JOINs
-- =============================================================
USE BDII_SleepDW;
GO

-- Staging table (same columns as the CSV)
CREATE TABLE dbo.stg_sleep_health (
    person_id               INT,
    gender                  VARCHAR(20),
    age                     INT,
    occupation              VARCHAR(100),
    sleep_duration          DECIMAL(4,1),
    quality_of_sleep        INT,
    physical_activity_level INT,
    stress_level            INT,
    bmi_category            VARCHAR(50),
    blood_pressure          VARCHAR(10),   -- e.g. '126/83'
    heart_rate              INT,
    daily_steps             INT,
    sleep_disorder          VARCHAR(50)
);
GO

-- 1) Dimensions
INSERT INTO dbo.dim_genero (genero)
SELECT DISTINCT gender FROM dbo.stg_sleep_health;

INSERT INTO dbo.dim_ocupacion (ocupacion)
SELECT DISTINCT occupation FROM dbo.stg_sleep_health;

INSERT INTO dbo.dim_imc (categoria_imc)
SELECT DISTINCT bmi_category FROM dbo.stg_sleep_health;

INSERT INTO dbo.dim_trastorno_sueno (trastorno_sueno)
SELECT DISTINCT ISNULL(sleep_disorder, 'None') FROM dbo.stg_sleep_health;

INSERT INTO dbo.dim_calidad_sueno (calidad_sueno)
SELECT DISTINCT quality_of_sleep FROM dbo.stg_sleep_health;
GO

-- 2) Fact table: split blood pressure and resolve surrogate keys
INSERT INTO dbo.fact_salud_sueno (
    id_genero, id_ocupacion, id_imc, id_trastorno_sueno, id_calidad_sueno,
    edad, duracion_sueno, nivel_actividad_fisica, nivel_estres,
    frecuencia_cardiaca, pasos_diarios, presion_sistolica, presion_diastolica)
SELECT  g.id_genero,
        o.id_ocupacion,
        i.id_imc,
        t.id_trastorno_sueno,
        c.id_calidad_sueno,
        s.age,
        s.sleep_duration,
        s.physical_activity_level,
        s.stress_level,
        s.heart_rate,
        s.daily_steps,
        CAST(LEFT(s.blood_pressure, CHARINDEX('/', s.blood_pressure) - 1) AS INT),
        CAST(SUBSTRING(s.blood_pressure, CHARINDEX('/', s.blood_pressure) + 1, 3) AS INT)
FROM    dbo.stg_sleep_health s
JOIN    dbo.dim_genero          g ON g.genero          = s.gender
JOIN    dbo.dim_ocupacion       o ON o.ocupacion       = s.occupation
JOIN    dbo.dim_imc             i ON i.categoria_imc   = s.bmi_category
JOIN    dbo.dim_trastorno_sueno t ON t.trastorno_sueno = ISNULL(s.sleep_disorder, 'None')
JOIN    dbo.dim_calidad_sueno   c ON c.calidad_sueno   = s.quality_of_sleep;
GO

-- Quick check: should return 374
SELECT COUNT(*) AS filas_hecho FROM dbo.fact_salud_sueno;
