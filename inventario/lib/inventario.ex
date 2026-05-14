defmodule Inventario do
  @moduledoc "Lógica de negocio y consultas del inventario de productos."

  def nuevo(), do: %{}

  # ── CRUD ─────────────────────────────────────────────────────────────────────

  def agregar_producto(inventario, producto) do
    if Map.has_key?(inventario, producto.codigo) do
      {:error, "Ya existe un producto con el código #{producto.codigo}"}
    else
      {:ok, Map.put(inventario, producto.codigo, producto)}
    end
  end

  def actualizar_producto(inventario, codigo, attrs) do
    case Map.get(inventario, codigo) do
      nil ->
        {:error, ["Producto no encontrado"]}

      producto ->
        # Combinar atributos actuales con los nuevos
        nuevo_nombre = Keyword.get(attrs, :nombre, producto.nombre)
        nuevo_precio = Keyword.get(attrs, :precio, producto.precio)
        nueva_cantidad = Keyword.get(attrs, :cantidad, producto.cantidad)

        case Producto.nuevo(codigo, nuevo_nombre, nuevo_precio, nueva_cantidad) do
          {:ok, actualizado} ->
            {:ok, Map.put(inventario, codigo, actualizado)}
          {:error, errores} ->
            {:error, errores}
        end
    end
  end

  def eliminar_producto(inventario, codigo) do
    if Map.has_key?(inventario, codigo) do
      {:ok, Map.delete(inventario, codigo)}
    else
      {:error, "Producto no encontrado"}
    end
  end

  def listar_productos(inventario) do
    {:ok, Map.values(inventario)}
  end

  # ── CONSULTAS CON ENUM ───────────────────────────────────────────────────────

  @doc "1. Productos con al menos dos vocales en el nombre. Retorna [{codigo, nombre}]."
  def productos_con_dos_vocales(inventario) do
    resultado =
      inventario
      |> Map.values()
      |> Enum.filter(fn p ->
        Regex.scan(~r/[aeiouáéíóúAEIOUÁÉÍÓÚ]/, p.nombre) |> length() >= 2
      end)
      |> Enum.map(fn p -> {p.codigo, p.nombre} end)

    {:ok, resultado}
  end

  @doc "2. Productos cuyo nombre comienza y termina con la misma letra."
  def productos_misma_primera_ultima_letra(inventario) do
    resultado =
      inventario
      |> Map.values()
      |> Enum.filter(fn p ->
        nombre = String.downcase(String.trim(p.nombre))
        primera = String.first(nombre)
        ultima  = String.last(nombre)
        primera != nil and primera == ultima
      end)

    {:ok, resultado}
  end

  @doc "3. Productos con precio por debajo de un valor dado."
  def productos_precio_menor(inventario, valor) do
    resultado =
      inventario
      |> Map.values()
      |> Enum.filter(fn p -> p.precio < valor end)

    {:ok, resultado}
  end

  @doc "4. Los tres productos más caros del inventario."
  def tres_mas_caros(inventario) do
    resultado =
      inventario
      |> Map.values()
      |> Enum.sort_by(& &1.precio, :desc)
      |> Enum.take(3)

    {:ok, resultado}
  end

  @doc "5. Productos con precio entre dos valores. Retorna cadena 'Nombre - precio, ...'."
  def productos_precio_entre(inventario, min, max) do
    resultado =
      inventario
      |> Map.values()
      |> Enum.filter(fn p -> p.precio >= min and p.precio <= max end)
      |> Enum.map(fn p ->
        precio_f = if is_float(p.precio), do: :erlang.float_to_binary(p.precio, [{:decimals, 2}]), else: p.precio
        "#{p.nombre} - $#{precio_f}"
      end)
      |> Enum.join(", ")

    {:ok, resultado}
  end

  @doc "6. Agrupa productos por rango de precio: <50000, 50000–100000, >100000."
  def agrupar_por_precio(inventario) do
    productos = Map.values(inventario)

    grupos = %{
      "menores_50000"      => Enum.filter(productos, fn p -> p.precio < 50_000 end),
      "entre_50000_100000" => Enum.filter(productos, fn p -> p.precio >= 50_000 and p.precio <= 100_000 end),
      "mayores_100000"     => Enum.filter(productos, fn p -> p.precio > 100_000 end)
    }

    {:ok, grupos}
  end
end
