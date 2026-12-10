-- ============================================================================
-- EJERCICIO 3.3: RENDIMIENTO E INDICES EN POSTGRESQL (ESQUEMA LUMINIA)
-- Base de datos: db_practica3
-- ============================================================================


DROP TABLE IF EXISTS historial_reproduccion CASCADE;

-- 1. Crear tabla del dominio LUMINIA para registrar reproducciones (300,000 filas)
CREATE TABLE historial_reproduccion (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_usuario INT NOT NULL REFERENCES usuarios(id),
    fk_produccion INT NOT NULL REFERENCES producciones(id),
    fecha_reproduccion DATE NOT NULL,
    minutos_vistos INT NOT NULL CHECK (minutos_vistos > 0),
    dispositivo VARCHAR(30) NOT NULL
);

-- 2. Medir INSERT masivo SIN indice (300,000 renglones)
INSERT INTO historial_reproduccion (
    fk_usuario,
    fk_produccion,
    fecha_reproduccion,
    minutos_vistos,
    dispositivo
)
SELECT
    (g % 6) + 1 AS fk_usuario,
    (g % 10) + 1 AS fk_produccion,
    DATE '2025-01-01' + (g % 700) AS fecha_reproduccion,
    (g % 150) + 1 AS minutos_vistos,
    CASE (g % 4)
        WHEN 0 THEN 'Web'
        WHEN 1 THEN 'Smart TV'
        WHEN 2 THEN 'Android'
        ELSE 'iOS'
    END AS dispositivo
FROM generate_series(1, 300000) AS g;

-- Actualizar estadisticas antes de medir el plan sin indice
ANALYZE historial_reproduccion;

-- ============================================================================
-- PASO 1: PLAN DE EJECUCION REAL ANTES DE CREAR EL INDICE (Seq Scan)
-- Filtro selectivo: reproducciones de un dia especifico (~429 filas de 300,000)
-- ============================================================================
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, fk_usuario, fk_produccion, fecha_reproduccion, minutos_vistos, dispositivo
FROM historial_reproduccion
WHERE fecha_reproduccion = DATE '2026-11-15';

-- ============================================================================
-- PASO 2: CREAR EL INDICE, ACTUALIZAR ESTADISTICAS Y MEDIR DE NUEVO
-- ============================================================================
CREATE INDEX idx_historial_fecha
ON historial_reproduccion (fecha_reproduccion);

ANALYZE historial_reproduccion;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, fk_usuario, fk_produccion, fecha_reproduccion, minutos_vistos, dispositivo
FROM historial_reproduccion
WHERE fecha_reproduccion = DATE '2026-11-15';

-- ============================================================================
-- PASO 4: CONSULTA QUE NO APROVECHA EL INDICE (Y POR QUE)
-- Caso A: Aplicar una funcion/expresion sobre la columna indexada (no sargable)
-- ============================================================================
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, fk_usuario, fk_produccion, fecha_reproduccion, minutos_vistos
FROM historial_reproduccion
WHERE EXTRACT(YEAR FROM fecha_reproduccion) = 2026
  AND EXTRACT(MONTH FROM fecha_reproduccion) = 11;

-- ============================================================================
-- PASO 5: COSTO EN ESPACIO DEL INDICE Y COSTO EN INSERT MASIVO CON INDICE
-- ============================================================================
SELECT
    pg_size_pretty(pg_relation_size('historial_reproduccion')) AS tamano_tabla,
    pg_size_pretty(pg_relation_size('idx_historial_fecha')) AS tamano_indice,
    pg_size_pretty(pg_total_relation_size('historial_reproduccion')) AS tamano_total;

-- Medir INSERT masivo de 300,000 renglones adicionales CON el indice activo
INSERT INTO historial_reproduccion (
    fk_usuario,
    fk_produccion,
    fecha_reproduccion,
    minutos_vistos,
    dispositivo
)
SELECT
    (g % 6) + 1,
    (g % 10) + 1,
    DATE '2025-01-01' + (g % 700),
    (g % 150) + 1,
    CASE (g % 4)
        WHEN 0 THEN 'Web'
        WHEN 1 THEN 'Smart TV'
        WHEN 2 THEN 'Android'
        ELSE 'iOS'
    END
FROM generate_series(1, 300000) AS g;

\timing off
