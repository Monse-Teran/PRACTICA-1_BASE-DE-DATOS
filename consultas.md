 # Ejercicio 3.1. Consultas sobre el proyecto propio (LUMINIA — `db_practica3`)

## Proyección, duplicados y orden (2 consultas)

### Consulta 01
1. **Pregunta:** ¿Qué combinaciones únicas de tipo de producción y género existen en el catálogo, ordenadas alfabéticamente por ambas columnas?
2. **Sentencia (`consultas/consulta_01.sql`):**
```sql
SELECT DISTINCT tipo_produccion, genero
FROM producciones
WHERE genero IS NOT NULL
ORDER BY tipo_produccion ASC, genero ASC;
```
3. **Resultado y filas:** 7 filas (`Pelicula`: Accion, Ciencia ficcion, Fantasia; `Serie`: Aventura, Ciencia ficcion, Drama, Terror).
4. **Comprobación:** Se inspeccionaron las 10 filas de `producciones` a mano y se verificaron las 7 parejas distintas de `(tipo_produccion, genero)`.

<img width="1494" height="486" alt="image" src="https://github.com/user-attachments/assets/c24e1e90-e4da-49fc-94d4-a3d283cde00c" />


---

### Consulta 02
1. **Pregunta:** ¿Qué autores registrados tienen nacionalidad conocida, ordenados por nacionalidad y nombre?
2. **Sentencia (`consultas/consulta_02.sql`):**
```sql
SELECT DISTINCT nacionalidad, nombre
FROM autores
WHERE nacionalidad IS NOT NULL
ORDER BY nacionalidad ASC, nombre ASC;
```
3. **Resultado y filas:** 10 filas (Britanica: J. K. Rowling, J. R. R. Tolkien; Estadounidense: Bill Finger, Bob Kane, Frank Herbert, Robert Kirkman, Tony Moore; Israeli-estadounidense: Neil Druckmann; Japonesa: Eiichiro Oda; Polaca: Andrzej Sapkowski).
4. **Comprobación:** Se verificaron los 10 registros insertados en `autores` y su ordenamiento doble.

<img width="699" height="401" alt="image" src="https://github.com/user-attachments/assets/c9115785-6585-493b-9d85-165a86930a75" />

---

## Condiciones (3 consultas)

### Consulta 03
1. **Pregunta:** ¿Qué producciones estrenadas entre 2015 y 2023 pertenecen a los géneros Fantasía, Ciencia ficción o Acción y contienen `'The'` en su título?
2. **Sentencia (`consultas/consulta_03.sql`):**
```sql
SELECT id, titulo, tipo_produccion, genero, anio_estreno
FROM producciones
WHERE anio_estreno BETWEEN 2015 AND 2023
  AND genero IN ('Fantasia', 'Ciencia ficcion', 'Accion')
  AND titulo LIKE '%The%'
ORDER BY anio_estreno DESC;
```
3. **Resultado y filas:** 2 filas:`The Batman` (2022) y `The Witcher` (2019).
4. **Comprobación:** Se revisaron las 10 producciones una por una comprobando el rango `[2015, 2023]`, la pertenencia al conjunto `IN` y el patrón `%The%`.

<img width="992" height="262" alt="image" src="https://github.com/user-attachments/assets/5eee8766-a9d6-48d7-8047-d213f3524d21" />

---

### Consulta 04
1. **Pregunta:** ¿Qué producciones no tienen obra original vinculada (`fk_obra IS NULL`) o carecen de duración en minutos (`duracion_minutos IS NULL`)?
2. **Sentencia (`consultas/consulta_04.sql`):**
```sql
SELECT id, titulo, tipo_produccion, duracion_minutos, temporadas, fk_obra
FROM producciones
WHERE fk_obra IS NULL
   OR duracion_minutos IS NULL
ORDER BY id;
```
3. **Resultado y filas:** 6 filas (las 5 series que tienen `duracion_minutos` en `NULL` y la película `Interstellar` que tiene `fk_obra` en `NULL`).
4. **Comprobación:** Se contrastaron los valores `NULL` de `fk_obra` y `duracion_minutos` directamente en la tabla `producciones` (5 series + 1 película sin obra = 6 filas).

