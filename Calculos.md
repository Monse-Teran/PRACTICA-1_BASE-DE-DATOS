# Ejercicio 1.1. Consultas en Cálculo Relacional de Tuplas (TRC)

**Proyecto:** LUMINIA
---


## Consulta 1: Usuarios con pagos registrados (Cuantificador Existencial $\exists$)

* **Pregunta del dominio:** ¿Cuáles son el nombre, apellido paterno y correo de los usuarios que tienen registrado al menos un pago?

* **Expresión en cálculo de tuplas:**
$$
\{ u.\text{nombre},\, u.\text{apellido\_paterno},\, u.\text{correo} \mid \text{usuarios}(u) \land \exists p \big(\text{pagos}(p) \land p.\text{fk\_usuario} = u.\text{id}\big) \}
$$

* **RelaX (pestaña TRC):**
  ```text
  { u.nombre, u.apellido_paterno, u.correo | usuarios(u) and
      exists p (pagos(p) and p.fk_usuario = u.id) }
  ```

* **Captura de RelaX:**
 <img width="914" height="742" alt="image" src="https://github.com/user-attachments/assets/d15bdbde-879f-4047-a20f-8c609ef6c28c" />

* **SQL equivalente:**
  ```sql
  SELECT u.nombre, u.apellido_paterno, u.correo
  FROM usuarios u
  WHERE EXISTS (
      SELECT 1
      FROM pagos p
      WHERE p.fk_usuario = u.id
  );
  ```
  * **Comprobación en el gestor (PostgreSQL):**
  <img width="659" height="140" alt="image" src="https://github.com/user-attachments/assets/66fbc52d-3cad-4c9e-b650-b2803c4bcd6f" />

  ## Consulta 2: Producciones reseñadas por TODOS los usuarios 

* **Pregunta del dominio:** ¿Cuáles son los títulos de las producciones audiovisuales que han recibido una reseña por parte de todos los usuarios registrados?

* **Expresión en cálculo de tuplas:**
$$
\{ pr.\text{titulo} \mid \text{producciones}(pr) \land \neg \exists u \Big(\text{usuarios}(u) \land \neg \exists r \big(\text{resenias}(r) \land r.\text{fk\_produccion} = pr.\text{id} \land r.\text{fk\_usuario} = u.\text{id}\big)\Big) \}
$$

* **RelaX (pestaña TRC):**
  ```text
  { pr.titulo | producciones(pr) and
      not exists u (usuarios(u) and
          not exists r (resenias(r) and r.fk_produccion = pr.id
              and r.fk_usuario = u.id)) }
  ```

* **Captura de RelaX:**
<img width="3366" height="2284" alt="result (2)" src="https://github.com/user-attachments/assets/b31e4f19-0260-4606-99e7-b76fd7fb452b" />
* **SQL equivalente:**
  ```sql
  SELECT pr.titulo
  FROM producciones pr
  WHERE NOT EXISTS (
      SELECT 1
      FROM usuarios u
      WHERE NOT EXISTS (
          SELECT 1
          FROM resenias r
          WHERE r.fk_produccion = pr.id
            AND r.fk_usuario = u.id
      )
  );
  ```

* **Comprobación en el gestor (PostgreSQL):**
<img width="552" height="349" alt="image" src="https://github.com/user-attachments/assets/b3333499-9fa7-4baa-b05f-10b27c872a9b" />

## Consulta 3: Autores vinculados al menos a una obra original 

* **Pregunta del dominio:** ¿Cuáles son el nombre y la nacionalidad de los autores que participan en al menos una obra original registrada?

* **Expresión en cálculo de tuplas:**
$$
\{ a.\text{nombre},\, a.\text{nacionalidad} \mid \text{autores}(a) \land \exists oa \big(\text{obra\_autor}(oa) \land oa.\text{fk\_autor} = a.\text{id}\big) \}
$$

