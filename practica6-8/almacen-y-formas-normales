---

# Ejercicio 1.3. Las formas normales

## 1.3.1. Determinación de la forma normal actual por tabla

Para evaluar en qué forma normal se encuentra cada relación del esquema actualizado (`Tablas-SQL.txt`), se verifican las condiciones de 1FN, 2FN, 3FN y Forma Normal de Boyce-Codd (BCNF):

* **1FN:** Todos los atributos toman valores atómicos (indivisibles) y existe una clave primaria definida.
* **2FN:** Está en 1FN y ningún atributo no primo depende parcialmente de una clave candidata compuesta.
* **3FN:** Está en 2FN y ningún atributo no primo depende transitivamente de una clave candidata (para toda dependencia funcional no trivial $X \rightarrow A$, $X$ es superclave o $A$ es atributo primo).
* **BCNF:** Para toda dependencia funcional no trivial $X \rightarrow A$, $X$ es una superclave de la relación.

### Evaluación de las 11 relaciones del esquema

1. **`tipo_usuario(id, descripcion, limite_resenias, publicidad, dias, paga)`**
   * **Clave candidata:** `{id}`.
   * **Dependencias no triviales:** $id \rightarrow descripcion, limite\_resenias, publicidad, dias, paga$.
   * **Análisis:** Todos los atributos son atómicos (1FN). El determinante de todas las dependencias es `id`, que es superclave.
   * **Forma normal:** **BCNF** (y por tanto 3FN, 2FN y 1FN).

2. **`usuarios(id, nombre, apellido_paterno, apellido_materno, correo, password, fecha_registro, fk_tipo_usuario)`**
   * **Claves candidatas:** `{id}` y `{correo}`.
   * **Dependencias no triviales:** $id \rightarrow \text{todos los atributos}$ y $correo \rightarrow id$.
   * **Análisis:** En todas las dependencias funcionales no triviales, el lado izquierdo (`id` o `correo`) es una superclave. No existen dependencias parciales ni transitivas entre atributos no primos (`fk_tipo_usuario` referencia a `tipo_usuario`, pero los atributos del plan no están almacenados aquí).
   * **Forma normal:** **BCNF**.

3. **`pagos(id, fk_usuario, fecha_pago, monto)`**
   * **Clave candidata:** `{id}`.
   * **Dependencias no triviales:** $id \rightarrow fk\_usuario, fecha\_pago, monto$.
   * **Análisis:** El único determinante es `id`, que es clave candidata (superclave).
   * **Forma normal:** **BCNF**.

4. **`obras(id, titulo, tipo_obra, anio_publicacion, descripcion)`**
   * **Clave candidata:** `{id}`.
   * **Dependencias no triviales:** $id \rightarrow titulo, tipo\_obra, anio\_publicacion, descripcion$.
   * **Análisis:** El único determinante es `id`, que es superclave.
   * **Forma normal:** **BCNF**.

5. **`autores(id, nombre, nacionalidad, fecha_nacimiento)`**
   * **Clave candidata:** `{id}`.
   * **Dependencias no triviales:** $id \rightarrow nombre, nacionalidad, fecha\_nacimiento$.
   * **Análisis:** El único determinante es `id`, que es superclave.
   * **Forma normal:** **BCNF**.

6. **`obra_autor(fk_obra, fk_autor)`**
   * **Clave candidata:** `{fk_obra, fk_autor}`.
   * **Dependencias no triviales:** Ninguna ($F_m = \varnothing$).
   * **Análisis:** Relación totalmente clave sin dependencias no triviales que violen BCNF.
   * **Forma normal:** **BCNF**.

7. **`producciones(id, titulo, tipo_produccion, genero, anio_estreno, sinopsis, imagen, duracion_minutos, temporadas, fk_obra)`**
   * **Clave candidata:** `{id}`.
   * **Dependencias no triviales:** $id \rightarrow \text{todos los atributos}$.
   * **Análisis:** Aunque a nivel conceptual `duracion_minutos` y `temporadas` corresponden a subtipos y `genero` es una cadena simple, bajo las dependencias funcionales declaradas el único determinante es `id` (superclave). No hay dependencias funcionales entre atributos no primos (por ejemplo, `tipo_produccion` no determina un valor único de `temporadas` ni de `duracion_minutos`).
   * **Forma normal:** **BCNF**.