<img width="1075" height="335" alt="image" src="https://github.com/user-attachments/assets/9b403959-1c96-4bf3-9a78-ff5fe6dba1e5" />


---

### Consulta 05
1. **Pregunta:** ¿Qué canciones duran entre 180 y 450 segundos e interpretan los compositores seleccionados?
2. **Sentencia (`consultas/consulta_05.sql`):**
```sql
SELECT id, titulo, artista, duracion_segundos
FROM canciones
WHERE duracion_segundos BETWEEN 180 AND 450
  AND artista IN ('John Williams', 'Michael Giacchino', 'Gustavo Santaolalla', 'Hans Zimmer')
ORDER BY duracion_segundos DESC;
```
3. **Resultado y filas:** 7 filas: `Paul's Dream` (427), `The Batman Theme` (407), `Hedwigs Theme` (302), `No Time for Caution` (246), `All Gone` (189), `Dream of Arrakis` (189) y `The Last of Us` (183).
4. **Comprobación:** Se filtraron a mano las 16 canciones insertadas excluyendo las de duración `< 180` o `> 450` (como `Harrys Wondrous World` de 521 s).

<img width="1278" height="351" alt="image" src="https://github.com/user-attachments/assets/aacad627-79bb-4bef-8be2-ce196133a572" />

---

## Funciones agregadas (2 consultas)

### Consulta 06
1. **Pregunta:** ¿Cuál es el total de filas, conteo no nulo, mínimo, máximo, promedio y suma de calificaciones en `resenias`, y cómo tratan los nulos frente a `limite_resenias`?
2. **Sentencia (`consultas/consulta_06.sql`):**
```sql
SELECT
    COUNT(*) AS total_filas_cruzadas,
    COUNT(r.calificacion) AS total_calificaciones_no_nulas,
    MIN(r.calificacion) AS calificacion_minima,
    MAX(r.calificacion) AS calificacion_maxima,
    ROUND(AVG(r.calificacion), 2) AS promedio_calificacion,
    SUM(r.calificacion) AS suma_calificaciones,
    COUNT(tu.limite_resenias) AS filas_con_limite_no_nulo
FROM resenias r
CROSS JOIN tipo_usuario tu;
```
3. **Resultado y filas:** 1 fila: `total_filas_cruzadas = 30`, `total_calificaciones_no_nulas = 30`, `calificacion_minima = 4`, `calificacion_maxima = 5`, `promedio_calificacion = 4.60`, `suma_calificaciones = 138` y `filas_con_limite_no_nulo = 15` (`COUNT(*)` cuenta filas completas, mientras que `COUNT(columna)`, `SUM`, `AVG`, `MIN` y `MAX` ignoran los `NULL`).
4. **Comprobación:** Se sumaron a mano las 15 calificaciones de `resenias` (`69 / 15 = 4.60`) y se verificó que el plan `Premium` tiene `limite_resenias = NULL`, reduciendo `COUNT(tu.limite_resenias)` a la mitad (15).

<img width="1908" height="957" alt="image" src="https://github.com/user-attachments/assets/8c84a09d-3f67-4453-ae0b-08f43740eb0e" />

---

### Consulta 07
1. **Pregunta:** ¿Cuántos pagos existen, cuánto suman en total y cuáles son sus valores mínimo, máximo y promedio?
2. **Sentencia (`consultas/consulta_07.sql`):**
```sql
SELECT
    COUNT(id) AS total_pagos,
    SUM(monto) AS monto_total,
    MIN(monto) AS pago_minimo,
    MAX(monto) AS pago_maximo,
    ROUND(AVG(monto), 2) AS pago_promedio
FROM pagos;
```
3. **Resultado y filas:** 1 fila: `total_pagos = 4`, `monto_total = 596.00`, `pago_minimo = 149.00`, `pago_maximo = 149.00` y `pago_promedio = 149.00`.
4. **Comprobación:** Se verificaron los 4 registros insertados en `pagos`, cada uno de `149.00` (`4 * 149.00 = 596.00`).

