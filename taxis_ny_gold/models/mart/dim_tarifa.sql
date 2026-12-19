SELECT CAST(id_tarifa AS INTEGER) AS id_tarifa,
       desc_tarifa
  FROM {{ ref('seed_tarifas') }}