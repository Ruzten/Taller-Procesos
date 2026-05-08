defmodule Item do
  @derive [Jason.Encoder]
  defstruct [:id, :nombre, :cantidad, :precio_unitario]
end

defmodule Carrito_compras do
  def start do
    spawn(fn -> loop([]) end)
  end

  defp loop(items) do
    receive do
      {:agregar_item, item} ->
         nueva = [item | items]
         loop(nueva)
      {:quitar_item, id} ->
        nueva = Enum.reject(items, fn item -> item.id == id end)
        loop(nueva)
      {:total, pid} ->
        x = Enum.map(items, fn item -> item.cantidad * item.precio_unitario end)
        resultado = Enum.sum(x)
        send(pid, resultado)
        loop(items)
      {:listar, pid} ->
        send(pid, items)
        loop(items)
      {:guardar_carrito, pid} ->
        Gestion_archivos.guardar_datos(items)
        send(pid, :guardado_ok)
        loop(items)
      {:vaciar} ->
        loop([0])
      {:detener} ->
        :ok
      end
  end
end

defmodule Gestion_archivos do
  def guardar_datos(items) do
    Json.mapa_json(items)
  end

end

defmodule User do
  def main do
    pid = Carrito_compras.start()
    send(pid, {:agregar_item, %Item{id: 1, nombre: "Laptop", cantidad: 1, precio_unitario: 800}})

    # 3. Agregar un Mouse
    send(pid, {:agregar_item, %Item{id: 2, nombre: "Mouse", cantidad: 2, precio_unitario: 25}})

    # 4. Listar los items (Enviamos self() para recibir la respuesta en la consola)
    send(pid, {:listar, self()})
    receive do
      lista -> IO.inspect(lista, label: "Contenido del Carrito")
    end

    # 5. Obtener el Total
    send(pid, {:total, self()})
    receive do
      total -> IO.puts("El total de la compra es: $#{total}")
    end

    # 6. Quitar un item (el Mouse con ID 2)
    send(pid, {:quitar_item, 2})

    send(pid, {:guardar_carrito, self()})

    receive do
      :guardado_ok -> IO.puts("Confirmación recibida: Archivo escrito.")
    end

    # 8. Ahora sí esseguro detener el proceso
    send(pid, {:detener})
  end
end