8. **`resenias(id, fk_usuario, fk_produccion, calificacion, comentario, fecha_resenia)`**
   * **Claves candidatas:** `{id}` y `{fk_usuario, fk_produccion}`.
   * **Dependencias no triviales:** $id \rightarrow \text{todos los atributos}$ y $(fk\_usuario, fk\_produccion) \rightarrow id$.
   * **Análisis:** Ambos determinantes (`id` y la combinación `(fk_usuario, fk_produccion)`) son superclaves de la relación.
   * **Forma normal:** **BCNF**.

9. **`playlists(id, nombre, descripcion, fk_produccion)`**
   * **Clave candidata:** `{id}`.
   * **Dependencias no triviales:** $id \rightarrow nombre, descripcion, fk\_produccion$.
   * **Análisis:** El único determinante es `id`, que es superclave.
   * **Forma normal:** **BCNF**.

10. **`canciones(id, titulo, artista, duracion_segundos, enlace)`**
    * **Clave candidata:** `{id}`.
    * **Dependencias no triviales:** $id \rightarrow titulo, artista, duracion\_segundos, enlace$.
    * **Análisis:** El único determinante es `id`, que es superclave.
    * **Forma normal:** **BCNF**.

11. **`playlist_cancion(fk_playlist, fk_cancion, orden)`**
    * **Clave candidata:** `{fk_playlist, fk_cancion}`.
    * **Dependencias no triviales:** $(fk\_playlist, fk\_cancion) \rightarrow orden$.
    * **Análisis:** El determinante compuesto es la clave candidata (superclave).
    * **Forma normal:** **BCNF**.

### Tabla resumen de formas normales

| Tabla | Claves candidatas | ¿Cumple 1FN? | ¿Cumple 2FN? | ¿Cumple 3FN? | ¿Cumple BCNF? | Forma normal máxima |
|---|---|---|---|---|---|---|
| `tipo_usuario` | `{id}` | Sí | Sí | Sí | Sí | BCNF |
| `usuarios` | `{id}`, `{correo}` | Sí | Sí | Sí | Sí | BCNF |
| `pagos` | `{id}` | Sí | Sí | Sí | Sí | BCNF |
| `obras` | `{id}` | Sí | Sí | Sí | Sí | BCNF |
| `autores` | `{id}` | Sí | Sí | Sí | Sí | BCNF |
| `obra_autor` | `{fk_obra, fk_autor}` | Sí | Sí | Sí | Sí | BCNF |
| `producciones` | `{id}` | Sí | Sí | Sí | Sí | BCNF |
| `resenias` | `{id}`, `{fk_usuario, fk_produccion}` | Sí | Sí | Sí | Sí | BCNF |
| `playlists` | `{id}` | Sí | Sí | Sí | Sí | BCNF |
| `canciones` | `{id}` | Sí | Sí | Sí | Sí | BCNF |
| `playlist_cancion` | `{fk_playlist, fk_cancion}` | Sí | Sí | Sí | Sí | BCNF |

---

## 1.3.2. Demostración de 3FN/BCNF y normalización de una tabla desnormalizada del dominio

Dado que las 11 tablas del esquema actual ya se encuentran en **3FN y BCNF** (como se demostró mediante sus dependencias funcionales y cierres donde todo determinante es superclave), se construye a continuación una tabla desnormalizada a propósito con datos del dominio del *Club de Streaming Independiente* para llevarla paso a paso hasta BCNF.

### Tabla desnormalizada propuesta: `registro_resenias_detalle`

Supóngase una tabla histórica que concentra datos de reseñas, usuarios, planes y producciones:

\[
R(\underline{resena\_id}, fk\_usuario, usuario\_nombre, usuario\_correo, tipo\_usuario\_id, tipo\_usuario\_desc, limite\_resenias, fk\_produccion, produccion\_titulo, anio\_estreno, calificacion, comentario)
\]

#### Conjunto de dependencias funcionales $F$ de $R$:

1. $resena\_id \rightarrow fk\_usuario, fk\_produccion, calificacion, comentario$
2. $fk\_usuario \rightarrow usuario\_nombre, usuario\_correo, tipo\_usuario\_id$
3. $usuario\_correo \rightarrow fk\_usuario$
4. $tipo\_usuario\_id \rightarrow tipo\_usuario\_desc, limite\_resenias$
5. $fk\_produccion \rightarrow produccion\_titulo, anio\_estreno$