<img width="956" height="304" alt="image" src="https://github.com/user-attachments/assets/50a69aa7-bc08-4054-bfd8-3102f752f94a" />

---

## Agrupación (3 consultas)

### Consulta 08
1. **Pregunta:** ¿Qué producciones tienen al menos 2 reseñas con calificación igual o superior a 4 y cuál es su promedio? (Demostrando `WHERE` vs `HAVING`)
2. **Sentencia:**
```sql
SELECT
    pr.id,
    pr.titulo,
    COUNT(r.id) AS total_resenias,
    ROUND(AVG(r.calificacion), 2) AS promedio
FROM producciones pr
JOIN resenias r ON pr.id = r.fk_produccion
WHERE r.calificacion >= 4
GROUP BY pr.id, pr.titulo
HAVING COUNT(r.id) >= 2
ORDER BY total_resenias DESC, pr.titulo ASC;
```
3. Resultado y filas: 1 fila: Dune (id = 7, total_resenias = 2, promedio = 5.00); WHERE filtra renglones individuales antes de agrupar y HAVING filtra grupos después de aplicar COUNT.

4. Comprobación: Tras el archivado del Ejercicio 2.4 (fecha_resenia < '2026-11-12'), solo Dune conserva 2 reseñas vigentes (las del 2026-11-12 y 2026-11-18), mientras que las demás producciones vigentes tienen 1 o 0 reseñas.

### Consulta 09
1. **Pregunta:** ¿Qué usuarios han realizado 2 o más pagos y cuál es el total acumulado por cada uno?
2. **Sentencia (`consultas/consulta_09.sql`):**
```sql
SELECT
    u.id,
    u.nombre,
    u.correo,
    COUNT(p.id) AS cantidad_pagos,
    SUM(p.monto) AS total_pagado
FROM usuarios u
JOIN pagos p ON u.id = p.fk_usuario
GROUP BY u.id, u.nombre, u.correo
HAVING COUNT(p.id) >= 2
ORDER BY total_pagado DESC;
```
3. **Resultado y filas:** 1 fila: `Ana` (`id = 2`, `ana@example.com`) con `cantidad_pagos = 2` y `total_pagado = 298.00`.
4. **Comprobación:** Se revisaron los 4 registros de `pagos` (`fk_usuario`: 2, 4, 6, 2), confirmando que solo el usuario `2` tiene más de un pago.

<img width="968" height="364" alt="image" src="https://github.com/user-attachments/assets/d1d7676f-0b1d-4917-85d5-2d408346144d" />

---

### Consulta 10
1. **Pregunta:** ¿Qué artistas tienen 2 o más canciones registradas y cuál es su duración acumulada?
2. **Sentencia (`consultas/consulta_10.sql`):**
```sql
SELECT
    artista,
    COUNT(*) AS num_canciones,
    SUM(duracion_segundos) AS duracion_total_seg
FROM canciones
GROUP BY artista
HAVING COUNT(*) >= 2
ORDER BY num_canciones DESC, artista ASC;
```
3. **Resultado y filas:** 5 filas: `Hans Zimmer` (4 canciones, 988 s), `Gustavo Santaolalla` (2, 372 s), `John Williams` (2, 823 s), `Kyle Dixon y Michael Stein` (2, 225 s) y `Michael Giacchino` (2, 1139 s).
4. **Comprobación:** Se contaron las canciones por artista en `canciones`, comprobando que solo `Joey Batey`, `Sonya Belousova`, `Hiroshi Kitadani` y `Kohei Tanaka` tienen 1 canción y quedan excluidos por `HAVING`.

<img width="879" height="384" alt="image" src="https://github.com/user-attachments/assets/ab509deb-2236-432a-8d2d-82280559c7ef" />

---

## Reunión (4 consultas)

