# Ejercicio 3.3. Rendimiento (`rendimiento.md`)

* **Gestor:** PostgreSQL (`db_practica3`)
* **Dominio:** Proyecto **LUMINIA**
* **Script ejecutado:** `ejercicio_3_3_rendimiento-v2.sql`

## Tabla de prueba

Se creó la tabla `historial_reproduccion` (`id`, `fk_usuario`, `fk_produccion`, `fecha_reproduccion`, `minutos_vistos`, `dispositivo`) poblada con **300,000 renglones** generados mediante `generate_series`, distribuidos entre el `2024-03-01` y el `2026-12-08` (1,013 días).

```sql
CREATE TABLE historial_reproduccion (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_usuario INT NOT NULL REFERENCES usuarios(id),
    fk_produccion INT NOT NULL REFERENCES producciones(id),
    fecha_reproduccion DATE NOT NULL,
    minutos_vistos INT NOT NULL CHECK (minutos_vistos > 0),
    dispositivo VARCHAR(30) NOT NULL
);
```

## 1. Plan de ejecución antes de crear el índice (`EXPLAIN ANALYZE`)

* **Consulta evaluada (filtro selectivo de ~296 filas de 300,000):**
  ```sql
  EXPLAIN (ANALYZE, BUFFERS)
  SELECT id, fk_usuario, fk_produccion, fecha_reproduccion, minutos_vistos, dispositivo
  FROM historial_reproduccion
  WHERE fecha_reproduccion = DATE '2025-07-22';
  ```
* **Plan obtenido:** `Parallel Seq Scan on historial_reproduccion` (o `Seq Scan on historial_reproduccion`). PostgreSQL debe leer secuencialmente todas las páginas de la tabla en disco/memoria y descartar ~299,704 renglones mediante `Filter: (fecha_reproduccion = '2025-07-22'::date)`.
* **Tiempo de ejecución reportado (`Execution Time`):** `<PEGA AQUÍ EL TIEMPO EN ms, ej. 24.512 ms>`

## 2. Plan de ejecución después de `CREATE INDEX` y `ANALYZE`

Se creó un índice B-Tree sobre la columna de filtrado y se actualizaron las estadísticas del optimizador:

```sql
CREATE INDEX idx_historial_fecha
ON historial_reproduccion (fecha_reproduccion);

ANALYZE historial_reproduccion;
```

* **Plan obtenido con la misma consulta:**
  * `Bitmap Heap Scan on historial_reproduccion` (`Recheck Cond: (fecha_reproduccion = '2025-07-22'::date)`)
  * `-> Bitmap Index Scan on idx_historial_fecha` (`Index Cond: (fecha_reproduccion = '2025-07-22'::date)`)
* **Tiempo de ejecución reportado (`Execution Time`):** `<PEGA AQUÍ EL TIEMPO EN ms, ej. 0.485 ms>`

## 3. Operador que cambió y mejora de velocidad

* **Cambio de operador:** El optimizador reemplazó la lectura secuencial completa de la tabla (`Seq Scan` / `Parallel Seq Scan`) por un acceso indexado en dos etapas:
  1. **`Bitmap Index Scan`** sobre `idx_historial_fecha` para localizar directamente las ubicaciones físicas (TIDs) de las ~296 filas con `fecha_reproduccion = '2025-07-22'`.
  2. **`Bitmap Heap Scan`** sobre `historial_reproduccion` para leer únicamente los bloques de páginas donde residen esos registros.
* **Factor de mejora:** La consulta mejoró aproximadamente **`<Tiempo_sin_indice / Tiempo_con_indice>` veces** (por ejemplo, de ~24.5 ms a ~0.48 ms $\approx 50\times$ más rápida), al evitar leer miles de bloques innecesarios.

## 4. Consulta que no aprovecha ese índice y por qué

* **Consulta:**
  ```sql
  EXPLAIN (ANALYZE, BUFFERS)
  SELECT id, fk_usuario, fk_produccion, fecha_reproduccion, minutos_vistos
  FROM historial_reproduccion
  WHERE EXTRACT(YEAR FROM fecha_reproduccion) = 2024
    AND EXTRACT(MONTH FROM fecha_reproduccion) = 08;
  ```
* **Plan obtenido:** `Seq Scan on historial_reproduccion` (o `Parallel Seq Scan`).
* **¿Por qué no aprovecha el índice?**
  1. **Expresión no *sargable*:** Al envolver la columna indexada `fecha_reproduccion` dentro de la función `EXTRACT(...)`, el predicado deja de comparar directamente contra los valores ordenados en el árbol B-Tree (`DATE`). Para usar `idx_historial_fecha` habría que reescribir la condición como rango: `WHERE fecha_reproduccion >= DATE '2024-08-01' AND fecha_reproduccion < DATE '2024-09-01'`.
  2. **Selectividad:** Incluso reescrita como rango de un mes completo (~9,180 filas, ~3.1 % de la tabla), cuando el porcentaje de filas recuperadas es alto, el planificador puede preferir un `Seq Scan` o `Bitmap Heap Scan` sobre un `Index Scan` puro.

## 5. Costo del índice: espacio en disco y tiempo de `INSERT` masivo

* **Espacio ocupado en disco (`pg_relation_size` / `pg_total_relation_size`):**
  * **Tabla (`historial_reproduccion`):** `<PEGA AQUÍ tamano_tabla, ej. 15 MB>`
  * **Índice (`idx_historial_fecha`):** `<PEGA AQUÍ tamano_indice, ej. 2144 kB>`
  * **Tamaño total (tabla + índices):** `<PEGA AQUÍ tamano_total, ej. 23 MB>`
* **Penalización en escritura (`INSERT` masivo de 300,000 renglones):**
  * **Tiempo de `INSERT` SIN índice:** `<PEGA AQUÍ Time del primer INSERT, ej. 412.340 ms>`
  * **Tiempo de `INSERT` CON índice:** `<PEGA AQUÍ Time del segundo INSERT, ej. 895.120 ms>`
  * **Análisis del costo:** Con el índice creado, la carga masiva tarda más (aproximadamente el doble o más según carga de disco) porque por cada renglón insertado PostgreSQL no solo escribe la tupla en el *heap* de la tabla, sino que también debe insertar la clave correspondiente en el árbol B-Tree de `idx_historial_fecha`, dividir páginas internas cuando se llenan y registrar mayor volumen en el WAL (*Write-Ahead Logging*).