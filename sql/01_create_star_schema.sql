-- =============================================================
-- Sleep Health Data Warehouse - Star schema (SQL Server)
-- Database: BDII_SleepDW
-- One fact table (fact_salud_sueno) + five dimensions
-- =============================================================

CREATE DATABASE BDII_SleepDW;
GO
USE BDII_SleepDW;
GO

-- ---------- Dimensions ----------
CREATE TABLE dbo.dim_genero (
    id_genero          INT IDENTITY(1,1) PRIMARY KEY,
    genero             VARCHAR(100) NOT NULL
);

CREATE TABLE dbo.dim_ocupacion (
    id_ocupacion       INT IDENTITY(1,1) PRIMARY KEY,
    ocupacion          VARCHAR(100) NOT NULL
);

CREATE TABLE dbo.dim_imc (
    id_imc             INT IDENTITY(1,1) PRIMARY KEY,
    categoria_imc      VARCHAR(100) NOT NULL      -- Normal, Overweight, Obese...
);

CREATE TABLE dbo.dim_trastorno_sueno (
    id_trastorno_sueno INT IDENTITY(1,1) PRIMARY KEY,
    trastorno_sueno    VARCHAR(100) NOT NULL      -- None, Insomnia, Sleep Apnea
);

CREATE TABLE dbo.dim_calidad_sueno (
    id_calidad_sueno   INT IDENTITY(1,1) PRIMARY KEY,
    calidad_sueno      INT NOT NULL               -- score 1-10
);

-- ---------- Fact table ----------
CREATE TABLE dbo.fact_salud_sueno (
    id_hecho               INT IDENTITY(1,1) PRIMARY KEY,
    id_genero              INT NOT NULL REFERENCES dbo.dim_genero(id_genero),
    id_ocupacion           INT NOT NULL REFERENCES dbo.dim_ocupacion(id_ocupacion),
    id_imc                 INT NOT NULL REFERENCES dbo.dim_imc(id_imc),
    id_trastorno_sueno     INT NOT NULL REFERENCES dbo.dim_trastorno_sueno(id_trastorno_sueno),
    id_calidad_sueno       INT NOT NULL REFERENCES dbo.dim_calidad_sueno(id_calidad_sueno),
    -- measures
    edad                   INT,
    duracion_sueno         DECIMAL(4,1),
    nivel_actividad_fisica INT,
    nivel_estres           INT,
    frecuencia_cardiaca    INT,
    pasos_diarios          INT,
    presion_sistolica      INT,
    presion_diastolica     INT
);
GO