* **Clave candidata de $R$:** $\{resena\_id\}$, ya que $resena\_id^+$ contiene todos los atributos de $R$ por transitividad.
* **Diagnóstico:** La relación está en **2FN** (su clave es de un solo atributo, por lo que no hay dependencias parciales), pero **no está en 3FN** debido a las siguientes dependencias transitivas:
  * $resena\_id \rightarrow fk\_usuario \rightarrow usuario\_nombre, usuario\_correo, tipo\_usuario\_id$
  * $fk\_usuario \rightarrow tipo\_usuario\_id \rightarrow tipo\_usuario\_desc, limite\_resenias$
  * $resena\_id \rightarrow fk\_produccion \rightarrow produccion\_titulo, anio\_estreno$

---

### Paso 1. Eliminación de dependencias transitivas (Llevar a 3FN)

#### Subpaso 1.1: Separar la dependencia $fk\_produccion \rightarrow produccion\_titulo, anio\_estreno$
Se elimina la dependencia transitiva de `resena_id` hacia los datos de la producción creando:

* **$R_1 = \text{producciones\_norm}(\underline{fk\_produccion}, produccion\_titulo, anio\_estreno)$**
  * Dependencias: $fk\_produccion \rightarrow produccion\_titulo, anio\_estreno$.
  * Clave candidata: $\{fk\_produccion\}$. El determinante es superclave (**BCNF**).

#### Subpaso 1.2: Separar la dependencia $tipo\_usuario\_id \rightarrow tipo\_usuario\_desc, limite\_resenias$
Se elimina la dependencia transitiva de `fk_usuario` hacia la descripción y límites del plan creando:

* **$R_2 = \text{tipo\_usuario\_norm}(\underline{tipo\_usuario\_id}, tipo\_usuario\_desc, limite\_resenias)$**
  * Dependencias: $tipo\_usuario\_id \rightarrow tipo\_usuario\_desc, limite\_resenias$.
  * Clave candidata: $\{tipo\_usuario\_id\}$. El determinante es superclave (**BCNF**).

#### Subpaso 1.3: Separar la dependencia $fk\_usuario \rightarrow usuario\_nombre, usuario\_correo, tipo\_usuario\_id$
Se elimina la dependencia transitiva de `resena_id` hacia los datos del usuario creando:

* **$R_3 = \text{usuarios\_norm}(\underline{fk\_usuario}, usuario\_nombre, usuario\_correo, tipo\_usuario\_id)$**
  * Dependencias: $fk\_usuario \rightarrow usuario\_nombre, usuario\_correo, tipo\_usuario\_id$ y $usuario\_correo \rightarrow fk\_usuario$.
  * Claves candidatas: $\{fk\_usuario\}$ y $\{usuario\_correo\}$. Todo determinante es superclave (**BCNF**).

#### Subpaso 1.4: Relación remanente de reseñas
* **$R_4 = \text{resenias\_norm}(\underline{resena\_id}, fk\_usuario, fk\_produccion, calificacion, comentario)$**
  * Dependencias: $resena\_id \rightarrow fk\_usuario, fk\_produccion, calificacion, comentario$.
  * Clave candidata: $\{resena\_id\}$. El determinante es superclave (**BCNF**).

### Paso 2. Comprobación de BCNF

En las cuatro relaciones resultantes ($R_1, R_2, R_3, R_4$), cada dependencia funcional no trivial $X \rightarrow Y$ tiene como determinante $X$ una clave candidata (`fk_produccion`, `tipo_usuario_id`, `fk_usuario`, `usuario_correo` y `resena_id`). Por lo tanto, **todas las relaciones alcanzan BCNF** sin pérdida de ninguna dependencia funcional.

---

## 1.3.3. Comprobación de reunión sin pérdida y preservación de dependencias

### 1. Prueba de reunión sin pérdida (mediante atributos comunes)

Una descomposición de $R$ en $R_A$ y $R_B$ tiene reunión sin pérdida (*lossless join*) si y solo si:

\[
(R_A \cap R_B) \rightarrow R_A \quad \text{o} \quad (R_A \cap R_B) \rightarrow R_B
\]

Se verifica cada paso de descomposición:

1. **Descomposición de $R$ en $R' \cup R_1(\text{producciones\_norm})$:**
   * Atributo común: $R' \cap R_1 = \{fk\_produccion\}$.
   * Cierre en $R_1$: $fk\_produccion^+ = \{fk\_produccion, produccion\_titulo, anio\_estreno\} = R_1$.
   * **Cumple:** El atributo común es clave primaria de $R_1$.

