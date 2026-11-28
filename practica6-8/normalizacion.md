# Prácticas 6, 7 y 8 — Normalización de bases de datos

**Proyecto:** Club de Streaming Independiente

# Ejercicio 1.1. Pautas de diseño

En este apartado se describe qué representa cada tabla del proyecto y se evalúa su estructura mediante cuatro pautas: semántica clara, ausencia de anomalías, pocos valores nulos y ausencia de tuplas espurias.

## 1. Tabla `tipo_usuario`

**Descripción:** Cada fila representa un catálogo de planes o roles de suscripción disponibles en la plataforma (por ejemplo, estándar o premium). Se identifica mediante `id` y almacena su descripción, límite de reseñas, configuración de publicidad, días de vigencia y si requiere pago.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| descripcion | VARCHAR(150) | NOT NULL |
| limite_resenias | INT | Permite NULL, CHECK >= 0 |
| publicidad | BOOLEAN | NOT NULL, DEFAULT TRUE |
| dias | INT | NOT NULL, DEFAULT 30, CHECK > 0 |
| paga | BOOLEAN | NOT NULL, DEFAULT FALSE |

**Evaluación:**

- **Semántica clara:** Cumple. La tabla representa los distintos niveles o tipos de cuenta que puede tener un usuario.
- **Ausencia de anomalías:** Cumple. Centraliza las reglas de negocio de cada plan (como la publicidad o el límite de reseñas), evitando repetir estos parámetros en cada fila de la tabla `usuarios`.
- **Pocos valores nulos:** Solo `limite_resenias` permite NULL para representar planes sin límite de reseñas (como los usuarios de pago).
- **Ausencia de tuplas espurias:** La reunión con `usuarios` se realiza mediante `id`, que es clave primaria de esta tabla.

## 2. Tabla `usuarios`

**Descripción:** Cada fila representa una persona registrada en la plataforma. Se identifica mediante `id` y almacena su nombre completo dividido en tres atributos, correo electrónico, contraseña, fecha de registro y el tipo de usuario asignado.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| nombre | VARCHAR(100) | NOT NULL |
| apellido_paterno | VARCHAR(100) | NOT NULL |
| apellido_materno | VARCHAR(100) | Permite NULL |
| correo | VARCHAR(150) | NOT NULL, UNIQUE |
| password | VARCHAR(255) | NOT NULL |
| fecha_registro | DATE | NOT NULL, DEFAULT CURRENT_DATE |
| fk_tipo_usuario | INT | FOREIGN KEY, NOT NULL |

**Evaluación:**

- **Semántica clara:** Cumple. La tabla representa a los usuarios del sistema y sus datos de acceso y perfil.
- **Ausencia de anomalías:** Cumple. La clave primaria `id` y la restricción `UNIQUE` en `correo` evitan duplicados. Al referenciar `fk_tipo_usuario` como `NOT NULL`, todo usuario tiene obligatoriamente un rol asignado sin redundancia de atributos del plan.
- **Pocos valores nulos:** Únicamente `apellido_materno` permite NULL para contemplar usuarios que cuentan con un solo apellido.
- **Ausencia de tuplas espurias:** Las reuniones con `tipo_usuario`, `pagos` y `resenias` se realizan mediante claves primarias y foráneas bien definidas.

## 3. Tabla `pagos`

**Descripción:** Cada fila representa una transacción o pago simulado realizado por un usuario. Se identifica mediante `id` y almacena el usuario que pagó, la fecha del pago y el monto.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| fk_usuario | INT | FOREIGN KEY, NOT NULL |
| fecha_pago | DATE | NOT NULL, DEFAULT CURRENT_DATE |
| monto | NUMERIC(10,2) | NOT NULL, DEFAULT 0, CHECK >= 0 |

**Evaluación:**

