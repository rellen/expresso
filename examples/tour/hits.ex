defmodule Hits do
  @moduledoc "A process that counts the visits to a page."

  use GenServer

  def start_link(_opts), do: GenServer.start_link(__MODULE__, 0, name: __MODULE__)

  @impl GenServer
  def init(count), do: {:ok, count}

  @impl GenServer
  def handle_call(:visit, _from, count) do
    count = count + 1
    {:reply, count, count}
  end
end
