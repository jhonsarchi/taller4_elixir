defmodule ArchivoJSON do
  @moduledoc "Persistencia del inventario usando Jason (JSON)."

  @archivo "productos.json"

  @doc "Carga el inventario desde productos.json. Crea el archivo si no existe."
  def cargar do
    case File.read(@archivo) do
      {:error, :enoent} ->
        File.write!(@archivo, "{}")
        {:ok, %{}}

      {:ok, ""} ->
        {:ok, %{}}

      {:ok, contenido} ->
        case Jason.decode(contenido) do
          {:ok, mapa} ->
            inventario =
              Enum.reduce(mapa, %{}, fn {codigo, datos}, acc ->
                case Producto.nuevo(codigo, datos["nombre"], datos["precio"], datos["cantidad"]) do
                  {:ok, producto} ->
                    Map.put(acc, codigo, producto)
                  {:error, _errores} ->
                    acc # ignorar productos inválidos
                end
              end)

            {:ok, inventario}

          {:error, _} ->
            {:error, "Error al parsear el archivo JSON"}
        end

      {:error, motivo} ->
        {:error, "Error al leer archivo: #{motivo}"}
    end
  end

  @doc "Guarda el inventario completo en productos.json."
  def guardar(inventario) do
    mapa =
      Enum.reduce(inventario, %{}, fn {codigo, p}, acc ->
        precio_json =
          if is_float(p.precio) and trunc(p.precio) * 1.0 == p.precio do
            trunc(p.precio)
          else
            p.precio
          end

        Map.put(acc, codigo, %{
          "nombre"   => p.nombre,
          "precio"   => precio_json,
          "cantidad" => p.cantidad
        })
      end)

    case Jason.encode(mapa, pretty: true) do
      {:ok, json} ->
        case File.write(@archivo, json) do
          :ok -> {:ok, "Datos guardados correctamente"}
          {:error, motivo} -> {:error, "Error al escribir archivo: #{motivo}"}
        end

      {:error, motivo} ->
        {:error, "Error al codificar JSON: #{inspect(motivo)}"}
    end
  end
end
