# Ejercicio 1: Gestión de Socios del Gimnasio

## Descripción de la Solución

Este proyecto implementa un sistema interactivo en **Elixir** para la administración de socios de un gimnasio. Utilizando structs, mapas y manejo de archivos, el sistema permite realizar operaciones CRUD (Crear, Leer, Actualizar, Eliminar) sobre los socios y gestionar sus inscripciones a distintas clases. 

Toda la información persiste de manera local en un archivo CSV (`socios.csv`), garantizando que los datos no se pierdan entre ejecuciones. Además, se han implementado fuertes validaciones (uso de Regex) y recolección de múltiples errores para guiar adecuadamente al usuario final si introduce datos incorrectos (cédulas repetidas, nombres con números, edades inválidas, etc).

## Aprendizajes

Durante el desarrollo de este ejercicio, se obtuvieron los siguientes aprendizajes:
- **Modelado de datos con Structs:** Uso de `defstruct` para definir una estructura clara y validada para los `Socio`s.
- **Manejo de estado inmutable con Maps:** Uso de los mapas de Elixir (`%{\}`) para mantener el estado general del gimnasio con tiempos de búsqueda eficientes.
- **Lectura y Escritura de Archivos:** Persistencia de datos manual utilizando el módulo `File` (`File.read` y `File.write`) y manipulación de texto para dar formato CSV.
- **Pattern Matching y control de flujo:** Implementación intensa de tuplas `{:ok, ...}` y `{:error, ...}`, uso de `case`, `cond` y `with` para controlar flujos de datos.
- **Acumulación de Errores:** Diseño de un sistema capaz de evaluar múltiples condiciones erróneas de entrada en la misma ejecución (para devolver todas las validaciones fallidas de una sola vez).
- **Pruebas Unitarias (ExUnit):** Implementación de casos de prueba integrados para verificar de forma automatizada las validaciones de datos y el flujo correcto de creación.

## Uso de Inteligencia Artificial

Se utilizó inteligencia artificial como apoyo principal para:
1. **Separación de proyectos y refactorización:** Ayudó a estructurar correctamente los repositorios y comandos de Mix (crear el alias `mix start` para facilidad de ejecución interactiva).
2. **Validaciones robustas con Regex:** Se aprovechó la IA para generar correctamente las expresiones regulares de validación (e.g., aceptar letras y acentos `~r/^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$/`).
3. **Manejo avanzado de control de errores:** Se emplearon sugerencias de la IA para cambiar un patrón estricto de cortocircuito (`with`) a una estructura de acumulación que permitiera mostrar múltiples errores al mismo tiempo y mejorar la experiencia de usuario.
4. **Implementación de Tests:** Apoyo en la formulación de casos realistas en ExUnit para certificar que las nuevas reglas de negocio funcionaran.