2. **Descomposición de usuarios y tipos en $R_3(\text{usuarios\_norm}) \cup R_2(\text{tipo\_usuario\_norm})$:**
   * Atributo común: $R_3 \cap R_2 = \{tipo\_usuario\_id\}$.
   * Cierre en $R_2$: $tipo\_usuario\_id^+ = \{tipo\_usuario\_id, tipo\_usuario\_desc, limite\_resenias\} = R_2$.
   * **Cumple:** El atributo común es clave primaria de $R_2$.

3. **Descomposición final en $R_4(\text{resenias\_norm}) \cup R_3(\text{usuarios\_norm})$:**
   * Atributo común: $R_4 \cap R_3 = \{fk\_usuario\}$.
   * Cierre en $R_3$: $fk\_usuario^+ = \{fk\_usuario, usuario\_nombre, usuario\_correo, tipo\_usuario\_id\} = R_3$.
   * **Cumple:** El atributo común es clave primaria de $R_3$.

Al realizarse cada separación conservando la clave primaria del lado derecho como llave foránea en la tabla origen, la reunión natural ($R_4 \bowtie R_3 \bowtie R_2 \bowtie R_1$) reconstruye exactamente las tuplas originales de $R$ sin generar tuplas espurias.

### 2. Preservación de dependencias

La unión de las dependencias proyectadas sobre cada relación resultante es:

\[
F' = F_{R_1} \cup F_{R_2} \cup F_{R_3} \cup F_{R_4}
\]

* $F_{R_1} = \{fk\_produccion \rightarrow produccion\_titulo, anio\_estreno\}$
* $F_{R_2} = \{tipo\_usuario\_id \rightarrow tipo\_usuario\_desc, limite\_resenias\}$
* $F_{R_3} = \{fk\_usuario \rightarrow usuario\_nombre, usuario\_correo, tipo\_usuario\_id; \; usuario\_correo \rightarrow fk\_usuario\}$
* $F_{R_4} = \{resena\_id \rightarrow fk\_usuario, fk\_produccion, calificacion, comentario\}$

