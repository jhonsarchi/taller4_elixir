# Ejercicio 2: Sistema de Inventario

## Descripción de la Solución

Este proyecto es la segunda parte del taller y consiste en un sistema de inventario funcional escrito en **Elixir**. Permite llevar el registro de productos con atributos específicos (código, nombre, precio y cantidad) y realizar una variedad de consultas sobre los datos almacenados.

A diferencia del primer ejercicio (que guarda en CSV), este proyecto persiste los datos en formato **JSON** (`productos.json`) haciendo uso de la librería externa **Jason**. Cuenta con un menú interactivo robusto que valida fuertemente las entradas (nombre solo con letras, códigos con un límite de tamaño, números no negativos) y agrupa todos los errores si el usuario digita mal múltiples campos al mismo tiempo.

**Las consultas funcionales incluidas son:**
- Encontrar productos con 2 o más vocales.
- Identificar productos cuya letra inicial es igual a la final.
- Filtrar productos por precios menores a un límite dado.
- Listar los 3 productos más caros.
- Listar productos que se encuentren dentro de un rango de precios.
- Agrupar todo el inventario en 3 categorías según sus precios (<50k, 50k-100k, >100k).

## Aprendizajes

Durante el desarrollo de este ejercicio de inventario, se destacaron los siguientes aprendizajes:
- **Procesamiento de datos con Enum:** Se profundizó en el uso extensivo de `Enum.filter`, `Enum.map`, `Enum.sort_by` y el `pipe operator` (`|>`) para componer búsquedas funcionales avanzadas.
- **Manejo de Librerías Externas:** Aprendizaje sobre la integración de `Jason` dentro del ecosistema de Mix (usando `mix deps.get`) para codificar y decodificar mapas hacia texto plano JSON.
- **Validación Conjunta:** Al igual que en el gimnasio, se implementó un mecanismo que recopila todas las fallas en los atributos (`{:error, ["Error 1", "Error 2"]}`) de un `Producto` al momento de crearlo o actualizarlo, mejorando el manejo de errores.
- **Cobertura de Pruebas (ExUnit):** Se implementaron un total de 13 pruebas unitarias para asegurar que tanto la lógica CRUD como las complejas consultas y validaciones respondan exactamente como se espera.

## Uso de Inteligencia Artificial

Se aprovechó la inteligencia artificial como un asistente metodológico y técnico para:
1. **Configuración de Dependencias:** Soporte para entender cómo agregar `Jason` en el `mix.exs` y construir correctamente el archivo para empaquetado.
2. **Consultas Complejas:** Ayuda técnica para escribir de forma idiomática los agrupamientos y las filtraciones (por ejemplo, el regex para contar vocales o la lógica para verificar primera y última letra ignorando mayúsculas).
3. **Refactorización de validaciones:** Estandarizar el mismo sistema de recolección de errores que se hizo en el Gimnasio para mantener consistencia y calidad de código entre ambos proyectos.
4. **Comandos de acceso rápido:** Definición del comando `mix start` a través de los aliases para evitar escribir instrucciones largas en la terminal.
