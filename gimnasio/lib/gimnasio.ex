defmodule Gimnasio do
  @moduledoc "Lógica de negocio para la gestión del gimnasio."

  @doc "Retorna un mapa vacío como nuevo gimnasio."
  def nuevo(), do: {:ok, %{}}

  @doc "Agrega un socio al gimnasio."
  def agregar_socio(gimnasio, socio) do
    if Map.has_key?(gimnasio, socio.cedula) do
      {:error, "Ya existe un socio con la cédula #{socio.cedula}"}
    else
      {:ok, Map.put(gimnasio, socio.cedula, socio)}
    end
  end

  @doc "Elimina un socio del gimnasio por cédula."
  def eliminar_socio(gimnasio, cedula) do
    if Map.has_key?(gimnasio, cedula) do
      {:ok, Map.delete(gimnasio, cedula)}
    else
      {:error, "No existe un socio con la cédula #{cedula}"}
    end
  end

  @doc "Inscribe a un socio en una clase."
  def inscribir_clase(gimnasio, cedula, clase) do
    case Map.get(gimnasio, cedula) do
      nil ->
        {:error, "Socio no encontrado"}

      socio ->
        if clase in socio.clases do
          {:error, "El socio ya está inscrito en #{clase}"}
        else
          nuevo_socio = %{socio | clases: socio.clases ++ [clase]}
          {:ok, Map.put(gimnasio, cedula, nuevo_socio)}
        end
    end
  end

  @doc "Desinscribe a un socio de una clase."
  def desinscribir_clase(gimnasio, cedula, clase) do
    case Map.get(gimnasio, cedula) do
      nil ->
        {:error, "Socio no encontrado"}

      socio ->
        if clase not in socio.clases do
          {:error, "El socio no está inscrito en #{clase}"}
        else
          nuevo_socio = %{socio | clases: List.delete(socio.clases, clase)}
          {:ok, Map.put(gimnasio, cedula, nuevo_socio)}
        end
    end
  end

  @doc "Busca un socio por cédula."
  def buscar_socio(gimnasio, cedula) do
    case Map.get(gimnasio, cedula) do
      nil -> {:error, "Socio no encontrado"}
      socio -> {:ok, socio}
    end
  end

  @doc "Lista todos los socios."
  def listar_socios(gimnasio) do
    {:ok, Map.values(gimnasio)}
  end

  @doc "Lista socios inscritos en una clase específica."
  def socios_por_clase(gimnasio, clase) do
    resultado =
      gimnasio
      |> Map.values()
      |> Enum.filter(fn s -> clase in s.clases end)

    {:ok, resultado}
  end

  @doc "Lista las clases de un socio dado su cédula."
  def clases_de_socio(gimnasio, cedula) do
    case Map.get(gimnasio, cedula) do
      nil -> {:error, "Socio no encontrado"}
      socio -> {:ok, socio.clases}
    end
  end
end
