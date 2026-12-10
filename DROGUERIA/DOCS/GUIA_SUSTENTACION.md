# Guía para la sustentación (uso interno del grupo)

La rúbrica dice: **responden todos**. Cada integrante debe poder explicar cualquier parte. Esta guía sirve para ensayar; no sustituye entender el código. Rótense los bloques hasta que todos puedan con todos.

## Lo que la demostración debe enseñar (según la rúbrica)

Antes: `./scripts/reconstruir.sh` (base limpia). Después:

1. **Un procedimiento fallando** (2 min). De `tests/06_Demo_Funcionalidad.sql`, bloque "PROCEDIMIENTOS que FALLAN": empleado inexistente, producto inexistente, pedido ya recibido. Mostrar el mensaje y decir *qué comprobó el procedimiento antes de fallar*. Luego un `CALL` que sí funciona.
2. **Un disparador actuando** (2 min). Controlado sin receta (BEFORE rechaza) y cambio de precio + `SELECT * FROM auditoria_precios` (AFTER registra).
3. **Una transacción deshecha** (3 min). `tests/09_Transacciones.sql`: T2 (ROLLBACK) y T3 (SAVEPOINT). Decir qué quedó de cada una.
4. **Consultas con JOIN** (2 min). C2 o C3 y C3b: explicar por qué cambia el resultado al mover la condición del `ON` al `WHERE`.
5. **Dos usuarios a la vez** (2 min). `./tests/10_aislamiento.sh`.

## Preguntas probables, con la idea de la respuesta

**JOIN**
- *¿Por qué `count(v.id_venta)` y no `count(*)` en C2?* Con LEFT JOIN, quien no compró genera una fila con NULL; `count(*)` la cuenta (da 1), `count(columna)` ignora NULL (da 0).
- *¿Qué cambia si el filtro `estado = 'Pendiente'` va en el WHERE?* Elimina los NULL que el LEFT JOIN conservó; se vuelve un INNER JOIN y desaparecen los proveedores sin pendientes.
- *¿Por qué en C5 el total se infla?* Reunir con las líneas repite el `valor_total` de la venta una vez por línea; hay que agregar antes de reunir o sumar sobre la tabla correcta.

**Normalización**
- *¿Está en BCNF `PRODUCTOS`, si `nombre_comercial` también determina todo?* Sí: `nombre_comercial` es UNIQUE, o sea clave candidata; BCNF exige que todo determinante sea clave candidata.
- *¿Por qué `valor_total` no viola la 3FN?* Dentro de la tabla VENTAS depende de la clave; es una redundancia *entre* tablas (derivado de las líneas), aceptada a propósito y justificada en NORMALIZACION.md (N-1).
- *¿`eps` en recetas es una dependencia transitiva?* Solo si la EPS fuera del cliente; aquí es la EPS con que se emitió esa receta (N-2).

**Procedimientos**
- *¿Por qué `CALL` y no `SELECT`?* Son procedimientos (`CREATE PROCEDURE`), no funciones; no se usan dentro de consultas y pueden devolver valores por parámetros `INOUT`.
- *¿Por qué todos los parámetros empiezan por `p_`?* Si un parámetro se llama igual que una columna, dentro del cuerpo PL/pgSQL puede resolverse al que no era (o dar error de ambigüedad).
- *¿Es atómico un procedimiento?* Sí: si lanza excepción, se deshace todo lo que ese `CALL` hizo.

**Disparadores**
- *¿Por qué BEFORE y por fila?* Ver tabla de §7 de la documentación: BEFORE para rechazar antes de escribir; por fila porque necesita `NEW` y cada línea se valida con su lote y su receta.
- *¿Por qué no se aplaza?* Cada línea depende de lo ya despachado; aplazar solo retrasa el error. (Solo los *constraint triggers* AFTER pueden aplazarse.)
- *¿Por qué `SECURITY DEFINER` y `session_user` en el de auditoría?* Para que la app no necesite permisos sobre la bitácora; dentro de esa función `current_user` sería el dueño, `session_user` es quien inició sesión.

**Transacciones**
- *¿Qué queda tras T3?* A (la recepción) y C (la otra pérdida); no B.
- *¿Por qué `SELECT 1` falló después del error?* La transacción quedó abortada hasta el `ROLLBACK TO SAVEPOINT`.
- *Si en T4 hago `COMMIT` tras el error, ¿qué pasa?* PostgreSQL lo convierte en `ROLLBACK`: no queda nada.
- *¿Se revierte el id autogenerado?* No: las secuencias no son transaccionales; el id queda "quemado".

**Dos usuarios a la vez** (lo preguntarán)
- *Anomalía 1: actualización perdida.* Dos cajeros leen stock 100 y cada uno escribe 99. `REPEATABLE READ` la evita abortando a uno; también se evita con `UPDATE ... SET x = x - 1`.
- *Anomalía 2: receta sobre-despachada.* Dos cajeros ven saldo 2 y cada uno despacha 2. Es *write skew*: insertan filas distintas, no hay conflicto de escritura. La evita `SERIALIZABLE` (con reintento) o el bloqueo `FOR UPDATE` en `READ COMMITTED`. **`REPEATABLE READ` no la evita** (lo comprobamos: total 5 de 3).
- *¿Por qué no ponemos todo en SERIALIZABLE?* Es más caro y obliga a reintentar transacciones; usamos el nivel por defecto más bloqueos puntuales.

**Seguridad y operación**
- *¿Qué ve el analista?* Solo tres vistas, sin nombres, correos, teléfonos, EPS ni hashes.
- *¿Dónde están las credenciales?* Variables de entorno (`.env` ignorado por Git) inyectadas con `psql -v`.
- *¿Cómo sabemos que el respaldo sirve?* Lo restauramos en una base vacía y comparamos filas; sin los roles previos la restauración falla.

## Trampas

- En la sustentación no estará el asistente: si no pueden explicar algo con sus palabras, vuelvan al código.
- Ensayen desde una base **reconstruida** y reconstruyan antes de cada guion que modifica datos (06, 09, 10, 11).
- La declaración de IA debe contar cómo verificaron, y debe ser verdad.