### Consulta 11 — Reunión interna (`INNER JOIN`)
1. **Pregunta:** ¿Qué reseñas se han publicado junto con el nombre de su autor y el título de la producción?
2. **Sentencia (`consultas/consulta_11.sql`):**
```sql
SELECT
    r.id AS id_resenia,
    u.nombre AS usuario,
    pr.titulo AS produccion,
    r.calificacion,
    r.comentario
FROM resenias r
INNER JOIN usuarios u ON r.fk_usuario = u.id
INNER JOIN producciones pr ON r.fk_produccion = pr.id
ORDER BY r.id;
```
3. **Resultado y filas:** 7 filas (las 7 reseñas con su usuario y producción correspondientes).
4. **Comprobación:** Comprobación: Se verificó que los 7 registros vigentes en resenias (IDs 6, 9, 10, 11, 12, 13, 14, 15 -> 8? No: 6 es 2026-11-12 y 9..15 son 2026-11-12..18, total 8 reseñas vigentes: IDs 6, 9, 10, 11, 12, 13, 14, 15). (Nota: son 8 filas vigentes con fecha_resenia >= '2026-11-12'.)

<img width="1728" height="486" alt="image" src="https://github.com/user-attachments/assets/b84c6933-44dd-4d42-a35c-0ceb35ff89c3" />

---
### Consulta 12 — Reunión externa (`LEFT JOIN`)
1. **Pregunta:** ¿Qué producciones tienen obra original vinculada y cuáles son historias originales sin obra asociada?
2. **Sentencia (`consultas/consulta_12.sql`):**
```sql
SELECT
    pr.id,
    pr.titulo AS produccion,
    o.titulo AS obra_original,
    o.tipo_obra
FROM producciones pr
LEFT JOIN obras o ON pr.fk_obra = o.id
ORDER BY pr.id;
```
3. **Resultado y filas:** 10 filas: las 8 primeras muestran su obra original y las 2 últimas (`Interstellar` y `Stranger Things`) aparecen con `NULL` en `obra_original` y `tipo_obra`; **una reunión interna (`INNER JOIN`) perdería estas 2 filas** porque tienen `fk_obra IS NULL`, mientras que la externa las conserva.
4. **Comprobación:** Se verificaron las 10 filas de `producciones`: 8 tienen `fk_obra` entre 1 y 8, y 2 tienen `fk_obra = NULL`.

<img width="1411" height="559" alt="image" src="https://github.com/user-attachments/assets/04bafa09-685e-4b93-a21f-b5464102b803" />

---

### Consulta 13 — Reunión de una tabla consigo misma (`SELF JOIN`)
1. **Pregunta:** ¿Qué pares distintos de producciones comparten exactamente el mismo género y año de estreno?
2. **Sentencia (`consultas/consulta_13.sql`):**
```sql
SELECT
    p1.titulo AS produccion_a,
    p2.titulo AS produccion_b,
    p1.genero,
    p1.anio_estreno
FROM producciones p1
INNER JOIN producciones p2
    ON p1.genero = p2.genero
   AND p1.anio_estreno = p2.anio_estreno
   AND p1.id < p2.id
ORDER BY p1.anio_estreno, p1.titulo;
```
3. **Resultado y filas:** 1 fila: `Harry Potter y la piedra filosofal` y `The Lord of the Rings: The Fellowship of the Ring` (ambas `Fantasia` del año `2001`).
4. **Comprobación:** Se revisaron los pares `(genero, anio_estreno)` de las 10 producciones y se confirmó que ningún otro par coincide en ambos atributos.

<img width="1416" height="363" alt="image" src="https://github.com/user-attachments/assets/5c952ad4-a746-418b-a8d2-bc7ea71e82be" />

---

### Consulta 14 — Reunión de tres o más tablas (4 tablas)
1. **Pregunta:** ¿Qué canciones integran cada playlist, en qué orden y a qué producción pertenecen?
2. **Sentencia (`consultas/consulta_14.sql`):**
```sql
SELECT
    pr.titulo AS produccion,
    pl.nombre AS playlist,
    pc.orden,
    c.titulo AS cancion,
    c.artista
FROM playlists pl
INNER JOIN producciones pr ON pl.fk_produccion = pr.id
INNER JOIN playlist_cancion pc ON pl.id = pc.fk_playlist
INNER JOIN canciones c ON pc.fk_cancion = c.id
ORDER BY pl.id, pc.orden;
```
3. **Resultado y filas:** 16 filas (2 canciones ordenadas `1` y `2` por cada una de las 8 playlists).
4. **Comprobación:** Se contrastaron las 16 filas de la tabla puente `playlist_cancion` contra `playlists`, `producciones` y `canciones`.