- **Semántica clara:** Cumple. Registra el historial de pagos asociados a los usuarios.
- **Ausencia de anomalías:** Cumple estructuralmente. Los datos del usuario no se duplican en cada transacción, pues se enlazan mediante `fk_usuario`.
- **Pocos valores nulos:** Cumple. Todos los atributos son `NOT NULL`.
- **Ausencia de tuplas espurias:** La reunión con `usuarios` se efectúa mediante la clave primaria `id` de la tabla `usuarios`.

## 4. Tabla `obras`

**Descripción:** Cada fila representa una obra literaria o gráfica original en la que puede basarse una producción. Se identifica mediante `id` y almacena su título, tipo de obra, año de publicación y descripción.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| titulo | VARCHAR(200) | NOT NULL |
| tipo_obra | VARCHAR(50) | NOT NULL, CHECK IN ('Libro', 'Comic', 'Manga', 'Otro') |
| anio_publicacion | INT | Permite NULL |
| descripcion | TEXT | Permite NULL |

**Evaluación:**

- **Semántica clara:** Cumple. Unifica en una sola entidad las obras originales (libros, cómics, mangas u otros) mediante un atributo clasificador (`tipo_obra`).
- **Ausencia de anomalías:** Cumple. Evita dividir obras con estructura idéntica en múltiples tablas separadas y mantiene sus datos independientes de las producciones audiovisuales.
- **Pocos valores nulos:** `anio_publicacion` y `descripcion` permiten NULL cuando no se dispone de esa información.
- **Ausencia de tuplas espurias:** Las reuniones con `obra_autor` y `producciones` se realizan mediante su clave primaria `id`.

## 5. Tabla `autores`

**Descripción:** Cada fila representa un autor registrado en el catálogo. Se identifica mediante `id` y almacena su nombre, nacionalidad y fecha de nacimiento.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| nombre | VARCHAR(150) | NOT NULL |
| nacionalidad | VARCHAR(100) | Permite NULL |
| fecha_nacimiento | DATE | Permite NULL |

**Evaluación:**

- **Semántica clara:** Cumple. Representa a los creadores de las obras originales.
- **Ausencia de anomalías:** Cumple. Los datos biográficos de cada autor se almacenan una sola vez, evitando anomalías de actualización.
- **Pocos valores nulos:** `nacionalidad` y `fecha_nacimiento` permiten NULL cuando son desconocidos.
- **Ausencia de tuplas espurias:** La reunión con `obra_autor` se realiza mediante la clave primaria `id`.

## 6. Tabla `obra_autor`

**Descripción:** Tabla asociativa que representa la relación muchos a muchos entre obras y autores. Permite que una obra tenga múltiples autores y que un autor escriba varias obras.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| fk_obra | INT | PRIMARY KEY compuesta, FOREIGN KEY, NOT NULL |
| fk_autor | INT | PRIMARY KEY compuesta, FOREIGN KEY, NOT NULL |

**Evaluación:**

- **Semántica clara:** Cumple. Modela la autoría de las obras originales.
- **Ausencia de anomalías:** Cumple. La clave primaria compuesta `(fk_obra, fk_autor)` impide registrar dos veces al mismo autor en la misma obra.
- **Pocos valores nulos:** Cumple. Ambos atributos son `NOT NULL`.
- **Ausencia de tuplas espurias:** Las reuniones con `obras` y `autores` utilizan las claves primarias respectivas de ambas tablas.

## 7. Tabla `producciones`

**Descripción:** Cada fila representa una producción audiovisual del catálogo, clasificada como película o serie. Almacena su título, tipo, género, año de estreno, sinopsis, imagen, duración, temporadas y la referencia opcional a una obra original.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| titulo | VARCHAR(200) | NOT NULL |
| tipo_produccion | VARCHAR(20) | NOT NULL, CHECK IN ('Pelicula', 'Serie') |
| genero | VARCHAR(100) | Permite NULL |
| anio_estreno | INT | Permite NULL |
| sinopsis | TEXT | Permite NULL |
| imagen | VARCHAR(500) | Permite NULL |
| duracion_minutos | INT | Permite NULL |
| temporadas | INT | Permite NULL |
| fk_obra | INT | FOREIGN KEY, permite NULL |

**Evaluación:**

