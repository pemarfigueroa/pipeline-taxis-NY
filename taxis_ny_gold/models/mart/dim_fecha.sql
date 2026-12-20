WITH fechas AS (
    SELECT UNNEST(generate_series(DATE '2025-01-01', DATE '2025-03-31', INTERVAL 1 DAY))::DATE AS fecha
)
SELECT
    fecha,
    EXTRACT(YEAR FROM fecha)::INTEGER AS anio,
    EXTRACT(MONTH FROM fecha)::INTEGER AS mes,
    EXTRACT(DAY FROM fecha)::INTEGER AS dia,
    STRFTIME(fecha, '%A') AS dia_semana,
    CASE WHEN EXTRACT(ISODOW FROM fecha) IN (6, 7) THEN TRUE ELSE FALSE END AS es_fin_semana
FROM fechas