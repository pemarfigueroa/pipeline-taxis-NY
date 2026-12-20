{{
    config(
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key=['anio', 'mes']
    )
}}

SELECT
    f.anio,
    f.mes,
    f.fecha,
    f.id_zona_origen,
    z.distrito,
    z.nombre_zona,
    COUNT(*) AS cantidad_viajes,
    ROUND(SUM(f.monto_total), 2) AS ingreso_total,
    ROUND(AVG(f.tarifa_base), 2) AS tarifa_promedio,
    ROUND(AVG(f.distancia_millas), 2) AS distancia_promedio,
    ROUND(
        SUM(CASE WHEN f.id_forma_pago = 1 THEN f.propina ELSE 0 END) * 100.0 /
        NULLIF(SUM(CASE WHEN f.id_forma_pago = 1 THEN f.tarifa_base ELSE 0 END), 0),
    2) AS pct_propina_tarjeta
FROM {{ ref('fct_viajes') }} f
LEFT JOIN {{ ref('dim_zona') }} z
    ON f.id_zona_origen = z.id_zona
WHERE f.anio = {{ var("anio") }}
  AND f.mes = {{ var("mes") }}
GROUP BY
    f.anio,
    f.mes,
    f.fecha,
    f.id_zona_origen,
    z.distrito,
    z.nombre_zona