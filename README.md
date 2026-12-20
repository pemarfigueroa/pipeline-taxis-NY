# pipeline-taxis-NY
Proyecto personal de estudio, usando datos de Taxis amarillos de New York.

## .gitignore
Se define que ni datos ni archivos duckdb se versionan.

## Proceso de extraccion Data Taxi Amarillo a Bronze
En este proceso se extrae la data desde el origen, y se almacena en sus respectivas carpetas usando Particionamiento HIVE.

** Ejecución **
- `python src/01-extraer.py 2025 1` \
   Resultado: el archivo del periodo 202501 tiene 3475226 lineas.
- `python src/01-extraer.py 2025 2` \
   Resultado: el archivo del periodo 202502 tiene 3577543 lineas.
- `python src/01-extraer.py 2025 3` \
   Resultado: el archivo del periodo 202503 tiene 4145257 lineas.

## Proceso de extraccion de Datos de Taxi_Zone.
Se extraen los datos de la tabla lookup de Taxi_zone que viene en csv, y se almacena en la carpeta lookup dentro de Data.

** Ejecución **
- `python src/01b-extraer_taxi_zone.py` \
   Respuesta: el archivo lookup de Taxi_Zone tiene 265 lineas

### Imagenes Datos en Bronze

![Datos en Bronze](img/Paso_01_extraccion_bronze.png)

## Proceso de Validación de los datos en archivos Bronze
Proceso que realiza la validacion y limpieza de los datos del archivo en bronze.

Solicitud recibida de validacion de registros:

| Código | Regla de rechazo                          |
|:------:|:------------------------------------------|
| V01    | La fecha de inicio no corresponde al mes del archivo |
| V02    | La fecha de fin es anterior o igual a la de inicio |
| V03    | El viaje dura más de 24 horas |
| V04    | Distancia menor o igual a cero |
| V05    | Tarifa (fare_amount) o total (total_amount) negativos |
| V06    | Zona de origen o destino que no existe en la tabla de zonas |
| V07    | Forma de pago fuera de los códigos del diccionario |
| V08    | Pasajeros igual a cero |
| V09    | Registro duplicado exacto: se acepta uno, el resto se rechaza |

** Ejecución del proceso **
- `python src/02-validar-origen.py 2025 1` \
   Resultado: 
   - El Archivo origen yellow_tripdata_2025-01.parquet tiene 3475226 registros, Registros Ok: 3229420, Registros Rechazados: 245806.

   Detalle cod_rechazo: \

| cod_rechazo | cant_registros |
|:-----------:|---------------:|
| V01         |             22 |
| V02         |           2051 |
| V03         |             20 |
| V04         |          90196 |
| V05         |         129866 |
| V08         |          23651 |

- `python src/02-validar-origen.py 2025 2`
   Resultado:
   - El Archivo origen yellow_tripdata_2025-02.parquet tiene 3577543 registros, Registros Ok: 3285841, Registros Rechazados: 291702.

   Detalle por cod_rechazo: \

| cod_rechazo | cant_registros |
|:-----------:|---------------:|
| V01         |             31 |
| V02         |           5164 |
| V03         |             16 |
| V04         |          99098 |
| V05         |         166367 |
| V08         |          21026 |

- `python src/02-validar-origen.py 2025 3`
   Resultado:
   - El Archivo origen yellow_tripdata_2025-03.parquet tiene 4145257 registros, Registros Ok: 3806372, Registros Rechazados: 338885.

   Detalle por cod_rechazo: \

| cod_rechazo | cant_registros |
|:-----------:|---------------:|
| V01         |             33 |
| V02         |          22280 |
| V03         |             11 |
| V04         |         102960 |
| V05         |         192208 |
| V08         |          21393 |

## Imagenes de Validación a Silver

![Datos en Silver](img/Paso_02_Validacion_y_Silver.png)

### Información Adicional de Validaciones.
Se detectaron diferencias grandes entre los registros rechazados principalmente comparando enero 2025 y marzo 2025, lo que se puede indicar de esto es:

- Para el código de rechazo V02, la máxima diferencia la tiene el Operador con ID 7, con una diferencia entre enero y marzo de un 1086%.
- Para el código de rechazo V05, la máxima diferencia la tiene el Operador con Id 2, con una diferencia entre enero y marzo de un 148%.

# Proceso de Datos en Gold.

Una vez instalado dbt + DuckDB, se procede a limpiar las carpetas que no se usan.

## Creación de Seed

Se crean en la carpeta `./taxis_ny_gold/seeds` los archivos maestros de formas de pago y tarifa, ambos como archivos csv separados por coma. 

Se ejecutan los siguientes comandos para crear estas tablas en DuckDB.

```
dbt debug
dbt seed
```

Luego se modifica el archivo `taxis_ny_gold/dbt_project.yml` con lo siguiente:

```
models:
  taxis_ny_gold:
    staging:
      +materialized: view
    marts:
      +materialized: table
```

Luego se crean las 4 dimensiones, en `taxis_ny_gold/models/marts/`.

 - `dim_fecha`
 - `dim_forma_pago`
 - `dim_tarifa`
 - `dim_zona`: tiene doble rol, ya sea para origen como para destino.


Agregamos la parametrización en el archivo `taxis_ny_gold/dbt_project.yml` antes de `models`

```
vars:
  anio: 2025
  mes: 1
```

Luego creamos el archivo `stg_viajes.sql` en el `staging` que lee la informacion correspondiente desde los archivos parquet en silver.

A continuación se crea la tabla `fct_viajes` y la tabla `mart_viajes_diarios_zona`.

Se ejecuta los 3 meses de la siguiente forma:

```
dbt run --vars '{"anio": 2025, "mes": 1}'
dbt run --vars '{"anio": 2025, "mes": 2}'
dbt run --vars '{"anio": 2025, "mes": 3}'
```

## Preparación de validaciones

Se crea el archivo `taxis_ny_gold/models/marts/schema.yml`, en el cual se configuran todas las pruebas de calidad, en total son 21 pruebas.

una vez creado se ejecutan las pruebas con:

`dbt test`

Y nos entrega como resultado final:

![Resultado Test de Calidad](img/Modelo_Estrella_Resultado_tests_de_Calidad.png)


#### Por el momento estos son los modulos que se requieren instalar

- `pip install requests`
- `pip install pandas pyarrow`
- `pip install dbt-duckdb`

