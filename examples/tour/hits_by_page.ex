defmodule HitsByPage do
  @moduledoc "A process that counts the visits to each page."

  use GenServer

  def start_link(_opts), do: GenServer.start_link(__MODULE__, %{}, name: __MODULE__)

  @impl GenServer
  def init(counts), do: {:ok, counts}

  @impl GenServer
  def handle_call({:visit, page}, _from, counts) do
    count = Map.get(counts, page, 0) + 1
    {:reply, count, Map.put(counts, page, count)}
  end
end