- **Semántica clara:** Cumple. Consolida en una sola relación las películas y series del catálogo mediante el discriminador `tipo_produccion`.
- **Ausencia de anomalías:** Cumple parcialmente. El diseño agrupa atributos específicos de subtipos en una misma tabla (`duracion_minutos` para películas y `temporadas` para series) y almacena `genero` como una cadena de texto simple en lugar de una relación multivaluada.
- **Pocos valores nulos:** Presenta varios atributos opcionales (`genero`, `anio_estreno`, `sinopsis`, `imagen`, `fk_obra`), además de nulos estructurales según el tipo de producción (`temporadas` suele ser NULL en películas).
- **Ausencia de tuplas espurias:** Las reuniones con `obras`, `resenias` y `playlists` se realizan mediante `id` y `fk_obra`.

## 8. Tabla `resenias`

**Descripción:** Cada fila representa la reseña y calificación escrita por un usuario sobre una producción audiovisual. Se identifica mediante `id` y almacena las llaves foráneas correspondientes, calificación, comentario y fecha.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| fk_usuario | INT | FOREIGN KEY, NOT NULL, UNIQUE (con fk_produccion) |
| fk_produccion | INT | FOREIGN KEY, NOT NULL, UNIQUE (con fk_usuario) |
| calificacion | INT | NOT NULL, CHECK BETWEEN 1 AND 5 |
| comentario | TEXT | NOT NULL |
| fecha_resenia | DATE | NOT NULL, DEFAULT CURRENT_DATE |

**Evaluación:**

- **Semántica clara:** Cumple. Representa las valoraciones emitidas por los usuarios hacia las producciones.
- **Ausencia de anomalías:** Cumple. La restricción `UNIQUE (fk_usuario, fk_produccion)` garantiza que un usuario publique como máximo una reseña por producción, evitando duplicidad de opiniones.
- **Pocos valores nulos:** Cumple. Todos sus atributos son `NOT NULL`.
- **Ausencia de tuplas espurias:** Las reuniones con `usuarios` y `producciones` se efectúan a través de sus respectivas claves primarias.

## 9. Tabla `playlists`

**Descripción:** Cada fila representa una playlist musical asociada a una producción audiovisual. Se identifica mediante `id` y almacena su nombre, descripción y la producción a la que pertenece.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| nombre | VARCHAR(150) | NOT NULL |
| descripcion | TEXT | Permite NULL |
| fk_produccion | INT | FOREIGN KEY, NOT NULL |

**Evaluación:**

- **Semántica clara:** Cumple. Representa las listas de reproducción vinculadas a las producciones del catálogo.
- **Ausencia de anomalías:** Cumple. Al incluir `fk_produccion` como `NOT NULL`, toda playlist queda obligatoriamente vinculada a una producción existente, permitiendo incluso que una producción tenga una o más playlists sin alterar la tabla `producciones`.
- **Pocos valores nulos:** Únicamente `descripcion` permite NULL por ser un campo informativo opcional.
- **Ausencia de tuplas espurias:** La reunión con `producciones` se realiza mediante la clave primaria `id` de dicha tabla.

## 10. Tabla `canciones`

**Descripción:** Cada fila representa una pieza musical registrada en el sistema. Se identifica mediante `id` y almacena su título, artista, duración en segundos y enlace.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| id | INT | PRIMARY KEY, GENERATED ALWAYS AS IDENTITY, NOT NULL |
| titulo | VARCHAR(200) | NOT NULL |
| artista | VARCHAR(150) | NOT NULL |
| duracion_segundos | INT | Permite NULL |
| enlace | VARCHAR(500) | Permite NULL |

**Evaluación:**

- **Semántica clara:** Cumple. Representa el catálogo individual de canciones disponibles para conformar playlists.
- **Ausencia de anomalías:** Cumple. Separar `canciones` de `playlists` permite reutilizar una misma canción en distintas listas de reproducción sin duplicar su título, artista ni enlace.
- **Pocos valores nulos:** `duracion_segundos` y `enlace` permiten NULL cuando no se cuenta con esos metadatos.
- **Ausencia de tuplas espurias:** La reunión con `playlist_cancion` se realiza mediante la clave primaria `id`.

