defmodule TallerProceso do
  use Application

  def start(_type, _args) do
    User.main()
    {:ok, self()}
  end

end
