WITH origen AS (
    SELECT *
    FROM read_parquet(
        '../data/silver/year={{ var("anio") }}/month={{ var("mes") }}/*.parquet'
    )
)

SELECT
    {{ var("anio") }}::INTEGER AS anio,
    {{ var("mes") }}::INTEGER AS mes,
    CAST(fecha_inicio_taximetro AS DATE) AS fecha_viaje,
    fecha_inicio_taximetro AS fecha_inicio,
    fecha_fin_taximetro AS fecha_fin,
    ROUND(EXTRACT(EPOCH FROM (fecha_fin_taximetro - fecha_inicio_taximetro)) / 60.0, 2) AS duracion_minutos,
    CAST(id_zona_origen AS INTEGER) AS id_zona_origen,
    CAST(id_zona_destino AS INTEGER) AS id_zona_destino,
    COALESCE(CAST(id_final_tarifa AS INTEGER), 99) AS id_tarifa,
    CAST(tipo_pago AS INTEGER) AS id_forma_pago,
    COALESCE(CAST(cant_pasajeros AS INTEGER), -1) AS pasajeros,
    CAST(distancia_viaje AS DOUBLE) AS distancia_millas,
    CAST(tarifa_taximeto AS DOUBLE) AS tarifa_base,
    CAST(monto_propina AS DOUBLE) AS propina,
    CAST(monto_total_peajes AS DOUBLE) AS peajes,
    CAST(monto_total AS DOUBLE) AS monto_total
FROM origen