## 11. Tabla `playlist_cancion`

**Descripción:** Tabla asociativa que representa la relación muchos a muchos entre playlists y canciones, registrando además el orden de reproducción dentro de cada lista.

| Atributo | Tipo de dato | Restricciones |
|---|---|---|
| fk_playlist | INT | PRIMARY KEY compuesta, FOREIGN KEY, NOT NULL |
| fk_cancion | INT | PRIMARY KEY compuesta, FOREIGN KEY, NOT NULL |
| orden | INT | Permite NULL |

**Evaluación:**

- **Semántica clara:** Cumple. Modela el contenido y secuencia de canciones de cada playlist.
- **Ausencia de anomalías:** Cumple. La clave primaria compuesta `(fk_playlist, fk_cancion)` evita duplicar la misma canción dentro de una misma playlist.
- **Pocos valores nulos:** Únicamente `orden` permite NULL si no se especifica una posición exacta.
- **Ausencia de tuplas espurias:** Las reuniones con `playlists` y `canciones` se realizan mediante sus respectivas claves primarias.

### Conclusión del ejercicio 1.1

El esquema actualizado consta de 11 tablas que resuelven problemas del diseño anterior: se garantiza la participación obligatoria de los usuarios en un `tipo_usuario` (`NOT NULL`), se asegura que toda `playlist` esté vinculada a una producción (`fk_produccion NOT NULL`), se normaliza la relación muchos a muchos entre obras y autores (`obra_autor`) así como entre playlists y canciones (`playlist_cancion`), y se restringe a una reseña por usuario y producción mediante `UNIQUE (fk_usuario, fk_produccion)`.

Como oportunidad de mejora en la normalización, en la tabla `producciones` se concentran atributos de subtipos (`duracion_minutos` y `temporadas`) que generan valores nulos dependiendo de `tipo_produccion`, y el atributo `genero` podría separarse si se requiere manejar múltiples géneros atómicos.

---

# Ejercicio 1.2. Dependencias funcionales

## 1.2.1. Conjunto de dependencias funcionales

Las dependencias funcionales se establecen a partir de las reglas del negocio, las claves y las restricciones declaradas en el esquema SQL. No se deducen de los datos de ejemplo.

Una dependencia funcional se representa como:

\[
X \rightarrow Y
\]

Significa que el valor del conjunto de atributos $X$ determina de manera única el valor del conjunto de atributos $Y$.

### 1. `tipo_usuario`

Relación: `tipo_usuario(id, descripcion, limite_resenias, publicidad, dias, paga)`.

\[
id \rightarrow descripcion
\]

\[
id \rightarrow limite\_resenias
\]

\[
id \rightarrow publicidad
\]

\[
id \rightarrow dias
\]

\[
id \rightarrow paga
\]

**Justificación:** Cada tipo de usuario tiene un identificador único (`id`) que determina todas las reglas y límites asociados a dicho plan.

### 2. `usuarios`

Relación: `usuarios(id, nombre, apellido_paterno, apellido_materno, correo, password, fecha_registro, fk_tipo_usuario)`.

\[
id \rightarrow nombre
\]

\[
id \rightarrow apellido\_paterno
\]

\[
id \rightarrow apellido\_materno
\]

\[
id \rightarrow correo
\]

\[
id \rightarrow password
\]

\[
id \rightarrow fecha\_registro
\]

\[
id \rightarrow fk\_tipo\_usuario
\]

\[
correo \rightarrow id
\]

**Justificación:** `id` es la clave primaria y determina todos los atributos del usuario. Adicionalmente, `correo` tiene la restricción `UNIQUE` y `NOT NULL`, por lo que identifica de manera unívoca a un usuario.

### 3. `pagos`

Relación: `pagos(id, fk_usuario, fecha_pago, monto)`.

\[
id \rightarrow fk\_usuario
\]

