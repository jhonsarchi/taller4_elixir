defmodule GestionArchivos do
  @moduledoc "Lectura y escritura del archivo CSV de socios."

  @archivo "socios.csv"
  @cabecera "cedula,nombre,edad,clases"

  @doc "Carga los socios desde el CSV. Crea el archivo si no existe."
  def cargar do
    case File.read(@archivo) do
      {:error, :enoent} ->
        File.write!(@archivo, @cabecera <> "\n")
        {:ok, %{}}

      {:ok, contenido} ->
        gimnasio =
          contenido
          |> String.split("\n", trim: true)
          |> Enum.drop(1)
          |> Enum.reduce(%{}, fn linea, acc ->
            case String.split(linea, ",", parts: 4) do
              [cedula, nombre, edad_str, clases_str] ->
                case Integer.parse(String.trim(edad_str)) do
                  {edad, ""} ->
                    case Socio.nuevo(cedula, nombre, edad) do
                      {:ok, socio} ->
                        clases =
                          case String.trim(clases_str) do
                            "" -> []
                            c  -> String.split(c, ";", trim: true)
                          end
                        socio_con_clases = %{socio | clases: clases}
                        Map.put(acc, cedula, socio_con_clases)
                      {:error, _} ->
                        acc
                    end
                  _ ->
                    acc
                end

              _ ->
                acc
            end
          end)

        {:ok, gimnasio}

      {:error, motivo} ->
        {:error, "Error al leer archivo: #{motivo}"}
    end
  end

  @doc "Guarda todos los socios en el CSV."
  def guardar(gimnasio) do
    filas =
      gimnasio
      |> Map.values()
      |> Enum.map(fn s ->
        clases = Enum.join(s.clases, ";")
        "#{s.cedula},#{s.nombre},#{s.edad},#{clases}"
      end)

    contenido = Enum.join([@cabecera | filas], "\n") <> "\n"

    case File.write(@archivo, contenido) do
      :ok -> {:ok, "Datos guardados correctamente"}
      {:error, motivo} -> {:error, "Error al guardar: #{motivo}"}
    end
  end
end
