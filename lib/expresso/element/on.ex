defmodule Expresso.Element.On do
  @moduledoc """
  Holds a state of an element for a set of steps

  The `on` entity is inside an element. Its first argument is an overlay
  specification, and its options are `state`, `set`, `move_to` and `copy_to`.
  `docs/overlays.md` gives the rules. The transformer expands the
  specification into the `steps` field, and the renderer writes the state and
  the properties as CSS rules.

  `move_to` takes the id of an element in a diagram, or the name of a part in
  a formula. Only an `on` entity of a `part` takes it.
  `Expresso.Element.Diagram.place/1` replaces it with `x` and `y` in `set`
  before the render. `x` and `y` hold the distance from the center of the
  part to the center of that element. `Expresso.Element.Math.place/1` puts
  custom properties into `x` and `y`, and the presenter script measures the
  distance.

  `copy_to` takes a list of targets, and only an `on` entity of a `part`
  takes it. `Expresso.Element.Copy.expand/1` replaces it with one copy of
  the part for each target, from the first step of the entity.
  """

  alias Expresso.Overlay

  @typedoc "The struct of an on entity"
  @type t :: %__MODULE__{
          at: Overlay.t() | nil,
          state: atom() | nil,
          set: keyword() | nil,
          move_to: String.t() | nil,
          copy_to: [String.t()] | nil,
          steps: [pos_integer()] | nil
        }

  defstruct [:at, :state, :set, :move_to, :copy_to, :steps, __spark_metadata__: nil]

  @doc """
  Make the specification of the first argument of an `on` entity

  This function is the custom type of the argument. Spark also calls it with
  the value of the key `on` in the options of an element. In the DSL, an `on`
  entity in that value becomes a list with a module of the DSL, and the error
  then tells where the entity goes.

      iex> {:ok, spec} = Expresso.Element.On.at(from: 3)
      iex> spec.pairs
      [{3, :max}]
  """
  @spec at(term()) :: {:ok, Overlay.t()} | {:error, String.t()}
  def at(term) do
    with {:error, message} <- Overlay.new(term) do
      if entity?(term),
        do:
          {:error,
           "an on entity needs a do block in the DSL. Put it into the do block of the " <>
             "element, such as on 1, state: :alert, and not into the options"},
        else: {:error, message}
    end
  end

  defp entity?(terms) when is_list(terms), do: Enum.any?(terms, &entity?/1)

  defp entity?(term),
    do: is_atom(term) and String.starts_with?(Atom.to_string(term), "Elixir.Expresso.Extension.")
end