Se observa que $(F')^+ = F^+$, ya que todas las dependencias originales quedaron contenidas directamente dentro de una de las tablas descompuestas sin requerir reuniones para validarlas.

---

## 1.3.4. Implementación de migración conservando los datos

A continuación se presenta el script de migración en PostgreSQL que crea las tablas normalizadas, migra los renglones existentes mediante `INSERT INTO ... SELECT DISTINCT` sin pérdida ni captura manual, y elimina la tabla desnormalizada:

```sql
BEGIN;

-- 1. Crear tablas normalizadas
CREATE TABLE tipo_usuario_norm (
    tipo_usuario_id INT PRIMARY KEY,
    tipo_usuario_desc VARCHAR(150) NOT NULL,
    limite_resenias INT
);

CREATE TABLE usuarios_norm (
    fk_usuario INT PRIMARY KEY,
    usuario_nombre VARCHAR(100) NOT NULL,
    usuario_correo VARCHAR(150) NOT NULL UNIQUE,
    tipo_usuario_id INT NOT NULL,
    FOREIGN KEY (tipo_usuario_id) REFERENCES tipo_usuario_norm(tipo_usuario_id)
);

CREATE TABLE producciones_norm (
    fk_produccion INT PRIMARY KEY,
    produccion_titulo VARCHAR(200) NOT NULL,
    anio_estreno INT
);

CREATE TABLE resenias_norm (
    resena_id INT PRIMARY KEY,
    fk_usuario INT NOT NULL,
    fk_produccion INT NOT NULL,
    calificacion INT NOT NULL,
    comentario TEXT NOT NULL,
    FOREIGN KEY (fk_usuario) REFERENCES usuarios_norm(fk_usuario),
    FOREIGN KEY (fk_produccion) REFERENCES producciones_norm(fk_produccion)
);

-- 2. Migrar los datos existentes desde la tabla desnormalizada
INSERT INTO tipo_usuario_norm (tipo_usuario_id, tipo_usuario_desc, limite_resenias)
SELECT DISTINCT tipo_usuario_id, tipo_usuario_desc, limite_resenias
FROM registro_resenias_detalle;

INSERT INTO usuarios_norm (fk_usuario, usuario_nombre, usuario_correo, tipo_usuario_id)
SELECT DISTINCT fk_usuario, usuario_nombre, usuario_correo, tipo_usuario_id
FROM registro_resenias_detalle;

INSERT INTO producciones_norm (fk_produccion, produccion_titulo, anio_estreno)
SELECT DISTINCT fk_produccion, produccion_titulo, anio_estreno
FROM registro_resenias_detalle;

INSERT INTO resenias_norm (resena_id, fk_usuario, fk_produccion, calificacion, comentario)
SELECT resena_id, fk_usuario, fk_produccion, calificacion, comentario
FROM registro_resenias_detalle;

-- 3. Eliminar la tabla desnormalizada tras verificar la migración
DROP TABLE registro_resenias_detalle;

COMMIT;






# Ejercicio 1.4. El almacén asignado, frente a las formas normales

**Almacén dimensional asignado:** Proyecto de Sismos (`datawarehouse` / `DWSismos`), estructurado mediante un esquema estrella compuesto por la tabla de hechos `fact_impacto_sismos_imputed` y las cuatro tablas de dimensión: `dim_sismos`, `dim_zonas`, `dim_tiempo` y `dim_economia`.

## 1.4.1. Análisis de dimensiones y dependencias transitivas

En un almacén dimensional bajo esquema estrella, las tablas de dimensión se mantienen intencionalmente en **Segunda Forma Normal (2FN)** en lugar de llevarlas a 3FN o BCNF (esquema copo de nieve), conservando jerarquías y atributos descriptivos dentro de una misma tabla:

| Tabla de dimensión | Forma normal actual | Dependencia transitiva conservada | Beneficio analítico al conservarla |
|---|---|---|---|
| `dim_sismos` | 2FN | $id\_sismo \rightarrow estado \rightarrow nombre\_estado$ (así como $id\_sismo \rightarrow (latitud, longitud) \rightarrow referencia\_de\_localizacion$) | Permite consultar directamente el nombre completo de la entidad federativa (`nombre_estado`) o su ubicación textual sin necesidad de hacer un `JOIN` adicional con un catálogo externo de estados. |
| `dim_zonas` | 2FN | $id\_zonas \rightarrow clave\_entidad \rightarrow nom\_ent$ (y jerarquías geográficas como municipio o región sísmica) | Facilita las agregaciones espaciales directamente por entidad (`GROUP BY dz.nom_ent`) para calcular conteos de eventos, promedios de índice Z-score e impacto económico total en una sola unión con la tabla de hechos. |
| `dim_tiempo` | 2FN | $id\_tiempo \rightarrow fecha \rightarrow mes \rightarrow trimestre \rightarrow anio$ | Evita desnormalizar jerarquías calendáricas en múltiples tablas y acelera consultas OLAP de series temporales (por año, mes o periodo) sobre la ocurrencia sísmica. |
| `dim_economia` | 2FN | $id\_economia \rightarrow indicador\_clave \rightarrow (sector\_economico, descripcion\_indicador)$ | Concentra los metadatos económicos y unidades de medida en una sola dimensión para evaluar el impacto financiero (`impacto_economico`) sin multiplicar reuniones en consultas analíticas. |

## 1.4.2. Criterios para desnormalizar y controles necesarios en nuestro proyecto

En un sistema transaccional (OLTP) como el *LUMINA Streaming *, la normalización hasta BCNF es indispensable para evitar anomalías de inserción, actualización y borrado cuando los usuarios cambian de plan, editan sus datos o publican reseñas. Sin embargo, **conviene desnormalizar** cuando se construye un entorno analítico (OLAP o módulo de reportes estadísticos) donde predominan las lecturas masivas y agregaciones históricas —por ejemplo, calcular el promedio de calificaciones por género, año de estreno y tipo de suscripción, de forma análoga a como el almacén de sismos agrupa eventos e impacto económico por entidad— y el costo de ejecutar múltiples `JOIN` en tiempo real afecta el rendimiento.

Si se aplicara una desnormalización controlada en nuestro proyecto (por ejemplo, creando una tabla de hechos o vista materializada de reseñas y consumo por suscripción), sería indispensable **vigilar la integridad y consistencia de los datos** mediante tres controles: (1) actualizar la estructura desnormalizada únicamente mediante procesos automatizados (triggers, vistas materializadas o procesos ETL periódicos) y nunca mediante escrituras manuales dispersas; (2) mantener las tablas originales en BCNF como única fuente de verdad (*single source of truth*) para evitar anomalías de actualización cuando cambie el título de una producción o los beneficios de un plan en `tipo_usuario`; y (3) controlar el crecimiento del almacenamiento duplicado y la latencia de refresco de los reportes.
