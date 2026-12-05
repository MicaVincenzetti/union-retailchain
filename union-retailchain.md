# union-retailchain

Consolidación del inventario de las dos sucursales de **RetailChain** (Norte y Sur) con `UNION` y `UNION ALL`. Se arman dos reportes: un catálogo unificado de productos para el área comercial y una auditoría del stock físico total para operaciones.

## Contenido

| Archivo | Qué contiene |
|---|---|
| `schema.sql` | Crea `inventario_sucursal_norte` y `inventario_sucursal_sur` (7 registros cada una) con datos de prueba. |
| `soluciones.sql` | Consulta 1 (`UNION`), Consulta 2 (`UNION ALL`) y Consulta 3 (comparación de filas). |
| `README.md` | Esta documentación. |

## Cómo ejecutarlo (SQL Server / SSMS)

1. Creá y seleccioná una base de datos de prueba:
   ```sql
   CREATE DATABASE RetailChain_DB;
   GO
   USE RetailChain_DB;
   ```
2. Ejecutá `schema.sql` completo (se puede re-ejecutar gracias a los `DROP TABLE IF EXISTS`).
3. Ejecutá `soluciones.sql` y revisá un resultado por consulta.

## Resultados

| Consulta | Resultado |
|---|---|
| 1. `UNION` (catálogo unificado) | 11 filas |
| 2. `UNION ALL` (registros de stock) | 14 filas |
| 2b. Unidades físicas totales | 200 (100 en Norte + 100 en Sur) |
| 3. Comparación | `filas_union` = 11, `filas_union_all` = 14 |

## Preguntas de análisis

### 1. ¿Cuántas filas devuelve cada consulta y por qué son distintas?

Con las mismas tres columnas (`id_producto`, `nombre_producto`, `categoria`), `UNION` devuelve **11 filas** y `UNION ALL` devuelve **14**: las 7 de Norte más las 7 de Sur. La diferencia son 3 filas que `UNION` eliminó por estar repetidas, es decir, idénticas en todas sus columnas:

- `103, Monitor 4K 27", Computación`
- `104, Teclado Mecánico, Accesorios`
- `106, SSD Externo 1TB, Almacenamiento`

Son los tres productos que se venden en ambas sucursales. Dos detalles importantes:

- **La Webcam no se eliminó.** Es la misma Webcam HD 1080p pero tiene `id_producto` 107 en Norte y 111 en Sur. Como la fila no es idéntica, `UNION` la considera dos filas distintas. El catálogo tiene 11 filas pero solo 10 productos distintos por nombre, lo que sugiere un problema de calidad de datos (el mismo producto con dos códigos).
- **El stock cambia el resultado.** Para esos tres productos el stock difiere entre sucursales (por ejemplo, el Monitor tiene 5 en Norte y 3 en Sur). Si la consulta de `UNION` incluyera la columna `stock`, ninguna fila sería idéntica y devolvería 14 filas, igual que `UNION ALL`. Por eso el catálogo se arma sin `stock`: describe qué se vende, no cuánto hay.

### 2. ¿Por qué `UNION ALL` es más eficiente que `UNION`? ¿Qué operación adicional hace `UNION`?

`UNION ALL` simplemente concatena los dos resultados. `UNION`, además, aplica internamente un `DISTINCT` sobre el resultado combinado: para encontrar las filas repetidas, el motor tiene que **ordenar o hacer un hash de todas las filas y compararlas entre sí**. Esa operación consume CPU, memoria y, si el volumen es grande, espacio temporal en disco (en SQL Server, `tempdb`). Con 14 filas no se nota, pero con millones de registros por sucursal la diferencia de tiempo es considerable. Por eso, si sé que no hay duplicados o me interesa conservarlos, conviene usar `UNION ALL`.

### 3. ¿En qué casos de negocio usaría cada uno?

- **`UNION ALL`: ventas mensuales en tablas separadas.** Si las ventas se guardan en `ventas_2024_01`, `ventas_2024_02`, etc., para calcular la facturación del año hay que sumar todos los registros. Cada venta es un hecho distinto, y eliminar filas parecidas falsearía el total.
- **`UNION ALL`: logs de varios servidores.** Para contar cuántos errores hubo en total entre dos servidores, cada evento cuenta, aunque dos sean idénticos en texto.
- **`UNION`: lista de contactos para una campaña de email.** Se juntan los emails de los suscriptores al newsletter y los de los clientes. Una persona puede estar en ambas listas y no debe recibir el correo dos veces.
- **`UNION`: lista única de ciudades de dos fuentes.** Si se combinan las ciudades de clientes y de proveedores para armar un filtro de un tablero, interesa cada ciudad una sola vez.

### 4. ¿Qué pasa si las columnas de ambas consultas no coinciden en número o tipo?

- **Distinto número de columnas:** SQL devuelve un error y no ejecuta la consulta. En SQL Server es el error 205: *"All queries combined using a UNION, INTERSECT or EXCEPT operator must have an equal number of expressions in their target lists."* En PostgreSQL el mensaje es *"each UNION query must have the same number of columns"*.
- **Distinto tipo de dato:** las columnas se emparejan por posición y deben tener tipos compatibles. Si no lo son (por ejemplo, un `VARCHAR` contra un `INT`), SQL Server intenta convertir uno al otro y puede fallar con un error de conversión (error 245, *"Conversion failed when converting the varchar value ... to data type int"*). Otro riesgo es unir columnas del mismo tipo pero distinto significado, por ejemplo `stock` con `id_producto`: el motor no da error y el resultado queda mal armado.
- **`ORDER BY`:** va una sola vez, al final de todo el `UNION`, no dentro de cada `SELECT`.
