# Ejercicio 4.1 — El dato derivado de la Práctica 5.1

1. Establecer un punto de partida coherente recalculando `grupos.inscritos` con el conteo real de `inscripciones`.
2. Implementar un disparador en PostgreSQL para mantener `grupos.inscritos` sincronizado automáticamente.
3. Probar y comprobar el cuadre tras **alta**, **cambio de grupo** y **baja** de una inscripción.
4. Repetir el experimento de **borrado de un estudiante** (`2024-002`) y verificar el resultado final.

---

## Implementación realizada

### 1. Sincronización inicial
Se actualizó `grupos.inscritos` a partir de una subconsulta agrupada por `id_grupo` sobre `inscripciones` (`UPDATE 21`) y se asignó `0` a los grupos sin inscripciones registradas (`UPDATE 3`). La consulta de cuadre posterior con `HAVING g.inscritos <> COUNT(i.id_inscripcion)` devolvió `(0 rows)`, confirmando que ningún grupo quedó descuadrado al iniciar.

### 2. Función y disparador (`fn_sync_grupos_inscritos` / `trg_sync_grupos_inscritos`)
Se creó la función PL/pgSQL `fn_sync_grupos_inscritos()` y el disparador `trg_sync_grupos_inscritos` (`AFTER INSERT OR UPDATE OF id_grupo OR DELETE ON inscripciones FOR EACH ROW`):

* **`INSERT`:** incrementa en `1` el campo `inscritos` del grupo `NEW.id_grupo`.
* **`UPDATE` (de `id_grupo`):** si `NEW.id_grupo` difiere de `OLD.id_grupo`, decrementa en `1` `inscritos` en `OLD.id_grupo` y lo incrementa en `1` en `NEW.id_grupo`.
* **`DELETE`:** decrementa en `1` `inscritos` en `OLD.id_grupo` (aplicando también cuando la eliminación en `inscripciones` ocurre por cascada desde `estudiantes`).

---

## Pruebas y resultados obtenidos

| Operación / Prueba | Acción ejecutada | Resultado en `salida_4_1.txt` | Comprobación de cuadre |
| :--- | :--- | :--- | :--- |
| **Sincronización inicial** | Recálculo de `grupos.inscritos` y asignación de `0` a grupos vacíos | `UPDATE 21`, `UPDATE 3` | `(0 rows)` descuadradas |
| **Alta (`INSERT`)** | Inscripción del estudiante `2024-001` en el grupo `2` (`CS101-B`) | `INSERT 0 1` | `(0 rows)` descuadradas |
| **Cambio de grupo (`UPDATE`)** | Traslado de `2024-001` del grupo `2` (`CS101-B`) al grupo `3` (`CS102-A`) | `UPDATE 1` | `(0 rows)` descuadradas |
| **Baja (`DELETE`)** | Eliminación de la inscripción de `2024-001` en el grupo `3` | `DELETE 1` | `(0 rows)` descuadradas |
| **Borrado de estudiante (`2024-002`)** | Consulta previa de grupos (`1` y `10`, con `2` inscritos c/u) y `DELETE FROM estudiantes WHERE matricula = '2024-002'` | Grupos `1` y `10` listados; `DELETE 1` | `(0 rows)` descuadradas |

---

## Conclusión
La combinación del recálculo inicial con el disparador `trg_sync_grupos_inscritos` garantiza la coherencia del dato derivado `grupos.inscritos` frente a altas, cambios de grupo, bajas directas y eliminaciones en cascada originadas en `estudiantes`, manteniendo en cero los grupos descuadrados en cada etapa.

**NOTA
**La evidencia de este ejercicio se encuentra en Salida_4_1.txt

