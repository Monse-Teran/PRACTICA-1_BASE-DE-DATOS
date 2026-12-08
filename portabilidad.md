# Ejercicio 2.3.  esquema en un segundo gestor

- **Gestor origen:** PostgreSQL
- **Segundo gestor:** MySQL 8.0
- **Script adaptado:** `luminia_mysql_completo.sql`

---

## 1. Registro de cambios realizados (DDL, DML y Consultas)

| Elemento / Cláusula | Sintaxis en PostgreSQL | Sintaxis en MySQL 8.0 | Clasificación | Motivo del cambio |
| :--- | :--- | :--- | :--- | :--- |
| **Llave primaria autoincremental** | `INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY` | `INT AUTO_INCREMENT PRIMARY KEY` | `GENERATED ... AS IDENTITY` es **SQL Estándar** (SQL:2003); `AUTO_INCREMENT` es **extensión de MySQL**. | MySQL no admite `GENERATED ALWAYS AS IDENTITY` y utiliza su propia extensión `AUTO_INCREMENT` para secuencias en llaves primarias. |
| **Valor por defecto de fecha (`DATE`)** | `DATE NOT NULL DEFAULT CURRENT_DATE` | `DATE NOT NULL DEFAULT (CURRENT_DATE)` | `CURRENT_DATE` es **SQL Estándar**; los paréntesis `(CURRENT_DATE)` en `DEFAULT` son **particularidad sintáctica de MySQL 8.0+**. | En MySQL, las columnas `DATE` exigen encerrar funciones entre paréntesis como expresión predeterminada (`Error 1064` si se omite). |
| **Tipo numérico exacto** | `NUMERIC(10,2)` | `DECIMAL(10,2)` | Ambos pertenecen al **SQL Estándar** (alias equivalentes). | Se homologó a `DECIMAL(10,2)`, convención estándar en MySQL para valores monetarios exactos. |
| **Motor de almacenamiento y cotejamiento** | No aplica (transaccional y UTF-8 por defecto en la base). | `ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci` | **Extensión específica de MySQL**. | Garantiza el cumplimiento de llaves foráneas (`FOREIGN KEY`), acciones referenciales (`ON DELETE CASCADE` / `SET NULL`) y soporte completo de caracteres Unicode. |
| **Restricciones `CHECK` y `UNIQUE`** | `CHECK (calificacion BETWEEN 1 AND 5)` | `CHECK (calificacion BETWEEN 1 AND 5)` | **SQL Estándar**. | No requirió cambios; MySQL 8.0.16+ evalúa y aplica las restricciones `CHECK` al igual que PostgreSQL. |
| **Agregación de cadenas agrupadas** | `STRING_AGG(a.nombre, ', ' ORDER BY a.nombre)` | `GROUP_CONCAT(a.nombre ORDER BY a.nombre SEPARATOR ', ')` | Ambas son **extensiones propias de cada gestor** (no forman parte del núcleo SQL-92/99). | MySQL no dispone de `STRING_AGG`; su función equivalente para concatenar filas agrupadas con separador y ordenamiento es `GROUP_CONCAT`. |
| **Conexión a la base en script** | `\c db_practica3` | `USE db_practica3;` | `\c` es **metacomando del cliente `psql`**; `USE` es **extensión SQL de MySQL/MariaDB**. | Se reemplazó el metacomando de consola de PostgreSQL por la sentencia SQL `USE`. |

---

## 2. Cuidado con diferencias silenciosas (Operador `||`)

| Operación | PostgreSQL | MySQL / MariaDB (modo por defecto) | Clasificación | Comportamiento |
| :--- | :--- | :--- | :--- | :--- |
| **Concatenación de texto** | `u.nombre \|\| ' ' \|\| u.apellido_paterno` | `CONCAT(u.nombre, ' ', u.apellido_paterno)` | `\|\|` es el operador de concatenación del **SQL Estándar**; en MySQL (sin `PIPES_AS_CONCAT`) `\|\|` es **extensión lógica (`OR`)**. | En MySQL, evaluar `'Carlos' \|\| ' ' \|\| 'Ramirez'` **no genera error de sintaxis**, pero lo evalúa como `OR` booleano entre cadenas no numéricas y devuelve **`0`**. Se sustituyó por `CONCAT(...)` para obtener el nombre completo correctamente. |

---

## 3. Ejecución de cinco consultas y comparación de resultados

Se ejecutaron las cinco consultas del script `luminia_mysql_completo.sql` sobre los mismos datos cargados en ambos gestores:

1. **Producciones con su obra original y autores agrupados (`GROUP_CONCAT` vs `STRING_AGG`):**
   - **PostgreSQL:** 10 producciones con sus autores concatenados alfabéticamente y `'Historia original'` / `'Sin autor registrado'` en producciones sin obra vinculada (*Interstellar*, *Stranger Things*).
   - **MySQL:** 10 producciones con exactamente las mismas cadenas agrupadas y ordenadas.
   - **¿Coincidieron los resultados?** **Sí**, resultados idénticos.

2. **Usuarios con nombre completo concatenado (`CONCAT` vs `||`) y plan asignado:**
   - **PostgreSQL:** 6 usuarios (`Carlos Ramirez Lopez`, `Ana Martinez Garcia`, `Luis Hernandez Torres`, `Sofia Gonzalez Perez`, `Diego Fernandez Ruiz`, `Valeria Castillo Morales`) con su plan (`Estandar` o `Premium`).
   - **MySQL:** 6 usuarios con los mismos nombres completos y planes al usar `CONCAT(...)` (evitando el `0` silencioso del operador `||`).
   - **¿Coincidieron los resultados?** **Sí**, resultados idénticos.

3. **Promedio de calificación y total de reseñas por producción (`LEFT JOIN` + `GROUP BY` + `ROUND(AVG(...), 2)`):**
   - **PostgreSQL:** 10 producciones con sus conteos y promedios redondeados a 2 decimales (por ejemplo, *Interstellar*: 2 reseñas, `5.00`; *Dune*: 2 reseñas, `5.00`; *Harry Potter y la piedra filosofal*: 2 reseñas, `4.50`).
   - **MySQL:** 10 producciones con los mismos conteos y valores redondeados a 2 decimales.
   - **¿Coincidieron los resultados?** **Sí**, resultados idénticos.

4. **Total pagado por cada usuario con historial de pagos (`SUM` + `COUNT`):**
   - **PostgreSQL:** 3 usuarios (`Ana`: 2 pagos, `298.00`; `Sofia`: 1 pago, `149.00`; `Valeria`: 1 pago, `149.00`).
   - **MySQL:** 3 usuarios (`Ana`: 2 pagos, `298.00`; `Sofia`: 1 pago, `149.00`; `Valeria`: 1 pago, `149.00`).
   - **¿Coincidieron los resultados?** **Sí**, resultados idénticos.

5. **Listado ordenado de canciones por playlist y producción asociada (`JOIN` múltiple + `ORDER BY`):**
   - **PostgreSQL:** 16 canciones repartidas en 8 playlists, ordenadas por `pl.id` y `pc.orden` (por ejemplo, *Interstellar Soundtrack*: `1: Cornfield Chase`, `2: No Time for Caution`).
   - **MySQL:** 16 canciones en el mismo orden y con los mismos atributos.
   - **¿Coincidieron los resultados?** **Sí**, resultados idénticos.
