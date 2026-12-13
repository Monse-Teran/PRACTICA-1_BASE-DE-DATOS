
-- EJERCICIO 2.4: EDICION DE VALORES EN LOTE EN TRANSACCION (LUMINIA)
-- Gestor: PostgreSQL (db_practica3)


-- 0. Tabla historica para archivar resenias antiguas
CREATE TABLE IF NOT EXISTS resenias_historico (
    id INT PRIMARY KEY,
    fk_usuario INT NOT NULL,
    fk_produccion INT NOT NULL,
    calificacion INT NOT NULL,
    comentario TEXT NOT NULL,
    fecha_resenia DATE NOT NULL,
    fecha_archivado DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 1. CONTEOS ANTES DE LA TRANSACCION
SELECT 'ANTES - resenias (activas)' AS etapa, COUNT(*) AS total FROM resenias
UNION ALL
SELECT 'ANTES - resenias_historico', COUNT(*) FROM resenias_historico
UNION ALL
SELECT 'ANTES - total combinado',
       (SELECT COUNT(*) FROM resenias) + (SELECT COUNT(*) FROM resenias_historico);

-- 2. TRANSACCION EN LOTE (INSERT SELECT + UPDATE + DELETE CON SUBCONSULTA)
BEGIN;

-- A) INSERT desde consulta: archivar resenias anteriores al 2026-11-12
INSERT INTO resenias_historico (
    id, fk_usuario, fk_produccion, calificacion, comentario, fecha_resenia
)
SELECT
    r.id,
    r.fk_usuario,
    r.fk_produccion,
    r.calificacion,
    r.comentario,
    r.fecha_resenia
FROM resenias r
WHERE r.fecha_resenia < DATE '2026-11-12'
  AND NOT EXISTS (
      SELECT 1
      FROM resenias_historico h
      WHERE h.id = r.id
  );

-- B) UPDATE en lote: etiquetar resenias vigentes (desde 2026-11-12)
UPDATE resenias
SET comentario = '[VIGENTE] ' || comentario
WHERE fecha_resenia >= DATE '2026-11-12'
  AND comentario NOT LIKE '[VIGENTE] %';

-- C) DELETE con subconsulta: borrar de resenias las filas ya respaldadas en historico
DELETE FROM resenias
WHERE id IN (
    SELECT id
    FROM resenias_historico
    WHERE fecha_resenia < DATE '2026-11-12'
);

COMMIT;

-- 3. CONTEOS DESPUES DE LA TRANSACCION
SELECT 'DESPUES - resenias (activas)' AS etapa, COUNT(*) AS total FROM resenias
UNION ALL
SELECT 'DESPUES - resenias_historico', COUNT(*) FROM resenias_historico
UNION ALL
SELECT 'DESPUES - total combinado',
       (SELECT COUNT(*) FROM resenias) + (SELECT COUNT(*) FROM resenias_historico);

-- 4. COMPROBACION DE INTEGRIDAD (SIN PERDIDAS NI DUPLICADOS)

SELECT
    (SELECT COUNT(*) FROM resenias) AS activas,
    (SELECT COUNT(*) FROM resenias_historico) AS historicas,
    (SELECT COUNT(*) FROM resenias) + (SELECT COUNT(*) FROM resenias_historico) AS total_actual,
    (SELECT COUNT(*) FROM resenias r INNER JOIN resenias_historico h ON r.id = h.id) AS duplicados_entre_tablas,
    CASE
        WHEN ((SELECT COUNT(*) FROM resenias) + (SELECT COUNT(*) FROM resenias_historico)) = 15
         AND (SELECT COUNT(*) FROM resenias r INNER JOIN resenias_historico h ON r.id = h.id) = 0
        THEN 'OK: Sin perdidas ni duplicados'
        ELSE 'ERROR: Revisar lote'
    END AS estado_verificacion;