defmodule Expresso.E2E.ColumnsAlignTest do
  use Expresso.E2E, async: true

  alias Expresso.Builder

  # The tree is higher than a column, so its svg gets the limit of 72vh.
  defp kinds do
    chain = Enum.reduce(1..4, [], &[Builder.node("n#{&1}", elements: &2)])

    [
      Builder.list(elements: [Builder.item("One"), Builder.item("Two")]),
      Builder.code("elixir", text: "a = 1"),
      Builder.text_area(text: "Text"),
      Builder.table(elements: [Builder.row(["a"]), Builder.row(["b"])]),
      Builder.callout(:tip, elements: [Builder.text_area(text: "Tip")]),
      Builder.image("test/fixtures/dot.png", alt: "", width: "10%"),
      Builder.image("test/fixtures/dot.png", alt: "", width: "10%", window: :macos),
      Builder.diagram("test/fixtures/flow.svg", alt: ""),
      Builder.chart(:bar,
        title: "Chart",
        categories: ["a"],
        elements: [Builder.series("One", [1])]
      ),
      Builder.chart(:bar,
        title: "Frames",
        categories: ["a"],
        timeline:
          for(n <- 1..2, do: Builder.frame("#{n}", elements: [Builder.series("One", [n])]))
      ),
      Builder.tree(title: "Tree", elements: chain),
      Builder.embed("test/fixtures/page.html", title: "Page", fallback: "test/fixtures/dot.png"),
      Builder.embed("test/fixtures/page.html",
        title: "Page",
        fallback: "test/fixtures/dot.png",
        window: :macos
      )
    ]
  end

  defp column(elements, opts \\ []), do: Builder.column([elements: elements] ++ opts)

  defp slide(name, columns, opts \\ []),
    do:
      Builder.slide(name, heading: name, elements: [Builder.columns([elements: columns] ++ opts)])

  # Four columns on each slide, with the same value of the option.
  defp kinds_deck do
    slides =
      for align <- [:top, :center, :bottom], elements <- Enum.chunk_every(kinds(), 4, 4, []) do
        slide("#{align}", Enum.map(elements, &column([&1])), align: align)
      end

    Builder.deck(slides, name: "align")
  end

  # For each column that shows: the value of the option, the kind of the first
  # element, and the distance from the top of the column to the top of the
  # content, and from the bottom of the content to the bottom of the column.
  # The content is the text or the graphic, and not the box of the element.
  @places """
  Array.from(document.querySelectorAll(".column"))
    .filter((column) => column.getClientRects().length > 0)
    .map((column) => {
      const box = column.getBoundingClientRect();
      const parts = Array.from(
        column.querySelectorAll(
          ".item, .text-area, .callout, pre, .table td, img, .diagram > svg, .chart > svg, " +
          ".tree > svg, .chart-frames, .window, .embed-box"
        )
      ).filter((part) => part.getClientRects().length > 0);
      const edge = (side) => parts.map((part) => {
        const padding = side === "top" && part.matches("td") ? getComputedStyle(part).paddingTop : 0;
        return part.getBoundingClientRect()[side] + parseFloat(padding);
      });
      return {
        align: column.dataset.align || null,
        kind: column.firstElementChild.className,
        top: Math.min(...edge("top")) - box.top,
        bottom: box.bottom - Math.max(...edge("bottom"))
      };
    })
  """

  defp assert_aligned(page, count) do
    places = js(page, @places)
    assert length(places) == count

    for %{"align" => align, "kind" => kind, "top" => top, "bottom" => bottom} <- places do
      distance = %{"top" => top, "center" => (top - bottom) / 2, "bottom" => bottom}[align]
      assert abs(distance) < 1.5, "#{align} #{kind}: #{top} px above, #{bottom} px below"
    end
  end

  test "the option puts the content of each element at its place in the present view", %{
    page: page,
    tmp_dir: tmp_dir
  } do
    url = render(kinds_deck(), tmp_dir)

    for {count, index} <- Enum.with_index([4, 4, 4, 1, 4, 4, 4, 1, 4, 4, 4, 1], 1) do
      page |> open(url <> "##{index}") |> wait_for_position("#{index}.1") |> assert_aligned(count)
    end
  end

  test "the handout view and paper keep the place", %{page: page, tmp_dir: tmp_dir} do
    page = page |> open(render(kinds_deck(), tmp_dir)) |> press("p")

    # Each slide with the frames has two pages.
    assert_aligned(page, 51)
    page |> emulate(:print) |> assert_aligned(51)
  end

  test "the value of a column replaces the value of its columns", %{page: page, tmp_dir: tmp_dir} do
    code = Builder.code("elixir", text: "a = 1")
    columns = [column([code]), column([code], align: :bottom)]
    url = render(Builder.deck([slide("replace", columns, align: :top)]), tmp_dir)

    assert [%{"align" => "top"}, %{"align" => "bottom"}] = page |> open(url) |> js(@places)
    assert_aligned(page, 2)
  end

  test "without the option, a list is at the top and a code element is in the center", %{
    page: page,
    tmp_dir: tmp_dir
  } do
    list = Builder.list(elements: [Builder.item("One")])
    columns = [column([list]), column([Builder.code("elixir", text: "a = 1")])]
    url = render(Builder.deck([slide("default", columns)]), tmp_dir)

    assert [list, code] = page |> open(url) |> js(@places)
    assert %{"align" => nil, "top" => 12} = list
    assert_in_delta code["top"], code["bottom"], 1
  end

  test "two elements stay together, and a spacer moves them apart", %{
    page: page,
    tmp_dir: tmp_dir
  } do
    text = Builder.text_area(text: "Text")
    columns = [column([text, text]), column([text, Builder.spacer(), text])]
    url = render(Builder.deck([slide("two", columns, align: :center)]), tmp_dir)

    assert [together, apart] = page |> open(url) |> js(@places)
    assert together["top"] > 100
    assert_in_delta together["top"], together["bottom"], 1
    assert_in_delta apart["top"], 0, 1
    assert_in_delta apart["bottom"], 0, 1
  end
end