\[
id \rightarrow fecha\_pago
\]

\[
id \rightarrow monto
\]

**Justificación:** Cada registro de pago tiene un identificador único (`id`) que determina el usuario que efectuó el pago, la fecha y el monto. Un mismo usuario puede realizar múltiples pagos en la misma fecha.

### 4. `obras`

Relación: `obras(id, titulo, tipo_obra, anio_publicacion, descripcion)`.

\[
id \rightarrow titulo
\]

\[
id \rightarrow tipo\_obra
\]

\[
id \rightarrow anio\_publicacion
\]

\[
id \rightarrow descripcion
\]

**Justificación:** Cada obra original se identifica mediante `id`, el cual determina su título, clasificación (`Libro`, `Comic`, `Manga`, `Otro`), año de publicación y descripción.

### 5. `autores`

Relación: `autores(id, nombre, nacionalidad, fecha_nacimiento)`.

\[
id \rightarrow nombre
\]

\[
id \rightarrow nacionalidad
\]

\[
id \rightarrow fecha\_nacimiento
\]

**Justificación:** Cada autor se identifica de forma única mediante `id`, que determina sus datos personales.

### 6. `obra_autor`

Relación: `obra_autor(fk_obra, fk_autor)`.

No existen dependencias funcionales no triviales entre los dos atributos.

**Justificación:** Una obra puede ser escrita por varios autores y un autor puede participar en varias obras. Ninguno de los atributos determina al otro por sí solo.

La clave primaria está formada por:

\[
(fk\_obra, fk\_autor)
\]

### 7. `producciones`

Relación: `producciones(id, titulo, tipo_produccion, genero, anio_estreno, sinopsis, imagen, duracion_minutos, temporadas, fk_obra)`.

\[
id \rightarrow titulo
\]

\[
id \rightarrow tipo\_produccion
\]

\[
id \rightarrow genero
\]

\[
id \rightarrow anio\_estreno
\]

\[
id \rightarrow sinopsis
\]

\[
id \rightarrow imagen
\]

\[
id \rightarrow duracion\_minutos
\]

\[
id \rightarrow temporadas
\]

\[
id \rightarrow fk\_obra
\]

**Justificación:** Cada producción audiovisual tiene un identificador único (`id`) que determina todos sus atributos descriptivos y la obra original en la que se basa (si aplica).

### 8. `resenias`

Relación: `resenias(id, fk_usuario, fk_produccion, calificacion, comentario, fecha_resenia)`.

\[
id \rightarrow fk\_usuario
\]

\[
id \rightarrow fk\_produccion
\]

\[
id \rightarrow calificacion
\]

\[
id \rightarrow comentario
\]

\[
id \rightarrow fecha\_resenia
\]

\[
(fk\_usuario, fk\_produccion) \rightarrow id
\]

**Justificación:** `id` es la clave primaria y determina todos los atributos de la reseña. Asimismo, debido a la restricción `UNIQUE (fk_usuario, fk_produccion)`, cada par de usuario y producción identifica de manera única una reseña.

### 9. `playlists`

Relación: `playlists(id, nombre, descripcion, fk_produccion)`.

\[
id \rightarrow nombre
\]

\[
id \rightarrow descripcion
\]

\[
id \rightarrow fk\_produccion
\]

**Justificación:** Cada playlist cuenta con un identificador único (`id`) que determina su nombre, descripción y la producción audiovisual asociada.

### 10. `canciones`

Relación: `canciones(id, titulo, artista, duracion_segundos, enlace)`.

\[
id \rightarrow titulo
\]

\[
id \rightarrow artista
\]

\[
id \rightarrow duracion\_segundos
\]

\[
id \rightarrow enlace
\]

**Justificación:** Cada canción tiene un identificador único (`id`) que determina su título, intérprete, duración y enlace.

### 11. `playlist_cancion`

Relación: `playlist_cancion(fk_playlist, fk_cancion, orden)`.

\[
(fk\_playlist, fk\_cancion) \rightarrow orden
\]

