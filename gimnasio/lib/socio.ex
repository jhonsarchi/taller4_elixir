defmodule Socio do
  @moduledoc "Struct y validaciones del socio del gimnasio."

  defstruct [:cedula, :nombre, :edad, clases: []]

  @doc "Crea un nuevo socio con validaciones."
  def nuevo(cedula, nombre, edad) do
    cedula_trim = if is_binary(cedula), do: String.trim(cedula), else: ""
    nombre_trim = if is_binary(nombre), do: String.trim(nombre), else: ""

    errores = []

    errores =
      cond do
        cedula_trim == "" -> ["La cédula es obligatoria" | errores]
        not Regex.match?(~r/^[0-9]+$/, cedula_trim) -> ["La cédula solo debe contener números" | errores]
        true -> errores
      end

    errores =
      cond do
        nombre_trim == "" -> ["El nombre es obligatorio" | errores]
        not Regex.match?(~r/^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$/, nombre_trim) -> ["El nombre solo debe estar compuesto por letras y espacios" | errores]
        true -> errores
      end

    errores =
      cond do
        not is_integer(edad) or edad <= 0 -> ["La edad debe ser un número entero positivo" | errores]
        true -> errores
      end

    if Enum.empty?(errores) do
      {:ok, %Socio{cedula: cedula_trim, nombre: nombre_trim, edad: edad, clases: []}}
    else
      {:error, Enum.reverse(errores)}
    end
  end
end
