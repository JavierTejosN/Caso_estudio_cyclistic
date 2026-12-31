-- =============================================================================
-- CASO DE ESTUDIO: CYCLISTIC (GOOGLE DATA ANALYTICS CERTIFICATE)
-- AUTOR: Javier Tejos
-- HERRAMIENTA: Google BigQuery SQL
-- DATASET: `proyecto-de-prueba-1-506116.proyecto_analisis_cyclistic`
-- DESCRIPCIÓN: Scripts consolidados y depurados de las Fases 3 (Process) y 4 (Analyze)
--              extraídos del historial de BigQuery (INFORMATION_SCHEMA.JOBS).
-- =============================================================================


-- =============================================================================
-- FASE 3: PROCESAR (PROCESS) — INTEGRACIÓN, AUDITORÍA Y LIMPIEZA
-- =============================================================================

-- 1. Unión de los 12 meses de datos (diciembre 2025 a noviembre 2026)
-- Nota: Se aplicó CAST a STRING en ride_id para las tablas 10-26 y 11-26
--       para resolver incompatibilidades de tipo de dato en UNION ALL.
CREATE TABLE `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes AS
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`12-25`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`01-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`02-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`03-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`04-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`05-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`06-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`07-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`08-26`
UNION ALL
SELECT * FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`09-26`
UNION ALL
SELECT
  CAST(ride_id AS STRING) AS ride_id,
  * EXCEPT(ride_id)
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`10-26`
UNION ALL
SELECT
  CAST(ride_id AS STRING) AS ride_id,
  * EXCEPT(ride_id)
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.`11-26`;


-- 2. Auditoría inicial: conteo de duplicados en ride_id
SELECT
  COUNT(DISTINCT ride_id) AS unicos,
  COUNT(*) AS todos
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes;


-- 3. Auditoría inicial: conteo de valores nulos en columnas clave
SELECT
  COUNTIF(start_station_name IS NULL) AS nombre_estacion_inicio,
  COUNTIF(end_station_name IS NULL) AS nombre_estacion_final,
  COUNTIF(started_at IS NULL) AS empezo_en,
  COUNTIF(ended_at IS NULL) AS termino_en,
  COUNTIF(member_casual IS NULL) AS miembro_casual
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes;


-- 4. Auditoría inicial: validación de columnas categóricas
SELECT DISTINCT rideable_type AS tipo_viaje
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes;

SELECT DISTINCT member_casual AS miembro_casual
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes;


-- 5. Auditoría inicial: detección de duraciones atípicas (outliers)
SELECT
  COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, SECOND) < 60) AS menos_de_1_minuto,
  COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, SECOND) <= 0) AS negativos_o_cero,
  COUNTIF(TIMESTAMP_DIFF(ended_at, started_at, SECOND) > 86400) AS mas_de_24_horas
FROM `proyecto-de-prueba-1-506116.proyecto_analisis_cyclistic.full_viajes`;


