defmodule Menu do
  @moduledoc "Menú interactivo por consola para el sistema del Gimnasio."

  def iniciar do
    case GestionArchivos.cargar() do
      {:ok, gimnasio} ->
        IO.puts("\n=== Sistema de Gestión del Gimnasio ===")
        loop(gimnasio)

      {:error, motivo} ->
        IO.puts("Error al cargar datos: #{motivo}")
    end
  end

  defp loop(gimnasio) do
    IO.puts("""

    --- Menú Gimnasio ---
    1. Crear socio
    2. Eliminar socio
    3. Inscribir socio en una clase
    4. Desinscribir socio de una clase
    5. Buscar socio por cédula
    6. Listar todos los socios
    7. Listar socios de una clase
    8. Listar clases de un socio
    0. Salir
    """)

    opcion = IO.gets("Seleccione una opción: ") |> String.trim()

    case opcion do
      "1" -> loop(crear_socio(gimnasio))
      "2" -> loop(eliminar_socio(gimnasio))
      "3" -> loop(inscribir_clase(gimnasio))
      "4" -> loop(desinscribir_clase(gimnasio))
      "5" -> buscar_socio(gimnasio); loop(gimnasio)
      "6" -> listar_socios(gimnasio); loop(gimnasio)
      "7" -> socios_por_clase(gimnasio); loop(gimnasio)
      "8" -> clases_de_socio(gimnasio); loop(gimnasio)
      "0" -> IO.puts("¡Hasta luego!")
      _   -> IO.puts("Opción inválida."); loop(gimnasio)
    end
  end

  defp crear_socio(gimnasio) do
    cedula   = IO.gets("Cédula: ")    |> String.trim()
    nombre   = IO.gets("Nombre: ")   |> String.trim()
    edad_str = IO.gets("Edad: ")     |> String.trim()

    edad = case Integer.parse(edad_str) do
      {e, ""} -> e
      _ -> edad_str # Lo pasamos como string para que Socio.nuevo falle la validación de integer
    end

    errores_gimnasio =
      if Map.has_key?(gimnasio, cedula) do
        ["Ya existe un socio con la cédula #{cedula}"]
      else
        []
      end

    case Socio.nuevo(cedula, nombre, edad) do
      {:ok, socio} ->
        if Enum.empty?(errores_gimnasio) do
          {:ok, nuevo_g} = Gimnasio.agregar_socio(gimnasio, socio)
          GestionArchivos.guardar(nuevo_g)
          IO.puts("✓ Socio creado exitosamente.")
          nuevo_g
        else
          imprimir_errores(errores_gimnasio)
          gimnasio
        end

      {:error, errores_socio} ->
        # errores_socio es una lista, la unimos con errores_gimnasio
        errores_totales = errores_socio ++ errores_gimnasio
        imprimir_errores(errores_totales)
        gimnasio
    end
  end

  defp imprimir_errores(errores) do
    Enum.each(errores, fn e -> IO.puts("✗ Error: #{e}") end)
  end

  defp eliminar_socio(gimnasio) do
    cedula = IO.gets("Cédula a eliminar: ") |> String.trim()

    case Gimnasio.eliminar_socio(gimnasio, cedula) do
      {:ok, nuevo_g} ->
        GestionArchivos.guardar(nuevo_g)
        IO.puts("✓ Socio eliminado.")
        nuevo_g

      {:error, motivo} ->
        IO.puts("✗ Error: #{motivo}")
        gimnasio
    end
  end

  defp inscribir_clase(gimnasio) do
    cedula = IO.gets("Cédula del socio: ") |> String.trim()
    clase  = IO.gets("Nombre de la clase: ") |> String.trim()

    case Gimnasio.inscribir_clase(gimnasio, cedula, clase) do
      {:ok, nuevo_g} ->
        GestionArchivos.guardar(nuevo_g)
        IO.puts("✓ Socio inscrito en #{clase}.")
        nuevo_g

      {:error, motivo} ->
        IO.puts("✗ Error: #{motivo}")
        gimnasio
    end
  end

  defp desinscribir_clase(gimnasio) do
    cedula = IO.gets("Cédula del socio: ") |> String.trim()
    clase  = IO.gets("Nombre de la clase: ") |> String.trim()

    case Gimnasio.desinscribir_clase(gimnasio, cedula, clase) do
      {:ok, nuevo_g} ->
        GestionArchivos.guardar(nuevo_g)
        IO.puts("✓ Socio desinscrito de #{clase}.")
        nuevo_g

      {:error, motivo} ->
        IO.puts("✗ Error: #{motivo}")
        gimnasio
    end
  end

  defp buscar_socio(gimnasio) do
    cedula = IO.gets("Cédula a buscar: ") |> String.trim()

    case Gimnasio.buscar_socio(gimnasio, cedula) do
      {:ok, socio} ->
        IO.puts("Cédula: #{socio.cedula}")
        IO.puts("Nombre: #{socio.nombre}")
        IO.puts("Edad:   #{socio.edad}")
        IO.puts("Clases: #{Enum.join(socio.clases, ", ")}")

      {:error, motivo} ->
        IO.puts("✗ #{motivo}")
    end
  end

  defp listar_socios(gimnasio) do
    {:ok, socios} = Gimnasio.listar_socios(gimnasio)

    if Enum.empty?(socios) do
      IO.puts("No hay socios registrados.")
    else
      IO.puts("\n--- Lista de Socios ---")
      Enum.each(socios, fn s ->
        IO.puts("#{s.cedula} | #{s.nombre} | #{s.edad} años | Clases: #{Enum.join(s.clases, ", ")}")
      end)
    end
  end

  defp socios_por_clase(gimnasio) do
    clase = IO.gets("Nombre de la clase: ") |> String.trim()
    {:ok, socios} = Gimnasio.socios_por_clase(gimnasio, clase)

    if Enum.empty?(socios) do
      IO.puts("No hay socios inscritos en #{clase}.")
    else
      IO.puts("\n--- Socios en #{clase} ---")
      Enum.each(socios, fn s -> IO.puts("#{s.cedula} | #{s.nombre}") end)
    end
  end

  defp clases_de_socio(gimnasio) do
    cedula = IO.gets("Cédula del socio: ") |> String.trim()

    case Gimnasio.clases_de_socio(gimnasio, cedula) do
      {:ok, []} ->
        IO.puts("El socio no está inscrito en ninguna clase.")

      {:ok, clases} ->
        IO.puts("Clases del socio: #{Enum.join(clases, ", ")}")

      {:error, motivo} ->
        IO.puts("✗ #{motivo}")
    end
  end
end