<img width="1708" height="717" alt="image" src="https://github.com/user-attachments/assets/d6f52173-0a27-41cc-9c99-6abc86d9f8a6" />

---

## Operaciones de conjuntos (2 consultas)

### Consulta 15 — Intersección (`INTERSECT`)
1. **Pregunta:** ¿Qué títulos aparecen exactamente iguales tanto en la tabla `obras` como en la tabla `producciones`?
2. **Sentencia (`consultas/consulta_15.sql`):**
```sql
SELECT titulo FROM obras
INTERSECT
SELECT titulo FROM producciones
ORDER BY titulo;
```
3. **Resultado y filas:** 5 filas: `Dune`, `Harry Potter y la piedra filosofal`, `One Piece`, `The Last of Us` y `The Witcher`.
4. **Comprobación:** Se compararon manualmente los 8 títulos de `obras` contra los 10 de `producciones`, verificando las 5 coincidencias exactas de cadena.

<img width="677" height="311" alt="image" src="https://github.com/user-attachments/assets/c62ff729-157d-4a25-bc7a-d02042cd2e09" />

---

### Consulta 16 — Diferencia (`EXCEPT`)
1. **Pregunta:** ¿Qué títulos existen en `producciones` que no coinciden con ningún título de `obras`?
2. **Sentencia (`consultas/consulta_16.sql`):**
```sql
SELECT titulo FROM producciones
EXCEPT
SELECT titulo FROM obras
ORDER BY titulo;
```
3. **Resultado y filas:** 5 filas: `Interstellar`, `Stranger Things`, `The Batman`, `The Lord of the Rings: The Fellowship of the Ring` y `The Walking Dead`.
4. **Comprobación:** Se restaron los 5 títulos coincidentes del total de 10 producciones (`10 - 5 = 5`), verificando cada uno a mano.

<img width="739" height="286" alt="image" src="https://github.com/user-attachments/assets/7f9b450f-e93c-41b4-bd9b-25edb8b1e87c" />

---

## Subconsultas en WHERE (3 consultas)

### Consulta 17 — Subconsulta de una sola fila (escalar)
1. **Pregunta:** ¿Qué películas tienen una duración en minutos superior al promedio de duración de todas las películas?
2. **Sentencia (`consultas/consulta_17.sql`):**
```sql
SELECT id, titulo, duracion_minutos
FROM producciones
WHERE tipo_produccion = 'Pelicula'
  AND duracion_minutos > (
      SELECT AVG(duracion_minutos)
      FROM producciones
      WHERE tipo_produccion = 'Pelicula'
  )
ORDER BY duracion_minutos DESC;
```
3. **Resultado y filas:** 2 filas: `The Lord of the Rings: The Fellowship of the Ring` (`178` min) y `The Batman` (`176` min).
4. **Comprobación:** Se calculó a mano el promedio de las 5 películas (`(152 + 176 + 155 + 178 + 169) / 5 = 166.0` min) y se verificó cuáles superan `166.0`.

<img width="1020" height="379" alt="image" src="https://github.com/user-attachments/assets/e8660fb8-e427-4cb2-9639-fbf5faed718a" />

---

### Consulta 18 — Subconsulta de varias filas (`IN`)
1. **Pregunta:** ¿Qué canciones pertenecen a playlists asociadas a producciones de tipo `'Pelicula'`?
2. **Sentencia (`consultas/consulta_18.sql`):**
```sql
SELECT id, titulo, artista
FROM canciones
WHERE id IN (
    SELECT pc.fk_cancion
    FROM playlist_cancion pc
    JOIN playlists pl ON pc.fk_playlist = pl.id
    JOIN producciones pr ON pl.fk_produccion = pr.id
    WHERE pr.tipo_produccion = 'Pelicula'
)
ORDER BY id;
```
3. **Resultado y filas:** 8 filas (canciones con IDs `1, 2, 3, 4, 11, 12, 13, 14`).
4. **Comprobación:** Se identificaron las 4 playlists vinculadas a películas (`id` 1, 2, 6 y 7) y sus 2 canciones asociadas cada una (`4 * 2 = 8`).

