defmodule InventarioTest do
  use ExUnit.Case

  # ── Producto validaciones ────────────────────────────────────────────────────

  test "crea un producto válido correctamente" do
    assert {:ok, p} = Producto.nuevo("P001", "Leche", 2500.0, 10)
    assert p.codigo   == "P001"
    assert p.nombre   == "Leche"
    assert p.precio   == 2500.0
    assert p.cantidad == 10
  end

  test "rechaza código con más de 5 caracteres" do
    assert {:error, _} = Producto.nuevo("TOOLONG", "Pan", 1500.0, 5)
  end

  test "rechaza nombre con números" do
    assert {:error, _} = Producto.nuevo("P002", "Pan123", 1500.0, 5)
  end

  test "rechaza precio negativo" do
    assert {:error, _} = Producto.nuevo("P003", "Arroz", -100.0, 5)
  end

  test "rechaza cantidad negativa" do
    assert {:error, _} = Producto.nuevo("P004", "Cafe", 5000.0, -1)
  end

  # ── Inventario CRUD ──────────────────────────────────────────────────────────

  test "agrega un producto al inventario" do
    {:ok, p} = Producto.nuevo("P001", "Leche", 2500.0, 10)
    {:ok, inv} = Inventario.agregar_producto(Inventario.nuevo(), p)
    assert Map.has_key?(inv, "P001")
  end

  test "no permite códigos duplicados" do
    {:ok, p1} = Producto.nuevo("P001", "Leche", 2500.0, 10)
    {:ok, inv} = Inventario.agregar_producto(Inventario.nuevo(), p1)
    {:ok, p2} = Producto.nuevo("P001", "Pan", 1500.0, 5)
    assert {:error, _} = Inventario.agregar_producto(inv, p2)
  end

  test "elimina un producto existente" do
    {:ok, p} = Producto.nuevo("P001", "Leche", 2500.0, 10)
    {:ok, inv} = Inventario.agregar_producto(Inventario.nuevo(), p)
    {:ok, inv2} = Inventario.eliminar_producto(inv, "P001")
    refute Map.has_key?(inv2, "P001")
  end

  test "retorna error al eliminar producto inexistente" do
    assert {:error, _} = Inventario.eliminar_producto(Inventario.nuevo(), "X999")
  end

  # ── Consultas ────────────────────────────────────────────────────────────────

  test "productos con al menos 2 vocales en el nombre" do
    {:ok, p1} = Producto.nuevo("P001", "Leche", 2500.0, 10)   # 2 vocales: e, e
    {:ok, p2} = Producto.nuevo("P002", "Pan", 1500.0, 5)       # 1 vocal: a
    {:ok, inv} = Inventario.agregar_producto(Inventario.nuevo(), p1)
    {:ok, inv} = Inventario.agregar_producto(inv, p2)

    {:ok, resultado} = Inventario.productos_con_dos_vocales(inv)
    codigos = Enum.map(resultado, fn {c, _} -> c end)

    assert "P001" in codigos
    refute "P002" in codigos
  end

  test "tres productos más caros retorna máximo 3 ordenados desc" do
    inv =
      [{"A001", "Cafe", 5000.0, 3},
       {"A002", "Pan", 1500.0, 5},
       {"A003", "Arroz", 3000.0, 8},
       {"A004", "Leche", 2500.0, 10}]
      |> Enum.reduce(Inventario.nuevo(), fn {c, n, p, q}, acc ->
        {:ok, prod} = Producto.nuevo(c, n, p, q)
        {:ok, inv}  = Inventario.agregar_producto(acc, prod)
        inv
      end)

    {:ok, top3} = Inventario.tres_mas_caros(inv)
    assert length(top3) == 3
    [primero | _] = top3
    assert primero.precio == 5000.0
  end

  test "productos con precio entre dos valores" do
    inv =
      [{"B001", "Cafe", 5000.0, 3},
       {"B002", "Pan", 1500.0, 5},
       {"B003", "Arroz", 3000.0, 8}]
      |> Enum.reduce(Inventario.nuevo(), fn {c, n, p, q}, acc ->
        {:ok, prod} = Producto.nuevo(c, n, p, q)
        {:ok, inv}  = Inventario.agregar_producto(acc, prod)
        inv
      end)

    {:ok, resultado} = Inventario.productos_precio_entre(inv, 2000.0, 4000.0)
    assert String.contains?(resultado, "Arroz")
    refute String.contains?(resultado, "Pan")
  end

  test "agrupar por precio separa correctamente los rangos" do
    inv =
      [{"C001", "Barato", 30_000.0, 1},
       {"C002", "Medio", 75_000.0, 1},
       {"C003", "Caro", 150_000.0, 1}]
      |> Enum.reduce(Inventario.nuevo(), fn {c, n, p, q}, acc ->
        {:ok, prod} = Producto.nuevo(c, n, p, q)
        {:ok, inv}  = Inventario.agregar_producto(acc, prod)
        inv
      end)

    {:ok, grupos} = Inventario.agrupar_por_precio(inv)
    assert length(grupos["menores_50000"])      == 1
    assert length(grupos["entre_50000_100000"]) == 1
    assert length(grupos["mayores_100000"])      == 1
  end
end
