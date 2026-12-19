SELECT CAST(id_forma_pago AS INTEGER) AS id_forma_pago,
       desc_forma_pago
  FROM {{ ref('seed_formas_pago') }}