**Justificación:** La combinación de `fk_playlist` y `fk_cancion` es la clave primaria compuesta y determina la posición (`orden`) que ocupa dicha canción dentro de esa playlist específica.

## 1.2.2. Cierres de atributos y claves candidatas

El cierre de un conjunto de atributos $X$, representado como $X^+$, contiene los atributos que pueden determinarse a partir de $X$. Si el cierre contiene todos los atributos de la relación, el conjunto es una superclave. Si además es mínimo, es una clave candidata.

### 1. `tipo_usuario`

Se inicia con:

\[
C_0=\{id\}
\]

Aplicando las dependencias funcionales:

\[
C_1=\{id, descripcion, limite\_resenias, publicidad, dias, paga\}
\]

\[
id^+=\{id, descripcion, limite\_resenias, publicidad, dias, paga\}
\]

**Clave candidata:** `{id}`.

### 2. `usuarios`

Primer cierre, a partir de la clave primaria:

\[
C_0=\{id\}
\]

\[
id^+=\{id, nombre, apellido\_paterno, apellido\_materno, correo, password, fecha\_registro, fk\_tipo\_usuario\}
\]

Segundo cierre, a partir de `correo`:

\[
C_0=\{correo\}
\]

Por $correo \rightarrow id$:

\[
C_1=\{correo, id\}
\]

A partir de `id` se obtienen todos los demás atributos:

\[
C_2=\{correo, id, nombre, apellido\_paterno, apellido\_materno, password, fecha\_registro, fk\_tipo\_usuario\}
\]

**Claves candidatas:** `{id}` y `{correo}`.

### 3. `pagos`

Se inicia con:

\[
C_0=\{id\}
\]

\[
id^+=\{id, fk\_usuario, fecha\_pago, monto\}
\]

**Clave candidata:** `{id}`.

### 4. `obras`

Se inicia con:

\[
C_0=\{id\}
\]

\[
id^+=\{id, titulo, tipo\_obra, anio\_publicacion, descripcion\}
\]

**Clave candidata:** `{id}`.

### 5. `autores`

Se inicia con:

\[
C_0=\{id\}
\]

\[
id^+=\{id, nombre, nacionalidad, fecha\_nacimiento\}
\]

**Clave candidata:** `{id}`.

### 6. `obra_autor`

Cierres individuales:

\[
fk\_obra^+=\{fk\_obra\}
\]

\[
fk\_autor^+=\{fk\_autor\}
\]

Cierre de la combinación:

\[
(fk\_obra, fk\_autor)^+=\{fk\_obra, fk\_autor\}
\]

**Clave candidata:** `{fk_obra, fk_autor}`.

### 7. `producciones`

Se inicia con:

\[
C_0=\{id\}
\]

\[
id^+=\{id, titulo, tipo\_produccion, genero, anio\_estreno, sinopsis, imagen, duracion\_minutos, temporadas, fk\_obra\}
\]

**Clave candidata:** `{id}`.

### 8. `resenias`

Primer cierre, a partir de la clave primaria `id`:

\[
C_0=\{id\}
\]

\[
id^+=\{id, fk\_usuario, fk\_produccion, calificacion, comentario, fecha\_resenia\}
\]

Segundo cierre, a partir de la clave alterna `(fk_usuario, fk_produccion)`:

\[
C_0=\{fk\_usuario, fk\_produccion\}
\]

Por $(fk\_usuario, fk\_produccion) \rightarrow id$:

\[
C_1=\{fk\_usuario, fk\_produccion, id\}
\]

Aplicando las dependencias desde `id`:

\[
C_2=\{fk\_usuario, fk\_produccion, id, calificacion, comentario, fecha\_resenia\}
\]

Además, los cierres individuales $fk\_usuario^+=\{fk\_usuario\}$ y $fk\_produccion^+=\{fk\_produccion\}$ no determinan el resto de la relación, por lo que el par es mínimo.

**Claves candidatas:** `{id}` y `{fk_usuario, fk_produccion}`.

### 9. `playlists`

