defmodule Expresso.Element.Columns do
  @moduledoc """
  Defines an element that puts its columns side by side

  A `columns` element holds `column` entities, and a column holds the same
  elements as a text box. The theme makes the element a flex row. A column
  without a `width` option takes an equal part of the free space, and a column
  with the option takes that width. Each column takes the `at` option and the
  `on` entity, so a column can show at a step. The `align` option puts the
  elements of each column at its top, at its center or at its bottom.

  A column holds the elements of a text box, a callout and a toc, and not a
  `columns` element or a text box. `docs/reference/placement.md` gives the
  rules.
  """

  use Expresso.Element

  alias Expresso.Element.Column

  @align_values [:top, :center, :bottom]

  @typedoc "The struct of a columns element"
  @type t :: %__MODULE__{}

  defstruct [
              :align,
              :class,
              elements: [],
              __spark_metadata__: nil
            ] ++ Expresso.Overlay.fields()

  @doc """
  Return the values of the `align` option of `columns` and of `column`

      iex> Expresso.Element.Columns.align_values()
      [:top, :center, :bottom]
  """
  @spec align_values() :: [atom()]
  def align_values, do: @align_values

  @doc """
  Make the assigns of the render function from the struct

  The key `overlay` holds the attributes of the overlay contract, from
  `Expresso.Overlay.Render.attributes/1`. A column without an `align` option
  takes the value of the columns element.
  """
  @spec get_assigns(t()) :: map()
  @impl Expresso.Element
  def get_assigns(columns) do
    %__MODULE__{elements: elements, align: align} = columns

    %{
      elements: Enum.map(elements, &align(&1, align)),
      overlay: Expresso.Overlay.Render.attributes(columns)
    }
  end

  defp align(%Column{align: nil} = column, align), do: %{column | align: align}
  defp align(element, _align), do: element

  @doc """
  Make the HTML of a columns element
  """
  @spec render(map()) :: Phoenix.HTML.safe()
  @impl Expresso.Element
  def render(assigns) do
    temple do
      div class: Expresso.Element.classes("columns", assigns[:class]), rest!: @overlay do
        c(&Expresso.Template.render_elements(&1), elements: @elements)
      end
    end
  end
end