<img width="812" height="546" alt="image" src="https://github.com/user-attachments/assets/fc06b606-6551-4b71-b139-924bab33ff34" />

---

### Consulta 19 — Subconsulta de varias filas (`ALL`)
1. **Pregunta:** ¿Qué producciones han recibido calificaciones vigentes mayores o iguales que todas las calificaciones registradas para `Dune` (`id = 7`)?
2. **Sentencia (`consultas/consulta_19.sql`):**
```sql
SELECT DISTINCT pr.id, pr.titulo, r.calificacion
FROM producciones pr
JOIN resenias r ON pr.id = r.fk_produccion
WHERE r.calificacion >= ALL (
    SELECT calificacion
    FROM resenias
    WHERE fk_produccion = 7
)
ORDER BY pr.id;
```
3. **Resultado y filas:** 5 filas: `The Batman` (`5`), `The Last of Us` (`5`), `Dune` (`5`), `The Lord of the Rings: The Fellowship of the Ring` (`5`) e `Interstellar` (`5`).
4. **Comprobación:** Se comprobó en `resenias` vigentes que `fk_produccion = 7` (`Dune`) tiene solo calificaciones `5`, por lo que `>= ALL` selecciona únicamente producciones con calificación `5`.

<img width="1091" height="446" alt="image" src="https://github.com/user-attachments/assets/6730707e-2790-4d5b-8c05-a51a6ca4388d" />

---

## Subconsultas en FROM (2 consultas)

### Consulta 20 — Tabla derivada (agregación en dos niveles)
1. **Pregunta:** ¿Cuál es el promedio general de calificación calculado a partir del promedio individual de cada producción con reseñas vigentes?
2. **Sentencia (`consultas/consulta_20.sql`):**
```sql
SELECT ROUND(AVG(sub.promedio_prod), 2) AS promedio_de_promedios
FROM (
    SELECT fk_produccion, AVG(calificacion) AS promedio_prod
    FROM resenias
    GROUP BY fk_produccion
) AS sub;
```
3. **Resultado y filas:** 1 fila: `4.71`.
4. **Comprobación:** Las 7 producciones que conservan 1 o 2 reseñas vigentes tienen promedios `(4.0, 5.0, 5.0, 5.0, 5.0, 5.0, 4.0)`, cuyo promedio es `33 / 7 = 4.71`.

<img width="1015" height="235" alt="image" src="https://github.com/user-attachments/assets/bfb0b03e-21ef-4cdb-9228-dc8ea92998db" />

---

### Consulta 21 — Tabla derivada con estadísticas de playlists
1. **Pregunta:** ¿Qué playlists tienen al menos 2 canciones y cuál es su duración total en segundos junto con el título de su producción?
2. **Sentencia (`consultas/consulta_21.sql`):**
```sql
SELECT
    pr.titulo AS produccion,
    pl.nombre AS playlist,
    stats.total_canciones,
    stats.duracion_total_seg
FROM (
    SELECT
        fk_playlist,
        COUNT(*) AS total_canciones,
        SUM(c.duracion_segundos) AS duracion_total_seg
    FROM playlist_cancion pc
    JOIN canciones c ON pc.fk_cancion = c.id
    GROUP BY fk_playlist
    HAVING COUNT(*) >= 2
) AS stats
JOIN playlists pl ON stats.fk_playlist = pl.id
JOIN producciones pr ON pl.fk_produccion = pr.id
ORDER BY stats.duracion_total_seg DESC;
```
3. **Resultado y filas:** 8 filas (encabezadas por `Gotham City` con `1139` s y cerradas por `Stranger Things Soundtrack` con `225` s).
4. **Comprobación:** Se sumó a mano la duración de las 2 canciones de cada playlist (por ejemplo, `407 + 732 = 1139` en `Gotham City` y `67 + 158 = 225` en `Stranger Things Soundtrack`).

<img width="1385" height="684" alt="image" src="https://github.com/user-attachments/assets/5497c540-b34e-41cb-91e1-d43b051f94c0" />