Se inicia con:

\[
C_0=\{id\}
\]

\[
id^+=\{id, nombre, descripcion, fk\_produccion\}
\]

**Clave candidata:** `{id}`.

### 10. `canciones`

Se inicia con:

\[
C_0=\{id\}
\]

\[
id^+=\{id, titulo, artista, duracion\_segundos, enlace\}
\]

**Clave candidata:** `{id}`.

### 11. `playlist_cancion`

Cierres individuales:

\[
fk\_playlist^+=\{fk\_playlist\}
\]

\[
fk\_cancion^+=\{fk\_cancion\}
\]

Ninguno determina `orden` por separado.

Cierre de la combinación:

\[
C_0=\{fk\_playlist, fk\_cancion\}
\]

\[
(fk\_playlist, fk\_cancion)^+=\{fk\_playlist, fk\_cancion, orden\}
\]

**Clave candidata:** `{fk_playlist, fk_cancion}`.

### Resumen de claves candidatas

| Tabla | Clave o claves candidatas |
|---|---|
| tipo_usuario | id |
| usuarios | id, correo |
| pagos | id |
| obras | id |
| autores | id |
| obra_autor | (fk_obra, fk_autor) |
| producciones | id |
| resenias | id, (fk_usuario, fk_produccion) |
| playlists | id |
| canciones | id |
| playlist_cancion | (fk_playlist, fk_cancion) |

## 1.2.3. Cubierta mínima

La cubierta mínima es un conjunto equivalente al conjunto original de dependencias funcionales, expresado de manera simplificada. Para obtenerla se descomponen los lados derechos en atributos simples, se eliminan atributos extraños en los determinantes compuestos y se suprimen las dependencias redundantes.

### Paso 1. Lados derechos simples

Todas las dependencias se escriben con un único atributo en el lado derecho. Por ejemplo, en `pagos`:

\[
id \rightarrow fk\_usuario, fecha\_pago, monto
\]

se expresa como:

\[
id \rightarrow fk\_usuario, \quad id \rightarrow fecha\_pago, \quad id \rightarrow monto
\]

### Paso 2. Comprobación de atributos sobrantes en el lado izquierdo

En las tablas con determinantes simples (`id` o `correo`), no existen atributos extraños en el lado izquierdo.

En los determinantes compuestos:
- En `resenias`, para $(fk\_usuario, fk\_produccion) \rightarrow id$, se comprobó que $fk\_usuario^+ = \{fk\_usuario\}$ y $fk\_produccion^+ = \{fk\_produccion\}$, por lo que ambos atributos son indispensables.
- En `playlist_cancion`, para $(fk\_playlist, fk\_cancion) \rightarrow orden$, los cierres individuales $fk\_playlist^+$ y $fk\_cancion^+$ no contienen a `orden`, por lo que ningún atributo sobra.

### Paso 3. Eliminación de dependencias redundantes

- En `usuarios`, se conservan $id \rightarrow correo$ y $correo \rightarrow id$. Cualquier dependencia directa desde `correo` hacia los demás atributos (como $correo \rightarrow nombre$) es redundante porque se obtiene por transitividad mediante `id`.
- En `resenias`, se conservan las dependencias desde `id` y la dependencia $(fk\_usuario, fk\_produccion) \rightarrow id$. Las dependencias desde $(fk\_usuario, fk\_produccion)$ hacia `calificacion`, `comentario` y `fecha_resenia` son redundantes por transitividad a través de `id`.

### Cubierta mínima resultante por tabla

**1. `tipo_usuario`**

\[
\begin{aligned}
F_m=\{&
id \rightarrow descripcion,\\
&id \rightarrow limite\_resenias,\\
&id \rightarrow publicidad,\\
&id \rightarrow dias,\\
&id \rightarrow paga
\}
\end{aligned}
\]

**2. `usuarios`**