* **RelaX (pestaña TRC):**
  ```text
  { a.nombre, a.nacionalidad | autores(a) and
      exists oa (obra_autor(oa) and oa.fk_autor = a.id) }
  ```

* **Captura de RelaX:**
 <img width="863" height="759" alt="image" src="https://github.com/user-attachments/assets/2a0ff4dc-9267-4619-afc5-59e3f348f7eb" />


* **SQL equivalente:**
  ```sql
  SELECT a.nombre, a.nacionalidad
  FROM autores a
  WHERE EXISTS (
      SELECT 1
      FROM obra_autor oa
      WHERE oa.fk_autor = a.id
  );
  ```

* **Comprobación en el gestor (PostgreSQL):**
<img width="736" height="479" alt="image" src="https://github.com/user-attachments/assets/60650d85-2400-4214-94d9-7dd968ff1763" />

---

## Consulta 4: Playlists asociadas a producciones de género «Ciencia ficcion» 

* **Pregunta del dominio:** ¿Cuáles son el nombre y la descripción de las playlists que pertenecen a una producción audiovisual del género «Ciencia ficcion»?

* **Expresión en cálculo de tuplas:**
$$
\{ pl.\text{nombre},\, pl.\text{descripcion} \mid \text{playlists}(pl) \land \exists pr \big(\text{producciones}(pr) \land pr.\text{id} = pl.\text{fk\_produccion} \land pr.\text{genero} = \text{'Ciencia ficcion'}\big) \}
$$

* **RelaX (pestaña TRC):**
  ```text
  { pl.nombre, pl.descripcion | playlists(pl) and
      exists pr (producciones(pr) and pr.id = pl.fk_produccion
          and pr.genero = 'Ciencia ficcion') }
  ```

* **Captura de RelaX:**
<img width="947" height="811" alt="image" src="https://github.com/user-attachments/assets/cfe1ba02-8499-4f4c-9604-c0e51cc5f6ff" />


* **SQL equivalente:**
  ```sql
  SELECT pl.nombre, pl.descripcion
  FROM playlists pl
  WHERE EXISTS (
      SELECT 1
      FROM producciones pr
      WHERE pr.id = pl.fk_produccion
        AND pr.genero = 'Ciencia ficcion'
  );
  ```

* **Comprobación en el gestor (PostgreSQL):**
 <img width="901" height="158" alt="image" src="https://github.com/user-attachments/assets/b070e45f-6bf4-449c-8801-16d896afca9a" />

---
## Consulta 5: Producciones adaptadas de una obra publicada antes del año 2000 (Cuantificador Existencial $\exists$)

* **Pregunta del dominio:** ¿Cuáles son el título y el año de estreno de las producciones audiovisuales que están adaptadas de una obra original publicada antes del año 2000?

* **Expresión en cálculo de tuplas:**
$$
\{ pr.\text{titulo},\, pr.\text{anio\_estreno} \mid \text{producciones}(pr) \land \exists o \big(\text{obras}(o) \land o.\text{id} = pr.\text{fk\_obra} \land o.\text{anio\_publicacion} < 2000\big) \}
$$

* **RelaX (pestaña TRC):**
  ```text
  { pr.titulo, pr.anio_estreno | producciones(pr) and
      exists o (obras(o) and o.id = pr.fk_obra
          and o.anio_publicacion < 2000) }
  ```

* **Captura de RelaX:**
<img width="943" height="808" alt="image" src="https://github.com/user-attachments/assets/8fda95f2-11ad-4994-810b-77c37594e303" />

* **SQL equivalente:**
  ```sql
  SELECT pr.titulo, pr.anio_estreno
  FROM producciones pr
  WHERE EXISTS (
      SELECT 1
      FROM obras o
      WHERE o.id = pr.fk_obra
        AND o.anio_publicacion < 2000
  );
  ```

* **Comprobación en el gestor (PostgreSQL):**
<img width="839" height="384" alt="image" src="https://github.com/user-attachments/assets/02f98971-ac96-4d6d-a98f-ed5724b9eb5d" />