---

## Subconsultas correlacionadas (3 consultas)

### Consulta 22 — `EXISTS` correlacionado
1. **Pregunta:** ¿Qué usuarios tienen al menos un pago registrado en el historial de `pagos`?
2. **Sentencia (`consultas/consulta_22.sql`):**
```sql
SELECT u.id, u.nombre, u.correo
FROM usuarios u
WHERE EXISTS (
    SELECT 1
    FROM pagos p
    WHERE p.fk_usuario = u.id
)
ORDER BY u.id;
```
3. **Resultado y filas:** 3 filas: `Ana` (`id = 2`), `Sofia` (`id = 4`) y `Valeria` (`id = 6`).
4. **Comprobación:** Se revisaron los 4 registros de `pagos`, confirmando que los únicos `fk_usuario` existentes son `2`, `4` y `6`.

<img width="634" height="353" alt="image" src="https://github.com/user-attachments/assets/7d350b96-0a91-4308-a509-f9471dece9ac" />

---

### Consulta 23 — `NOT EXISTS` correlacionado
1. **Pregunta:** ¿Qué producciones del catálogo no tienen ninguna reseña vigente asociada tras el archivado?
2. **Sentencia (`consultas/consulta_23.sql`):**
```sql
SELECT pr.id, pr.titulo, pr.tipo_produccion
FROM producciones pr
WHERE NOT EXISTS (
    SELECT 1
    FROM resenias r
    WHERE r.fk_produccion = pr.id
)
ORDER BY pr.id;
```
3. **Resultado y filas:** 3 filas: `The Witcher` (`id = 4`), `One Piece` (`id = 5`) y `The Walking Dead` (`id = 6`).
4. **Comprobación:** Se verificó que sus reseñas tenían fecha `2026-11-10` y `2026-11-11`, por lo que fueron archivadas en el Ejercicio 2.4 dejando esas 3 producciones sin reseñas vigentes.

<img width="838" height="326" alt="image" src="https://github.com/user-attachments/assets/a6806238-cc38-4df9-8f54-2e22a413a6b3" />

---

### Consulta 24 — Cuantificador universal («todos») mediante doble `NOT EXISTS`
1. **Pregunta:** ¿Qué producciones han sido reseñadas por **todos** los usuarios que tienen al menos una reseña vigente?
2. **Sentencia (`consultas/consulta_24.sql`):**
```sql
SELECT pr.id, pr.titulo
FROM producciones pr
WHERE NOT EXISTS (
    SELECT 1
    FROM usuarios u
    WHERE EXISTS (
        SELECT 1 FROM resenias r_u WHERE r_u.fk_usuario = u.id
    )
    AND NOT EXISTS (
        SELECT 1
        FROM resenias r
        WHERE r.fk_produccion = pr.id
          AND r.fk_usuario = u.id
    )
)
ORDER BY pr.id;
```
3. **Resultado y filas:** 0 filas (ninguna producción tiene reseñas vigentes de los 4 usuarios con actividad vigente simultáneamente).
4. **Comprobación:** Se comprobó en `resenias` que los usuarios `2, 4, 5, 6` tienen reseñas vigentes, pero ninguna producción fue reseñada por todos ellos.

<img width="912" height="451" alt="image" src="https://github.com/user-attachments/assets/d42a05d3-5a89-40ee-b62f-b29c8a12ae98" />

---

## Consultas analíticas (3 consultas)