\[
\begin{aligned}
F_m=\{&
id \rightarrow nombre,\\
&id \rightarrow apellido\_paterno,\\
&id \rightarrow apellido\_materno,\\
&id \rightarrow correo,\\
&id \rightarrow password,\\
&id \rightarrow fecha\_registro,\\
&id \rightarrow fk\_tipo\_usuario,\\
&correo \rightarrow id
\}
\end{aligned}
\]

**3. `pagos`**

\[
F_m=\{
id \rightarrow fk\_usuario,
id \rightarrow fecha\_pago,
id \rightarrow monto
\}
\]

**4. `obras`**

\[
\begin{aligned}
F_m=\{&
id \rightarrow titulo,\\
&id \rightarrow tipo\_obra,\\
&id \rightarrow anio\_publicacion,\\
&id \rightarrow descripcion
\}
\end{aligned}
\]

**5. `autores`**

\[
F_m=\{
id \rightarrow nombre,
id \rightarrow nacionalidad,
id \rightarrow fecha\_nacimiento
\}
\]

**6. `obra_autor`**

\[
F_m=\varnothing
\]

No existen dependencias funcionales no triviales entre sus atributos.

**7. `producciones`**

\[
\begin{aligned}
F_m=\{&
id \rightarrow titulo,\\
&id \rightarrow tipo\_produccion,\\
&id \rightarrow genero,\\
&id \rightarrow anio\_estreno,\\
&id \rightarrow sinopsis,\\
&id \rightarrow imagen,\\
&id \rightarrow duracion\_minutos,\\
&id \rightarrow temporadas,\\
&id \rightarrow fk\_obra
\}
\end{aligned}
\]

**8. `resenias`**

\[
\begin{aligned}
F_m=\{&
id \rightarrow fk\_usuario,\\
&id \rightarrow fk\_produccion,\\
&id \rightarrow calificacion,\\
&id \rightarrow comentario,\\
&id \rightarrow fecha\_resenia,\\
&(fk\_usuario, fk\_produccion) \rightarrow id
\}
\end{aligned}
\]

**9. `playlists`**

\[
F_m=\{
id \rightarrow nombre,
id \rightarrow descripcion,
id \rightarrow fk\_produccion
\}
\]

**10. `canciones`**

\[
\begin{aligned}
F_m=\{&
id \rightarrow titulo,\\
&id \rightarrow artista,\\
&id \rightarrow duracion\_segundos,\\
&id \rightarrow enlace
\}
\end{aligned}
\]

**11. `playlist_cancion`**

\[
F_m=\{
(fk\_playlist, fk\_cancion) \rightarrow orden
\}
\]

## 1.2.4. Intercambio de dependencias funcionales con otro equipo

Se intercambiará el conjunto de dependencias funcionales con otro equipo que trabaje en un dominio similar.

Para comprobar la equivalencia, se comparará el conjunto de nuestro proyecto, representado por $F$, con el conjunto recibido, representado por $G$.

Se deben comprobar las siguientes condiciones:

\[
F\models G
\]

\[
G\models F
\]

Esto significa que todas las dependencias de $G$ deben poder deducirse de $F$ y todas las dependencias de $F$ deben poder deducirse de $G$.

La comprobación se realizará mediante el cálculo de cierres de los determinantes de las dependencias recibidas.

**Conjunto de dependencias del otro equipo:** Pendiente de recibir.

**Resultado de equivalencia:** Pendiente de realizar el intercambio y calcular los cierres.

### Conclusión del ejercicio 1.2

A partir de las reglas del negocio y las restricciones del esquema SQL actualizado se identificaron las dependencias funcionales de las 11 relaciones. El cálculo de cierres permitió hallar todas las claves candidatas, incluyendo claves alternas como `correo` en `usuarios` y `(fk_usuario, fk_produccion)` en `resenias`, así como validar las claves compuestas en `obra_autor` y `playlist_cancion`.

Finalmente, se obtuvo la cubierta mínima para cada relación descomponiendo los lados derechos, verificando que los determinantes compuestos fueran mínimos y eliminando las dependencias transitivas redundantes. La comparación con otro equipo queda pendiente hasta recibir su conjunto de dependencias funcionales.
