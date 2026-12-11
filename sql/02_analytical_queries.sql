-- =============================================================
-- Analytical queries on the Sleep Health star schema
-- (the same questions answered with the OLAP cube in Excel)
-- =============================================================
USE BDII_SleepDW;
GO

-- 1) Does better sleep quality go with less stress and more activity?
SELECT  c.calidad_sueno,
        COUNT(*)                                  AS personas,
        AVG(CAST(f.nivel_actividad_fisica AS FLOAT)) AS prom_actividad_fisica,
        AVG(CAST(f.nivel_estres AS FLOAT))           AS prom_estres,
        AVG(f.duracion_sueno)                        AS prom_horas_sueno
FROM    dbo.fact_salud_sueno f
JOIN    dbo.dim_calidad_sueno c ON c.id_calidad_sueno = f.id_calidad_sueno
GROUP BY c.calidad_sueno
ORDER BY c.calidad_sueno;

-- 2) Stress and heart rate by occupation and sleep disorder
SELECT  o.ocupacion,
        t.trastorno_sueno,
        COUNT(*)                                  AS personas,
        AVG(CAST(f.nivel_estres AS FLOAT))        AS prom_estres,
        AVG(CAST(f.frecuencia_cardiaca AS FLOAT)) AS prom_frecuencia_cardiaca
FROM    dbo.fact_salud_sueno f
JOIN    dbo.dim_ocupacion       o ON o.id_ocupacion       = f.id_ocupacion
JOIN    dbo.dim_trastorno_sueno t ON t.id_trastorno_sueno = f.id_trastorno_sueno
GROUP BY o.ocupacion, t.trastorno_sueno
ORDER BY o.ocupacion, t.trastorno_sueno;

-- 3) Blood pressure and sleep by BMI category
SELECT  i.categoria_imc,
        AVG(CAST(f.edad AS FLOAT))               AS prom_edad,
        AVG(CAST(f.presion_sistolica AS FLOAT))  AS prom_sistolica,
        AVG(CAST(f.presion_diastolica AS FLOAT)) AS prom_diastolica,
        AVG(f.duracion_sueno)                    AS prom_horas_sueno
FROM    dbo.fact_salud_sueno f
JOIN    dbo.dim_imc i ON i.id_imc = f.id_imc
GROUP BY i.categoria_imc
ORDER BY prom_sistolica DESC;

-- 4) Window function: rank occupations by average stress
WITH estres_ocupacion AS (
    SELECT  o.ocupacion,
            AVG(CAST(f.nivel_estres AS FLOAT)) AS prom_estres,
            COUNT(*)                           AS personas
    FROM    dbo.fact_salud_sueno f
    JOIN    dbo.dim_ocupacion o ON o.id_ocupacion = f.id_ocupacion
    GROUP BY o.ocupacion
)
SELECT  ocupacion,
        personas,
        ROUND(prom_estres, 2)                       AS prom_estres,
        RANK() OVER (ORDER BY prom_estres DESC)     AS ranking_estres
FROM    estres_ocupacion
ORDER BY ranking_estres;