---   
# Ejercicio 1.2. Cálculo de dominios (DRC)

## Consulta elegida: Consulta 1 (Usuarios con pagos registrados)

- **Pregunta del dominio:** ¿Cuáles son el nombre, apellido paterno y correo de los usuarios que tienen registrado al menos un pago?

### 1. Expresión en Cálculo Relacional de Dominios (DRC)

La expresión en cálculo de dominios queda definida como:

$$
\{ \langle nom, ap\_pat, cor \rangle \mid \exists id\_u, ap\_mat, pwd, freg, fktipo \big( \text{usuarios}(id\_u, nom, ap\_pat, ap\_mat, cor, pwd, freg, fktipo) \land \exists id\_p, fpago, mto \big( \text{pagos}(id\_p, id\_u, fpago, mto) \big) \big) \}
$$

### 2. Comparación entre Cálculo de Tuplas (TRC) y Cálculo de Dominios (DRC)

- **Expresión equivalente en Cálculo de Tuplas (TRC):**
$$
\{ u.\text{nombre},\, u.\text{apellido\_paterno},\, u.\text{correo} \mid \text{usuarios}(u) \land \exists p \big(\text{pagos}(p) \land p.\text{fk\_usuario} = u.\text{id}\big) \}
$$

| Aspecto | Cálculo Relacional de Tuplas (TRC) | Cálculo Relacional de Dominios (DRC) |
| :--- | :--- | :--- |
| **Variables que aparecen** | Solo **2 variables de tupla**: $u$ (recorre las filas de `usuarios`) y $p$ (recorre las filas de `pagos`). | **11 variables escalares de dominio**: $id\_u, nom, ap\_pat, ap\_mat, cor, pwd, freg, fktipo$ para `usuarios`, más $id\_p, fpago, mto$ para `pagos` (reutilizando $id\_u$ para enlazar ambas tablas). |
| **Variables libres (proyección)** | $u.\text{nombre},\, u.\text{apellido\_paterno},\, u.\text{correo}$ | $\langle nom, ap\_pat, cor \rangle$ |
| **Variables ligadas ($\exists$)** | Solo $p$ (pues $u$ se vincula por rango con $\text{usuarios}(u)$). | 8 variables ligadas explícitamente bajo $\exists$: $id\_u, ap\_mat, pwd, freg, fktipo, id\_p, fpago, mto$. |
| **Forma de hacer el *join*** | Predicado explícito por nombre de atributo: $p.\text{fk\_usuario} = u.\text{id}$. | Igualdad posicional: repetir la variable $id\_u$ en la posición 1 de `usuarios` y en la posición 2 de `pagos`. |

---
### 3. Razonamiento: ¿Cuál resulta más clara?

Para el esquema de **LUMINIA**, **el Cálculo Relacional de Tuplas (TRC) resulta significativamente más claro y legible** por tres razones principales:

1. **Menor proliferación de variables:** En DRC es obligatorio declarar una variable distinta por cada columna posicional de la tabla (8 variables para `usuarios` y 4 para `pagos`), incluso para atributos irrelevantes en la consulta como `password`, `fecha_registro` o `monto`. En TRC basta con dos variables ($u$ y $p$).
2. **Legibilidad semántica frente a dependencia posicional:** En TRC se accede a los campos por su nombre real ($u.\text{nombre}$, $p.\text{fk\_usuario} = u.\text{id}$), lo que hace evidente qué se está comparando sin tener que memorizar el orden exacto de las columnas del `CREATE TABLE`. En DRC, un error al contar la posición de un argumento altera por completo el significado de la consulta.
3. **Mantenibilidad ante cambios de esquema:** Si posteriormente se agregara una columna nueva a `usuarios` (por ejemplo, `telefono`), la expresión en TRC seguiría siendo válida sin modificaciones, mientras que la expresión en DRC tendría que reescribirse añadiendo una variable posicional extra.
---
