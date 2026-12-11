# Sleep Health Data Warehouse & OLAP Cube

Dimensional data warehouse and SSAS multidimensional cube built on a sleep, health and lifestyle dataset (374 records). It analyzes how sleep quality relates to stress, physical activity, heart rate, blood pressure, BMI and occupation.

**Tools:** SQL Server · SQL Server Analysis Services (SSAS) · Visual Studio · Excel (PivotTables over the cube)

## Data model (star schema)

```mermaid
erDiagram
    fact_salud_sueno }o--|| dim_genero : id_genero
    fact_salud_sueno }o--|| dim_ocupacion : id_ocupacion
    fact_salud_sueno }o--|| dim_imc : id_imc
    fact_salud_sueno }o--|| dim_trastorno_sueno : id_trastorno_sueno
    fact_salud_sueno }o--|| dim_calidad_sueno : id_calidad_sueno
    fact_salud_sueno {
        int id_hecho PK
        int edad
        decimal duracion_sueno
        int nivel_actividad_fisica
        int nivel_estres
        int frecuencia_cardiaca
        int pasos_diarios
        int presion_sistolica
        int presion_diastolica
    }
    dim_genero { int id_genero PK
                 string genero }
    dim_ocupacion { int id_ocupacion PK
                    string ocupacion }
    dim_imc { int id_imc PK
              string categoria_imc }
    dim_trastorno_sueno { int id_trastorno_sueno PK
                          string trastorno_sueno }
    dim_calidad_sueno { int id_calidad_sueno PK
                        int calidad_sueno }
```

- **Fact table:** `fact_salud_sueno`, with 8 numeric measures per person.
- **Dimensions:** gender, occupation, BMI category, sleep disorder and sleep-quality score.
- **Cube:** `Cubo Sleep Health` (SSAS) with the five dimensions and the measures above.

## Key findings

| Sleep quality (1–10) | Avg. physical activity | Avg. stress | Avg. sleep hours |
|---|---|---|---|
| 4 | 30.8 | 8.0 | 5.9 |
| 6 | 54.6 | 7.6 | 6.2 |
| 8 | 69.2 | 4.6 | 7.4 |
| 9 | 55.6 | 3.0 | 8.2 |

- **Sleep quality and stress move in opposite directions:** average stress drops from 8.0 at quality 4 to 3.0 at quality 9, and sleep time rises from 5.9 to 8.2 hours.
- **BMI and blood pressure:** people in the Obese and Overweight categories average about 135–139 systolic, against about 122–124 for normal weight, and they also sleep less.
- **Occupation:** salespeople and doctors report the highest average stress (about 7 out of 10), while engineers and accountants are the lowest (about 4). Nurses are the largest group with sleep apnea (61 of 78 cases).

## Repository structure

```
sql/
  01_create_star_schema.sql    -> DDL for the star schema (SQL Server)
  02_analytical_queries.sql    -> joins, aggregations, CTE and window function
ssas-cube/                     -> Visual Studio SSAS project (data source, DSV, dimensions, cube)
analysis/
  sleep_health_cube_analysis.xlsx -> PivotTable analysis connected to the cube
```

## How to run

1. Run `sql/01_create_star_schema.sql` in SQL Server and load the dataset into the tables.
2. Open `ssas-cube/CuboSleepHealth.slnx` in Visual Studio with the Analysis Services extension. The data source points to `localhost`; change it to your instance if needed.
3. Deploy and process the cube, then connect Excel (Data → From Analysis Services) to explore it.

---
Academic project, Database II course, Universidad Internacional de las Américas (UIA), Costa Rica.
