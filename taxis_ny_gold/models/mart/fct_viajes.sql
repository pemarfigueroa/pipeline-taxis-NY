{{
    config(
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key=['anio', 'mes']
    )
}}

SELECT
    anio,
    mes,
    fecha_viaje AS fecha,
    id_zona_origen,
    id_zona_destino,
    id_forma_pago,
    id_tarifa,
    distancia_millas,
    duracion_minutos,
    pasajeros,
    tarifa_base,
    propina,
    peajes,
    monto_total
FROM {{ ref('stg_viajes') }}