-- 6. Creación de tabla limpia (full_viajes_limpia) y nuevas variables temporales
-- Filtros: duración entre 60 s (1 min) y 86.400 s (24 h), estaciones no nulas
--          y deduplicación por ride_id mediante ROW_NUMBER().
CREATE TABLE `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia AS
SELECT
  -- Columnas de origen
  ride_id,
  rideable_type,
  started_at,
  ended_at,
  start_station_name,
  end_station_name,
  start_lat,
  start_lng,
  end_lat,
  end_lng,
  member_casual,
  -- Columnas calculadas
  TIMESTAMP_DIFF(ended_at, started_at, SECOND) / 60.0 AS ride_length_minutes,
  EXTRACT(DAYOFWEEK FROM started_at) AS day_of_week_num,
  FORMAT_DATE('%A', DATE(started_at)) AS day_of_week,
  EXTRACT(MONTH FROM started_at) AS month_num,
  FORMAT_DATE('%B', DATE(started_at)) AS month,
  EXTRACT(HOUR FROM started_at) AS start_hour
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes
WHERE
  TIMESTAMP_DIFF(ended_at, started_at, SECOND) >= 60
  AND TIMESTAMP_DIFF(ended_at, started_at, SECOND) <= 86400
  AND start_station_name IS NOT NULL
  AND end_station_name IS NOT NULL
QUALIFY ROW_NUMBER() OVER(PARTITION BY ride_id ORDER BY started_at) = 1;


-- 7. Verificación final de integridad sobre la tabla limpia
SELECT
  COUNT(*) AS todo,
  COUNT(DISTINCT ride_id) AS unicos
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia;

SELECT
  COUNTIF(start_station_name IS NULL) AS start_station_nulls,
  COUNTIF(end_station_name IS NULL) AS end_station_nulls
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia;

SELECT
  MIN(ride_length_minutes) AS minutos_minimos_viaje,
  MAX(ride_length_minutes) AS minutos_maximos_viaje
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia;


-- =============================================================================
-- FASE 4: ANALIZAR (ANALYZE) — CONSULTAS EXPLORATORIAS Y HALLAZGOS
-- =============================================================================

-- 8. Distribución total de viajes por tipo de usuario
SELECT
  member_casual,
  COUNT(*) AS total_viajes,
  ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER(), 2) AS porcentaje
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual;


-- 9. Estadísticas de duración de viaje (mediana, promedio, mínimo y máximo)
SELECT
  member_casual,
  COUNT(*) AS total_viajes,
  ROUND(APPROX_QUANTILES(ride_length_minutes, 100)[OFFSET(50)], 2) AS mediana_duracion,
  ROUND(AVG(ride_length_minutes), 2) AS avg_duracion,
  ROUND(MIN(ride_length_minutes), 2) AS min_duracion,
  ROUND(MAX(ride_length_minutes), 2) AS max_duracion
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual;


-- 10. Revisión de viajes largos (> 5 h y > 10 h) por tipo de usuario
SELECT
  member_casual,
  COUNTIF(ride_length_minutes > 300) AS viajes_mas_300,
  COUNTIF(ride_length_minutes > 600) AS viajes_mas_600,
  ROUND(COUNTIF(ride_length_minutes > 300) * 100.0 / COUNT(*), 3) AS porcentaje
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual;


-- 11. Preferencia por tipo de bicicleta según perfil de usuario
SELECT
  member_casual,
  rideable_type,
  COUNT(*) AS total_viajes,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY member_casual), 2) AS porcentaje
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual, rideable_type;


-- 12. Volumen y duración promedio por día de la semana
SELECT
  member_casual,
  day_of_week_num,
  day_of_week,
  COUNT(*) AS total_viajes,
  ROUND(AVG(ride_length_minutes), 2) AS avg_duracion_viaje
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual, day_of_week_num, day_of_week
ORDER BY member_casual, day_of_week_num DESC;


-- 13. Demanda por hora de inicio diferenciando días hábiles vs. fin de semana
SELECT
  member_casual,
  start_hour,
  CASE
    WHEN day_of_week_num IN (1, 7) THEN 'Fin de semana'
    ELSE 'dia habil'
  END AS tipo_dia,
  COUNT(*) AS total_viajes
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual, start_hour, tipo_dia
ORDER BY member_casual, start_hour, tipo_dia;


-- 14. Estacionalidad mensual (general y por tipo de día)
SELECT
  member_casual,
  month_num,
  month,
  COUNT(*) AS total_viajes
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual, month_num, month
ORDER BY member_casual, month_num;

SELECT
  member_casual,
  month_num,
  month,
  CASE
    WHEN day_of_week_num IN (1, 7) THEN 'fin de semana'
    ELSE 'dia habil'
  END AS tipo_dia,
  COUNT(*) AS total_viajes
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
GROUP BY member_casual, month_num, month, tipo_dia
ORDER BY member_casual, tipo_dia, month_num;


-- 15. Top 10 estaciones de inicio y rutas más frecuentes (usuarios casuales)
SELECT
  start_station_name,
  COUNT(*) AS total_viajes,
  ROUND(AVG(ride_length_minutes), 2) AS avg_duracion
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
WHERE member_casual = 'casual'
GROUP BY start_station_name
ORDER BY total_viajes DESC
LIMIT 10;

SELECT
  start_station_name,
  end_station_name,
  COUNT(*) AS total_viajes,
  ROUND(AVG(ride_length_minutes), 2) AS avg_duracion
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
WHERE member_casual = 'casual'
GROUP BY start_station_name, end_station_name
ORDER BY total_viajes DESC
LIMIT 10;


-- 16. Top 10 estaciones de inicio para usuarios casuales en horario laboral (7-8 AM y 16-18 PM)
SELECT
  start_station_name,
  COUNT(*) AS total_viajes_laborales
FROM `proyecto-de-prueba-1-506116`.proyecto_analisis_cyclistic.full_viajes_limpia
WHERE
  member_casual = 'casual'
  AND start_station_name IS NOT NULL
  AND EXTRACT(DAYOFWEEK FROM started_at) BETWEEN 2 AND 6
  AND (
    EXTRACT(HOUR FROM started_at) IN (7, 8)
    OR EXTRACT(HOUR FROM started_at) IN (16, 17, 18)
  )
GROUP BY start_station_name
ORDER BY total_viajes_laborales DESC
LIMIT 10;
