defmodule Producto do
  @moduledoc "Struct y validaciones del producto del inventario."

  defstruct [:codigo, :nombre, :precio, :cantidad]

  @doc "Crea un nuevo producto con todas las validaciones."
  def nuevo(codigo, nombre, precio, cantidad) do
    codigo_trim = if is_binary(codigo), do: String.trim(codigo), else: ""
    nombre_trim = if is_binary(nombre), do: String.trim(nombre), else: ""

    errores = []

    errores =
      cond do
        codigo_trim == "" -> ["El código es obligatorio" | errores]
        String.length(codigo_trim) > 5 -> ["El código debe tener máximo 5 caracteres" | errores]
        true -> errores
      end

    errores =
      cond do
        nombre_trim == "" -> ["El nombre es obligatorio" | errores]
        not Regex.match?(~r/^[a-zA-ZáéíóúÁÉÍÓÚüÜñÑ\s]+$/, nombre_trim) -> ["El nombre solo puede contener letras y espacios" | errores]
        true -> errores
      end

    errores =
      cond do
        not is_number(precio) or precio < 0 -> ["El precio debe ser un número mayor o igual a 0" | errores]
        true -> errores
      end

    errores =
      cond do
        not is_integer(cantidad) or cantidad < 0 -> ["La cantidad debe ser un número entero mayor o igual a 0" | errores]
        true -> errores
      end

    if Enum.empty?(errores) do
      {:ok,
       %Producto{
         codigo: codigo_trim,
         nombre: nombre_trim,
         precio: precio,
         cantidad: cantidad
       }}
    else
      {:error, Enum.reverse(errores)}
    end
  end
end