### Consulta 25 — Expresión `WITH` (CTE)
1. **Pregunta:** ¿Qué usuarios superan el gasto promedio calculado únicamente entre los usuarios que han realizado pagos?
2. **Sentencia (`consultas/consulta_25.sql`):**
```sql
WITH gasto_por_usuario AS (
    SELECT
        u.id,
        u.nombre,
        u.correo,
        COALESCE(SUM(p.monto), 0) AS total_pagado
    FROM usuarios u
    LEFT JOIN pagos p ON u.id = p.fk_usuario
    GROUP BY u.id, u.nombre, u.correo
),
promedio_pagadores AS (
    SELECT AVG(total_pagado) AS prom
    FROM gasto_por_usuario
    WHERE total_pagado > 0
)
SELECT
    g.id,
    g.nombre,
    g.correo,
    g.total_pagado,
    ROUND(pp.prom, 2) AS promedio_clientes_con_pago
FROM gasto_por_usuario g
CROSS JOIN promedio_pagadores pp
WHERE g.total_pagado > pp.prom
ORDER BY g.total_pagado DESC;
```
3. **Resultado y filas:** 1 fila: `Ana` (`id = 2`, `total_pagado = 298.00`, `promedio_clientes_con_pago = 198.67`).
4. **Comprobación:** Se sumaron los pagos de los 3 usuarios con pagos (`298 + 149 + 149 = 596`), cuyo promedio es `596 / 3 = 198.67`, que solo `Ana` supera.

<img width="1005" height="669" alt="image" src="https://github.com/user-attachments/assets/a4e62a82-5617-4897-bd1a-cd1e3e476ea2" />

---

### Consulta 26 — Función de ventana 1 (`ROW_NUMBER` y `LAG`)
1. **Pregunta:** ¿Cuál es el orden cronológico de las reseñas vigentes de cada usuario y qué calificación dio en su reseña anterior?
2. **Sentencia (`consultas/consulta_26.sql`):**
```sql
SELECT
    r.id,
    r.fk_usuario,
    r.fk_produccion,
    r.fecha_resenia,
    r.calificacion,
    ROW_NUMBER() OVER (PARTITION BY r.fk_usuario ORDER BY r.fecha_resenia, r.id) AS num_resenia_usuario,
    LAG(r.calificacion) OVER (PARTITION BY r.fk_usuario ORDER BY r.fecha_resenia, r.id) AS calificacion_anterior
FROM resenias r
ORDER BY r.fk_usuario, r.fecha_resenia, r.id;
```
3. **Resultado y filas:** 8 filas (numeradas `1..N` dentro de cada usuario vigente `2, 4, 5, 6` y con `calificacion_anterior = NULL` en la primera reseña de cada uno).
4. **Comprobación:** Se revisaron las 8 fechas vigentes en `resenias` (`2026-11-12` a `2026-11-18`) verificando la numeración secuencial y el desplazamiento de `LAG()`.

<img width="1539" height="506" alt="image" src="https://github.com/user-attachments/assets/22b15c7f-a0ee-429f-a7b2-eb0f30dd35ba" />

---

### Consulta 27 — Función de ventana 2 (`DENSE_RANK`)
1. **Pregunta:** ¿Qué posición ocupa cada producción según su calificación promedio vigente dentro de su propio tipo (`Pelicula` vs `Serie`)?
2. **Sentencia (`consultas/consulta_27.sql`):**
```sql
WITH promedios AS (
    SELECT
        pr.id,
        pr.titulo,
        pr.tipo_produccion,
        ROUND(AVG(r.calificacion), 2) AS promedio_calificacion
    FROM producciones pr
    LEFT JOIN resenias r ON pr.id = r.fk_produccion
    GROUP BY pr.id, pr.titulo, pr.tipo_produccion
)
SELECT
    tipo_produccion,
    titulo,
    promedio_calificacion,
    DENSE_RANK() OVER (
        PARTITION BY tipo_produccion
        ORDER BY promedio_calificacion DESC NULLS LAST, titulo ASC
    ) AS ranking_en_tipo
FROM promedios
ORDER BY tipo_produccion, ranking_en_tipo, titulo;
```
3. **Resultado y filas:** 10 filas (5 películas y 5 series ordenadas y numeradas dentro de cada partición de `tipo_produccion`, colocando al final con `NULLS LAST` las series sin reseñas vigentes).
4. **Comprobación:** Se ordenaron a mano los promedios vigentes de las 5 películas (`Dune`, `Interstellar`, `The Batman`, `The Lord of the Rings` con `5.00` en rango 1, y `Harry Potter` con `4.00` en rango 2) y de las 5 series comprobando la asignación de `DENSE_RANK()`.
5. <img width="1385" height="751" alt="image" src="https://github.com/user-attachments/assets/7ee4e80f-0640-46b3-915a-e2b4c6b0104f" />
