defmodule GimnasioTest do
  use ExUnit.Case
  doctest Gimnasio

  test "crea un gimnasio vacio" do
    assert Gimnasio.nuevo() == {:ok, %{}}
  end

  test "Socio.nuevo valida la cédula correctamente" do
    assert {:error, ["La cédula solo debe contener números"]} = Socio.nuevo("123A", "Juan", 25)
    assert {:ok, %Socio{}} = Socio.nuevo("12345", "Juan", 25)
  end

  test "Socio.nuevo valida el nombre correctamente" do
    assert {:error, ["El nombre solo debe estar compuesto por letras y espacios"]} = Socio.nuevo("123", "Juan123", 25)
    assert {:ok, %Socio{nombre: "Juan Perez"}} = Socio.nuevo("123", "Juan Perez", 25)
  end

  test "Gimnasio puede agregar un socio y buscarlo" do
    {:ok, gimnasio} = Gimnasio.nuevo()
    {:ok, socio} = Socio.nuevo("1010", "Maria", 30)

    {:ok, gimnasio_actualizado} = Gimnasio.agregar_socio(gimnasio, socio)
    
    assert {:ok, ^socio} = Gimnasio.buscar_socio(gimnasio_actualizado, "1010")
    assert {:error, "Socio no encontrado"} = Gimnasio.buscar_socio(gimnasio_actualizado, "9999")
  end
end
