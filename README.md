# 🚲 Caso de Estudio: ¿Cómo convertir usuarios casuales de Cyclistic en miembros anuales?

**Autor:** Javier Tejos  
**Certificación:** Google Data Analytics Professional Certificate  
**Herramientas:** Google BigQuery SQL  Microsoft Excel  Tableau Public  
**Fuente de datos:** Divvy Trip Data (diciembre 2025 – noviembre 2026)

---

##  Resumen del Proyecto

Este caso de estudio analiza más de 4,2 millones de viajes limpios del sistema de bicicletas compartidas Cyclistic en Chicago, con el objetivo de identificar las diferencias de comportamiento entre usuarios casuales y miembros anuales.Dando estrategias basadas en datos para aumentar la rentabilidad de la compañía.

Además de la campaña principal de conversión al plan anual, el análisis derivó en una propuesta de negocio adicional: un Plan Anual Recreativo (viernes a domingo) diseñado específicamente para capturar la demanda turística de fin de semana sin canibalizar las membresías actuales.

---

## 🧭 Proceso de Análisis (6 Fases)

### 1. Preguntar (*Ask*)
* **Problema de negocio:** Aumentar la rentabilidad de Cyclistic convirtiendo usuarios casuales en miembros anuales.
* **Tarea empresarial:** Analizar los datos históricos de viajes para descubrir cómo usan las bicicletas ambos perfiles de cliente.
* **Stakeholders:** Equipo ejecutivo de Cyclistic, Lily Moreno (Directora de Marketing) y equipo analítico de marketing.

### 2. Preparar (*Prepare*)
* **Fuente:** Repositorio público oficial de **Divvy Trip Data** (12 archivos CSV mensuales, desde diciembre de 2025 hasta noviembre de 2026).
* **Calidad y privacidad:** Datos que cumplen los criterios ROCCC (*Reliable, Original, Comprehensive, Current, Cited*), bajo licencia pública y previamente anonimizados.
* **Limitaciones:** La anonimización impide rastrear viajes repetidos de una misma persona; se identificaron registros con estaciones nulas y duraciones atípicas.

### 3. Procesar (*Process*)
* **Herramienta elegida:** **Google BigQuery SQL**.
* **Integración:** Unión de los 12 meses (`UNION ALL`) en la tabla `full_viajes`, aplicando `CAST(ride_id AS STRING)` en octubre y noviembre de 2026 para resolver incompatibilidades en tipo de dato.
* **Auditoría y limpieza** (ver archivo [`cyclistic_limpieza_y_analisis.sql`](./cyclistic_limpieza_y_analisis.sql)):
  * **35** `ride_id` duplicados → eliminados con `QUALIFY ROW_NUMBER() OVER(PARTITION BY ride_id ORDER BY started_at) = 1`.
  * **1.305.595** nulos en `start_station_name` y **1.371.519** nulos en `end_station_name` → excluidos.
  * **159.281** viajes `< 1 min`, **2.253** con duración `<= 0` y **5.053** viajes `> 24 h` → excluidos.
* **Resultado:** Tabla `full_viajes_limpia` validada con **4.215.320 filas limpias** y nuevas columnas temporales (`ride_length_minutes`, `day_of_week`, `month`, `start_hour`).

### 4. Analizar (*Analyze*)
Consultas exploratorias ejecutadas en BigQuery SQL y consolidadas en [`Cyclistic_Fase4_Analyze_Ordenado.xlsx`](./Cyclistic_Fase4_Analyze_Ordenado.xlsx):
* **Dos perfiles claros de uso:** Los miembros concentran el **76,98%** de sus viajes en días hábiles, mientras que los casuales realizan el **37,56%** los fines de semana (vs. **23,02%** de los miembros).
* **Duración de viaje en fines de semana:** Los casuales realizan recorridos mucho más largos los sábados (**22,6 min**) y domingos (**22,8 min**) que los miembros (**~13,5 min**).
* **Segmento laboral convertible:** El **37,19%** de los viajes casuales entre semana ocurre en horario laboral, replicando los picos de entrada (**7:00–8:00 AM**) y salida (**16:00–18:00 PM**) de los miembros.
* **Estacionalidad:** El uso se dispara desde **abril–mayo**, alcanza su punto máximo en **julio–agosto** (**86.390** viajes casuales de fin de semana en agosto) y cae drásticamente en invierno.
* **Concentración geográfica:**
  * *Horario laboral:* 10 estaciones clave concentran **30.283** viajes casuales (lideradas por *Navy Pier* con 7.625, *DuSable Lake Shore Dr & Monroe St* con 3.827 y *Michigan Ave & Oak St* con 3.256).
  * *Fines de semana:* 10 puntos turísticos reúnen **178.082** viajes casuales (**12,27%** del volumen casual), con duraciones promedio de **25,3 a 33,3 minutos**.

### 5. Compartir (*Share*)
Visualizaciones y *stories* interactivas publicadas directamente en **Tableau Public**:
* 📊 **Dashboard 1 (Estrategia principal — ¿Cómo convertir clientes casuales en anuales?):** [Ver presentación en Tableau Public](https://public.tableau.com/app/profile/javier.tejos/viz/proyectoanalisiscyclistic/Historia1)
* 📊 **Dashboard 2 (Propuesta adicional — Plan anual recreativo):** [Ver presentación en Tableau Public](https://public.tableau.com/app/profile/javier.tejos/viz/propuestaanalisiscyclistic/Historia1)

### 6. Actuar (*Act*) — Recomendaciones de Negocio
1. **Campaña de conversión al plan anual (ventana abril–mayo):** Enfocar descuentos de primer año y códigos QR en las **10 estaciones con mayor tráfico laboral** antes del alza de temporada alta.
2. **Propuesta de Plan Anual Recreativo (viernes a domingo):** Crear una membresía restringida a fines de semana para capturar al segmento turístico que no utiliza el servicio para ir a la oficina.
   * *Mitigación de riesgo:* Permitir la contratación solo a usuarios sin historial de plan anual y mantener la tarifa casual durante días hábiles para evitar que miembros actuales bajen de categoría.

---

## 📂 Estructura del Repositorio

| Archivo | Descripción |
| :--- | :--- |
| [`cyclistic_limpieza_y_analisis.sql`](./cyclistic Limpieza y analisis.sql) | Script SQL completo con los 16 bloques finales de integración, limpieza y análisis en BigQuery. |
| [`Cyclistic_Fases_1_a_3_Ordenado.xlsx`](./Cyclistic Fases 1-3.xlsx) | Documentación estructurada de las fases *Ask*, *Prepare* y *Process*, incluyendo el registro de anomalías. |
| [`Cyclistic_Fase4_Analyze_Ordenado.xlsx`](./Cyclistic Fase 4.xlsx) | Tablas resumen del análisis (días de semana, horas de inicio, estacionalidad y top de estaciones). |
| [`Como convertir clientes casuales a anuales.pdf`](./Como%20convertir%20clientes%20casuales%20a%20anuales.pdf) | Respaldo en PDF de la presentación principal. |
| [`Propuesta plan recreativo.pdf`](./Propuesta%20plan%20recreativo.pdf) | Respaldo en PDF de la propuesta adicional: Plan Anual Recreativo de fin de semana. |

---

## 🔗 Portafolio
* **Tableau Public:** [Ver todas mis visualizaciones](https://public.tableau.com/app/profile/javier.tejos/vizzes)
