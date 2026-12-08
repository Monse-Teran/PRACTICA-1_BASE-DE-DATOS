# Ejercicio 2.2. Vistas

## 1. Vista de reporte (reunión de tres o más tablas)

```sql
CREATE OR REPLACE VIEW vista_reporte_producciones AS
SELECT
    pr.id AS id_produccion,
    pr.titulo AS produccion,
    pr.tipo_produccion,
    pr.genero,
    pr.anio_estreno,
    o.titulo AS obra_original,
    o.tipo_obra,
    o.anio_publicacion AS anio_obra,
    a.nombre AS autor,
    a.nacionalidad AS nacionalidad_autor
FROM producciones pr
LEFT JOIN obras o
    ON pr.fk_obra = o.id
LEFT JOIN obra_autor oa
    ON o.id = oa.fk_obra
LEFT JOIN autores a
    ON oa.fk_autor = a.id;

-- Consulta de verificacion de la vista de reporte:
SELECT * FROM vista_reporte_producciones;
```
**EVIDENCIA
<img width="1880" height="971" alt="image" src="https://github.com/user-attachments/assets/b4a622b9-5d28-49c1-998f-f1afc25b51fe" />

## 2. VISTA DE SEGURIDAD (Omite columnas sensibles + control de permisos)
```sql
CREATE OR REPLACE VIEW vista_usuarios_segura AS
SELECT
    u.id,
    u.nombre,
    u.apellido_paterno,
    u.apellido_materno,
    u.correo,
    u.fk_tipo_usuario,
    tu.descripcion AS tipo_usuario,
    tu.paga
FROM usuarios u
JOIN tipo_usuario tu
    ON u.fk_tipo_usuario = tu.id;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta_p4') THEN
        CREATE ROLE rol_consulta_p4 LOGIN PASSWORD 'practica4_pass';
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO rol_consulta_p4;
GRANT SELECT ON vista_usuarios_segura TO rol_consulta_p4;

SET ROLE rol_consulta_p4;


SELECT id, nombre, correo, tipo_usuario FROM vista_usuarios_segura;

-- SELECT * FROM usuarios;

RESET ROLE;
```
**Evidencia
<img width="1403" height="410" alt="image" src="https://github.com/user-attachments/assets/ea48f370-eb1e-40f0-95ee-ea8bb4d75ffe" />

**3. VISTA CON INTENTO DE UPDATE Y ANALISIS DEL GESTOR
```sql
CREATE OR REPLACE VIEW vista_resumen_resenias AS
SELECT
    pr.id AS id_produccion,
    pr.titulo,
    COUNT(r.id) AS total_resenias,
    ROUND(AVG(r.calificacion), 2) AS promedio_calificacion
FROM producciones pr
LEFT JOIN resenias r
    ON pr.id = r.fk_produccion
GROUP BY pr.id, pr.titulo;

UPDATE vista_resumen_resenias
SET titulo = 'Nuevo Titulo Prueba'
WHERE id_produccion = 1;
```
<img width="1588" height="517" alt="image" src="https://github.com/user-attachments/assets/283f16a4-2811-4bb5-a9fa-6c88ff09f49a" />
/*
DOCUMENTACION SOBRE ACTUALIZABILIDAD EN POSTGRESQL:
- ¿La acepta PostgreSQL como actualizable?
  No. PostgreSQL rechaza el UPDATE con el error:
  ERROR: cannot update view "vista_resumen_resenias"

- ¿Por que?
  En PostgreSQL, una vista solo es automaticamente actualizable cuando tiene
  una unica entrada en la clausula FROM (tabla base u otra vista actualizable)
  y no contiene GROUP BY, funciones de agregado (COUNT, AVG, SUM), DISTINCT,
  HAVING, LIMIT/OFFSET, funciones ventana ni operadores de conjunto (UNION,
  INTERSECT, EXCEPT). Al combinar JOIN, GROUP BY y agregaciones, cada fila
  representa un resumen agrupado sin correspondencia univoca con una fila
  editable de 'producciones', por lo que requeriria un trigger INSTEAD OF UPDATE.
*/
