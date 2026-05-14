defmodule Menu do
  @moduledoc "Menú interactivo por consola para el sistema de Inventario."

  def iniciar do
    case ArchivoJSON.cargar() do
      {:ok, inventario} ->
        IO.puts("\n=== Sistema de Inventario de Productos ===")
        loop(inventario)

      {:error, motivo} ->
        IO.puts("Error al cargar datos: #{motivo}")
    end
  end

  defp loop(inventario) do
    IO.puts("""

    --- Menú Inventario ---
    1.  Agregar producto
    2.  Actualizar producto
    3.  Eliminar producto
    4.  Listar productos
    --- Consultas ---
    5.  Productos con al menos 2 vocales en el nombre
    6.  Productos que empiezan y terminan con la misma letra
    7.  Productos con precio menor a un valor
    8.  Los 3 productos más caros
    9.  Productos con precio entre dos valores
    10. Agrupar productos por rango de precio
    0.  Salir
    """)

    opcion = IO.gets("Seleccione una opción: ") |> String.trim()

    case opcion do
      "1"  -> loop(agregar_producto(inventario))
      "2"  -> loop(actualizar_producto(inventario))
      "3"  -> loop(eliminar_producto(inventario))
      "4"  -> listar_productos(inventario); loop(inventario)
      "5"  -> consulta_dos_vocales(inventario); loop(inventario)
      "6"  -> consulta_misma_letra(inventario); loop(inventario)
      "7"  -> consulta_precio_menor(inventario); loop(inventario)
      "8"  -> consulta_tres_caros(inventario); loop(inventario)
      "9"  -> consulta_precio_entre(inventario); loop(inventario)
      "10" -> consulta_agrupar_precio(inventario); loop(inventario)
      "0"  -> IO.puts("¡Hasta luego!")
      _    -> IO.puts("Opción inválida."); loop(inventario)
    end
  end

  # ── CRUD ────────────────────────────────────────────────────────────────────

  defp agregar_producto(inventario) do
    codigo    = IO.gets("Código: ")         |> String.trim()
    nombre    = IO.gets("Nombre: ")         |> String.trim()
    precio_s  = IO.gets("Precio: ")                 |> String.trim()
    cantidad_s = IO.gets("Cantidad: ")              |> String.trim()

    precio = case Float.parse(precio_s) do
      {p, ""} -> p
      _ -> precio_s
    end

    cantidad = case Integer.parse(cantidad_s) do
      {c, ""} -> c
      _ -> cantidad_s
    end

    errores_inventario =
      if Map.has_key?(inventario, codigo) do
        ["Ya existe un producto con el código #{codigo}"]
      else
        []
      end

    case Producto.nuevo(codigo, nombre, precio, cantidad) do
      {:ok, producto} ->
        if Enum.empty?(errores_inventario) do
          {:ok, nuevo_inv} = Inventario.agregar_producto(inventario, producto)
          ArchivoJSON.guardar(nuevo_inv)
          IO.puts("✓ Producto agregado.")
          nuevo_inv
        else
          imprimir_errores(errores_inventario)
          inventario
        end

      {:error, errores_producto} ->
        errores_totales = errores_producto ++ errores_inventario
        imprimir_errores(errores_totales)
        inventario
    end
  end

  defp imprimir_errores(errores) do
    Enum.each(errores, fn e -> IO.puts("✗ Error: #{e}") end)
  end

  defp actualizar_producto(inventario) do
    codigo = IO.gets("Código del producto a actualizar: ") |> String.trim()

    case Inventario.actualizar_producto(inventario, codigo, attrs_actualizar()) do
      {:ok, nuevo_inv} ->
        ArchivoJSON.guardar(nuevo_inv)
        IO.puts("✓ Producto actualizado.")
        nuevo_inv

      {:error, errores_producto} ->
        imprimir_errores(errores_producto)
        inventario
    end
  end

  defp attrs_actualizar do
    nombre_s   = IO.gets("Nuevo nombre: ")   |> String.trim()
    precio_s   = IO.gets("Nuevo precio: ")   |> String.trim()
    cantidad_s = IO.gets("Nueva cantidad: ") |> String.trim()

    []
    |> then(fn acc ->
      if nombre_s != "", do: acc ++ [{:nombre, nombre_s}], else: acc
    end)
    |> then(fn acc ->
      if precio_s != "" do
        case Float.parse(precio_s) do
          {p, ""} -> acc ++ [{:precio, p}]
          _ -> acc ++ [{:precio, precio_s}] # Pasarlo como string para que la validación lo atrape
        end
      else
        acc
      end
    end)
    |> then(fn acc ->
      if cantidad_s != "" do
        case Integer.parse(cantidad_s) do
          {c, ""} -> acc ++ [{:cantidad, c}]
          _ -> acc ++ [{:cantidad, cantidad_s}] # Pasarlo como string para que la validación lo atrape
        end
      else
        acc
      end
    end)
  end

  defp eliminar_producto(inventario) do
    codigo = IO.gets("Código a eliminar: ") |> String.trim()

    case Inventario.eliminar_producto(inventario, codigo) do
      {:ok, nuevo_inv} ->
        ArchivoJSON.guardar(nuevo_inv)
        IO.puts("✓ Producto eliminado.")
        nuevo_inv

      {:error, motivo} ->
        IO.puts("✗ Error: #{motivo}")
        inventario
    end
  end

  defp listar_productos(inventario) do
    {:ok, productos} = Inventario.listar_productos(inventario)

    if Enum.empty?(productos) do
      IO.puts("No hay productos en el inventario.")
    else
      IO.puts("\n--- Inventario ---")
      Enum.each(productos, fn p ->
        IO.puts("#{p.codigo} | #{p.nombre} | $#{formatear_precio(p.precio)} | Cantidad: #{p.cantidad}")
      end)
    end
  end

  defp formatear_precio(precio) when is_float(precio) do
    :erlang.float_to_binary(precio, [{:decimals, 2}])
  end
  defp formatear_precio(precio), do: precio

  # ── CONSULTAS ────────────────────────────────────────────────────────────────

  defp consulta_dos_vocales(inventario) do
    {:ok, resultado} = Inventario.productos_con_dos_vocales(inventario)
    IO.puts("\n--- Productos con ≥2 vocales ---")
    if Enum.empty?(resultado), do: IO.puts("Ninguno.")
    Enum.each(resultado, fn {c, n} -> IO.puts("#{c} | #{n}") end)
  end

  defp consulta_misma_letra(inventario) do
    {:ok, resultado} = Inventario.productos_misma_primera_ultima_letra(inventario)
    IO.puts("\n--- Productos que empiezan y terminan con la misma letra ---")
    if Enum.empty?(resultado), do: IO.puts("Ninguno.")
    Enum.each(resultado, fn p -> IO.puts("#{p.codigo} | #{p.nombre}") end)
  end

  defp consulta_precio_menor(inventario) do
    valor_s = IO.gets("Precio máximo: ") |> String.trim()
    case Float.parse(valor_s) do
      {valor, ""} ->
        {:ok, resultado} = Inventario.productos_precio_menor(inventario, valor)
        IO.puts("\n--- Productos con precio < #{formatear_precio(valor)} ---")
        if Enum.empty?(resultado), do: IO.puts("Ninguno.")
        Enum.each(resultado, fn p -> IO.puts("#{p.nombre} | $#{formatear_precio(p.precio)}") end)
      _ -> IO.puts("✗ Valor inválido.")
    end
  end

  defp consulta_tres_caros(inventario) do
    {:ok, resultado} = Inventario.tres_mas_caros(inventario)
    IO.puts("\n--- Top 3 productos más caros ---")
    if Enum.empty?(resultado), do: IO.puts("Ninguno.")
    Enum.each(resultado, fn p -> IO.puts("#{p.nombre} | $#{formatear_precio(p.precio)}") end)
  end

  defp consulta_precio_entre(inventario) do
    min_s = IO.gets("Precio mínimo: ") |> String.trim()
    max_s = IO.gets("Precio máximo: ") |> String.trim()

    with {min, ""} <- Float.parse(min_s),
         {max, ""} <- Float.parse(max_s) do
      {:ok, resultado} = Inventario.productos_precio_entre(inventario, min, max)
      IO.puts("\n--- Productos entre $#{formatear_precio(min)} y $#{formatear_precio(max)} ---")
      if resultado == "", do: IO.puts("Ninguno."), else: IO.puts(resultado)
    else
      _ -> IO.puts("✗ Valores inválidos.")
    end
  end

  defp consulta_agrupar_precio(inventario) do
    {:ok, grupos} = Inventario.agrupar_por_precio(inventario)
    IO.puts("\n--- Agrupación por precio ---")
    IO.puts("Menores a $50.000:")
    Enum.each(grupos["menores_50000"], fn p -> IO.puts("  #{p.nombre} - $#{formatear_precio(p.precio)}") end)
    IO.puts("Entre $50.000 y $100.000:")
    Enum.each(grupos["entre_50000_100000"], fn p -> IO.puts("  #{p.nombre} - $#{formatear_precio(p.precio)}") end)
    IO.puts("Mayores a $100.000:")
    Enum.each(grupos["mayores_100000"], fn p -> IO.puts("  #{p.nombre} - $#{formatear_precio(p.precio)}") end)
  end
end
