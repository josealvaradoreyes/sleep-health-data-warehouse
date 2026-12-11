# Sleep Health Analytics: Clustering, Data Warehouse & OLAP Cube

End-to-end analysis of the [Sleep Health and Lifestyle Dataset](https://www.kaggle.com/datasets/uom190346a/sleep-health-and-lifestyle-dataset) (374 people, 13 variables). It has two parts:

1. **Machine learning:** segmentation of people into health profiles with **UMAP + K-Means** in Python, replicated without code in **KNIME**.
2. **Data warehouse:** a **star schema** in SQL Server, an **SSAS OLAP cube** on top of it, and **Excel PivotTables** connected to the cube to answer the research questions.

**Stack:** Python (pandas, scikit-learn, UMAP, Matplotlib, Seaborn) · KNIME · SQL Server · SSAS · Visual Studio · Excel

## Research questions

1. How do physical activity, stress and sleep duration affect sleep quality?
2. Do some occupations show different stress and cardiovascular profiles?
3. Are BMI, blood pressure and age related to sleep disorders?

## Part 1: Clustering (UMAP + K-Means)

Notebook: [`notebooks/sleep_health_umap_kmeans.ipynb`](notebooks/sleep_health_umap_kmeans.ipynb)

- Preprocessing: split blood pressure into systolic/diastolic and classified every variable (continuous, discrete, nominal, ordinal).
- UMAP reduced 9 numeric variables to 2 dimensions; the elbow method pointed to **k = 3**.

<p align="center"><img src="images/umap_clusters.png" width="49%"> <img src="images/cluster_radar.png" width="45%"></p>

| Cluster | People | Profile |
|---|---|---|
| 0 | 190 | **High stress, little rest:** highest stress (6.1), shortest sleep (6.8 h), lowest activity |
| 1 | 58 | **Older, higher blood pressure:** average age 45.7, BP 133.9/88.9, 62% overweight |
| 2 | 126 | **Healthiest:** longest sleep (7.5 h), best sleep quality (7.8), most active, lowest BP |

The same segmentation was rebuilt in **KNIME** (CSV Reader → Column Filter → K-Means → Color Manager → Parallel Coordinates), with screenshots in the notebook.

**Correlations:** stress has a strong negative correlation with sleep quality, while sleep duration and quality move together.

<p align="center"><img src="images/correlation_heatmap.png" width="70%"></p>

## Part 2: Data warehouse & OLAP cube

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

- **ETL:** CSV → staging table → dimensions loaded with `SELECT DISTINCT` → fact table built by joining each row to its surrogate keys.
- **Fact table:** `fact_salud_sueno`, with 8 numeric measures per person.
- **Dimensions:** gender, occupation, BMI category, sleep disorder and sleep-quality score.
- **Cube:** `Cubo Sleep Health` (SSAS), explored from Excel.

### Findings from the cube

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
notebooks/
  sleep_health_umap_kmeans.ipynb   -> UMAP + K-Means, correlations, KNIME screenshots
sql/
  01_create_star_schema.sql        -> DDL for the star schema (SQL Server)
  02_analytical_queries.sql        -> joins, aggregations, CTE and window function
  03_load_from_staging.sql         -> ETL from the staging table into the star schema
ssas-cube/                         -> Visual Studio SSAS project (data source, DSV, dimensions, cube)
analysis/
  sleep_health_cube_analysis.xlsx  -> PivotTables connected to the cube
docs/
  informe_final_sleep_health.pdf   -> full written report (Spanish)
  presentacion_sleep_health.pdf    -> class presentation (Spanish)
images/                            -> charts used in this README
```

## How to run

1. Download `Sleep_health_and_lifestyle_dataset.csv` from Kaggle.
2. **Clustering:** `pip install pandas numpy matplotlib seaborn plotly umap-learn scikit-learn` and open the notebook.
3. **Data warehouse:** run `sql/01_create_star_schema.sql`, import the CSV into `stg_sleep_health`, then run `sql/03_load_from_staging.sql`.
4. **Cube:** open `ssas-cube/CuboSleepHealth.slnx` in Visual Studio (Analysis Services extension). The data source points to `localhost`. Deploy, process and connect Excel (Data → From Analysis Services).

---
Team project for the Database II course at Universidad Internacional de las Américas (UIA), Costa Rica, by Jose Daniel Alvarado Reyes, Melanny Montealto Mejía and Tare Ismael Blanco Gutiérrez.
