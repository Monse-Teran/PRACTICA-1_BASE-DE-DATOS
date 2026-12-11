# Trabajo por integrante — LUMINIA 

**Integrante:** Ramos Padrón Jesús Emmanuel  
**Base de datos:** `db_practica3` 

---

### Consulta 1 (Correlacionada): Usuarios sin ninguna reseña registrada
* **Pregunta:** ¿Qué usuarios registrados en LUMINIA no han escrito todavía ninguna reseña sobre ninguna producción?
* **Consulta SQL:**
  ```sql
  SELECT
      u.id,
      u.nombre,
      u.correo,
      tu.descripcion AS tipo_usuario
  FROM usuarios u
  JOIN tipo_usuario tu ON tu.id = u.fk_tipo_usuario
  WHERE NOT EXISTS (
      SELECT 1
      FROM resenias r
      WHERE r.fk_usuario = u.id
  )
  ORDER BY u.id ASC;
  ```

* **Expresión en cálculo relacional de tuplas:**
  $$\{ t \mid \exists u \in \text{usuarios},\; \exists tu \in \text{tipo\_usuario} \big( tu.\text{id} = u.\text{fk\_tipo\_usuario} \wedge \neg \exists r \in \text{resenias} (r.\text{fk\_usuario} = u.\text{id}) \wedge t.\text{id} = u.\text{id} \wedge t.\text{nombre} = u.\text{nombre} \wedge t.\text{correo} = u.\text{correo} \wedge t.\text{tipo\_usuario} = tu.\text{descripcion} \big) \}$$

<img width="633" height="414" alt="image" src="https://github.com/user-attachments/assets/9ae3ae95-5ed1-4177-ad95-c369ed07120f" />

---

### Consulta 2: Total recaudado y cantidad de pagos por tipo de usuario
* **Pregunta:** ¿Cuántos pagos se han registrado y cuál es el monto total recaudado agrupado por cada tipo de usuario?
* **Consulta SQL:**
  ```sql
  SELECT
      tu.id AS id_tipo_usuario,
      tu.descripcion AS tipo_usuario,
      COUNT(p.id) AS total_pagos,
      COALESCE(SUM(p.monto), 0.00) AS monto_recaudado
  FROM tipo_usuario tu
  LEFT JOIN usuarios u ON u.fk_tipo_usuario = tu.id
  LEFT JOIN pagos p ON p.fk_usuario = u.id
  GROUP BY tu.id, tu.descripcion
  ORDER BY monto_recaudado DESC, tu.id ASC;
  ```

* **Expresión en álgebra relacional:**
  $$\tau_{\text{monto\_recaudado DESC, id\_tipo\_usuario ASC}}\Big( \gamma_{\text{id\_tipo\_usuario, tipo\_usuario; COUNT(p.id) -> total\_pagos, SUM(p.monto) -> monto\_recaudado}}\big( \rho_{\text{id\_tipo\_usuario <- tipo\_usuario.id, tipo\_usuario <- tipo\_usuario.descripcion}}(\text{tipo\_usuario}) \mathbin{\rule{0.4pt}{1.5ex}\hspace{-0.4pt}\bowtie}_{\text{id\_tipo\_usuario = usuarios.fk\_tipo\_usuario}} \text{usuarios} \mathbin{\rule{0.4pt}{1.5ex}\hspace{-0.4pt}\bowtie}_{\text{usuarios.id = pagos.fk\_usuario}} \text{pagos} \big) \Big)$$

<img width="861" height="372" alt="image" src="https://github.com/user-attachments/assets/c51cff9f-1b19-46ff-be5c-24e38951445b" />

---

### Consulta 3: Producciones sin playlists asociadas
* **Pregunta:** ¿Qué producciones del catálogo aún no tienen ninguna playlist vinculada?
* **Consulta SQL:**
  ```sql
 SELECT
    pr.id,
    pr.titulo
FROM producciones pr
LEFT JOIN playlists pl ON pl.fk_produccion = pr.id
WHERE pl.id IS NULL
ORDER BY pr.id ASC;
  ```
**Expresión en álgebra relacional:**
  $$\tau_{\text{id ASC}}\Big( \pi_{\text{producciones.id, producciones.titulo}}\big( \sigma_{\text{playlists.id IS NULL}}\big( \text{producciones} \mathbin{\rule{0.4pt}{1.5ex}\hspace{-0.4pt}\bowtie}_{\text{producciones.id = playlists.fk\_produccion}} \text{playlists} \big) \big) \Big)$$
---


## 2. Explicación con mis palabras de uno de los disparadores del equipo

* **Disparador elegido:** `trg_auditar_pagos_after` sobre la tabla `pagos`.
* **Explicación:** Este disparador se ejecuta automáticamente después (`AFTER`) de que se inserta, actualiza o elimina una fila en `pagos`, operando fila por fila (`FOR EACH ROW`). Su función es guardar en `auditoria_pagos` quién hizo la operación (`usuario_bd`), cuándo ocurrió (`fecha_evento`) y qué datos cambiaron (`monto_anterior`, `monto_nuevo` y el estado antes y después en `JSONB`); además, si un `UPDATE` no cambia ningún valor real de la fila, evita duplicar registros innecesarios en la bitácora.


---
