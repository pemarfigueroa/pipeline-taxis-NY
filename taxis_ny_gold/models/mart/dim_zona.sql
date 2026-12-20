SELECT
    CAST(LocationID AS INTEGER) AS id_zona,
    Borough AS distrito,
    Zone AS nombre_zona,
    service_zone AS zona_servicio
FROM read_csv_auto('../data/bronze/lookup/taxi_zone_lookup.csv')