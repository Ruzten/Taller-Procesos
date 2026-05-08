defmodule Json do
  @ruta "data/Carrito.json"

  def mapa_json(datos) do
    case Jason.encode(datos, pretty: true) do
      {:ok, json_string} ->
        File.write(@ruta, json_string)
      {:error, reason} ->
        IO.puts("Error al codificar: #{inspect(reason)}")
    end
  end
end
