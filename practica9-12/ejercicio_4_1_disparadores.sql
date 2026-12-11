

-- 1. SINCRONIZACION INICIAL 
-- Recalcula grupos.inscritos con el conteo real de inscripciones existentes
UPDATE grupos g
SET inscritos = COALESCE(sub.total_real, 0)
FROM (
    SELECT id_grupo, COUNT(*) AS total_real
    FROM inscripciones
    GROUP BY id_grupo
) sub
WHERE g.id_grupo = sub.id_grupo;

-- Si existen grupos sin filas en inscripciones, asegurar que queden en 0
UPDATE grupos
SET inscritos = 0
WHERE id_grupo NOT IN (
    SELECT DISTINCT id_grupo FROM inscripciones
);

-- Verificar que ningun grupo este descuadrado tras el recalculo inicial
SELECT
    g.id_grupo,
    g.codigo_asignatura,
    g.numero_grupo,
    g.inscritos AS inscritos_columna,
    COUNT(i.id_inscripcion) AS inscritos_reales
FROM grupos g
LEFT JOIN inscripciones i ON g.id_grupo = i.id_grupo
GROUP BY g.id_grupo, g.codigo_asignatura, g.numero_grupo, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);

-- ============================================================================
-- 2. DISPARADOR PARA MANTENER AL DIA grupos.inscritos
-- ============================================================================
CREATE OR REPLACE FUNCTION fn_sync_grupos_inscritos()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE grupos
        SET inscritos = inscritos + 1
        WHERE id_grupo = NEW.id_grupo;
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.id_grupo IS DISTINCT FROM OLD.id_grupo THEN
            UPDATE grupos
            SET inscritos = inscritos - 1
            WHERE id_grupo = OLD.id_grupo;

            UPDATE grupos
            SET inscritos = inscritos + 1
            WHERE id_grupo = NEW.id_grupo;
        END IF;
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        UPDATE grupos
        SET inscritos = inscritos - 1
        WHERE id_grupo = OLD.id_grupo;
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_sync_grupos_inscritos ON inscripciones;

CREATE TRIGGER trg_sync_grupos_inscritos
AFTER INSERT OR UPDATE OF id_grupo OR DELETE ON inscripciones
FOR EACH ROW
EXECUTE FUNCTION fn_sync_grupos_inscritos();

-- ============================================================================
-- 3. PRUEBA DE LAS TRES OPERACIONES Y COMPROBACION DE CUADRE
-- ============================================================================

-- A) ALTA DE UNA INSCRIPCION (estudiante 2024-001 en grupo 2: CS101-B)
INSERT INTO inscripciones (
    matricula_estudiante, id_grupo, fecha_inscripcion, estado
) VALUES (
    '2024-001', 2, DATE '2024-08-20', 'Cursando'
);

SELECT
    g.id_grupo,
    g.codigo_asignatura,
    g.numero_grupo,
    g.inscritos AS inscritos_columna,
    COUNT(i.id_inscripcion) AS inscritos_reales
FROM grupos g
LEFT JOIN inscripciones i ON g.id_grupo = i.id_grupo
GROUP BY g.id_grupo, g.codigo_asignatura, g.numero_grupo, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);

-- B) CAMBIO DE GRUPO (mover esa inscripcion del grupo 2 al grupo 3: CS102-A)
UPDATE inscripciones
SET id_grupo = 3
WHERE matricula_estudiante = '2024-001'
  AND id_grupo = 2;

SELECT
    g.id_grupo,
    g.codigo_asignatura,
    g.numero_grupo,
    g.inscritos AS inscritos_columna,
    COUNT(i.id_inscripcion) AS inscritos_reales
FROM grupos g
LEFT JOIN inscripciones i ON g.id_grupo = i.id_grupo
GROUP BY g.id_grupo, g.codigo_asignatura, g.numero_grupo, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);

-- C) BAJA DE UNA INSCRIPCION (eliminar la inscripcion de prueba en grupo 3)
DELETE FROM inscripciones
WHERE matricula_estudiante = '2024-001'
  AND id_grupo = 3;

SELECT
    g.id_grupo,
    g.codigo_asignatura,
    g.numero_grupo,
    g.inscritos AS inscritos_columna,
    COUNT(i.id_inscripcion) AS inscritos_reales
FROM grupos g
LEFT JOIN inscripciones i ON g.id_grupo = i.id_grupo
GROUP BY g.id_grupo, g.codigo_asignatura, g.numero_grupo, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);

-- ============================================================================
-- 4. REPETICION DEL EXPERIMENTO D DE LA PRACTICA 5.1 (BORRAR UN ESTUDIANTE)
-- ============================================================================
SELECT g.id_grupo, g.codigo_asignatura, g.numero_grupo, g.inscritos
FROM grupos g
WHERE g.id_grupo IN (
    SELECT id_grupo FROM inscripciones WHERE matricula_estudiante = '2024-002'
)
ORDER BY g.id_grupo;

DELETE FROM estudiantes
WHERE matricula = '2024-002';

SELECT
    g.id_grupo,
    g.codigo_asignatura,
    g.numero_grupo,
    g.inscritos AS inscritos_columna,
    COUNT(i.id_inscripcion) AS inscritos_reales
FROM grupos g
LEFT JOIN inscripciones i ON g.id_grupo = i.id_grupo
GROUP BY g.id_grupo, g.codigo_asignatura, g.numero_grupo, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);
