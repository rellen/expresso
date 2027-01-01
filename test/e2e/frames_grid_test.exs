defmodule Expresso.E2E.FramesGridTest do
  use Expresso.E2E, async: true

  alias Expresso.Builder

  @counts [2, 3, 6, 12]

  # The area inside the margins of A4 in landscape, in CSS pixels.
  @paper %{width: 1047, height: 718}

  defp chart(count, label \\ "Week") do
    Builder.chart(:bar,
      title: "Visits",
      categories: ["Home", "Docs"],
      timeline:
        for n <- 1..count do
          Builder.frame("#{label} #{n}", elements: [Builder.series("Visits", [n, 2 * n])])
        end
    )
  end

  defp tree(count) do
    Builder.tree(
      title: "Teams",
      timeline:
        for n <- 1..count do
          children = [Builder.node("b", elements: [Builder.node("d")]), Builder.node("c")]
          Builder.frame("Week #{n}", elements: [Builder.node("a#{n}", elements: children)])
        end
    )
  end

  defp text(text), do: Builder.text_area(text: text)
  defp column(elements), do: Builder.column(elements: elements)
  defp columns(columns), do: Builder.columns(elements: Enum.map(columns, &column/1))

  # Each place of an element with frames: alone, in a half and in a third of a
  # slide, and in a callout.
  defp slides(element) do
    [
      slide("alone", [element]),
      slide("half", [columns([[text("Left")], [text("Above"), element]])]),
      slide("third", [columns([[text("Left")], [element], [text("Right")]])]),
      slide("notes", [text("Above"), element], notes: "One\n\nTwo\n\nThree"),
      slide("callout", [text("Above"), Builder.callout(:note, elements: [element])],
        notes: "One\n\nTwo\n\nThree"
      )
    ]
  end

  defp slide(name, elements, opts \\ []),
    do: Builder.slide(name, [heading: name, handout: :last, elements: elements] ++ opts)

  # Measure the grid of each page that shows:
  #
  # - `outside`: the copies and the labels that are not inside the element, or
  #   an element that is not inside the body of its slide;
  # - `sizes`: the smallest and the largest width of a drawing;
  # - `labels`: the number of labels that show;
  # - `half`: the width of a copy in a grid with two columns.
  @grids """
  Array.from(document.querySelectorAll(".handout-page"))
    .filter((page) => getComputedStyle(page).display !== "none")
    .map((page) => {
      const box = (element) => element.getBoundingClientRect();
      const inside = (inner, outer) =>
        inner.top >= outer.top - 1 && inner.bottom <= outer.bottom + 1 &&
        inner.left >= outer.left - 1 && inner.right <= outer.right + 1;
      const grid = page.querySelector(".chart-frames, .tree-frames");
      const figure = box(grid.parentElement);
      const labels = Array.from(grid.querySelectorAll("figcaption"));
      const sizes = Array.from(grid.querySelectorAll("svg"), (svg) => {
        const view = svg.viewBox.baseVal;
        const scale = Math.min(box(svg).width / view.width, box(svg).height / view.height);
        return Math.round(scale * view.width);
      });
      return {
        slide: page.querySelector("h1").textContent.trim(),
        page: Math.round(box(page).height),
        outside:
          Array.from(grid.querySelectorAll("svg, figcaption"))
            .filter((part) => !inside(box(part), figure)).length +
          (inside(figure, box(page.querySelector(".slide-main"))) ? 0 : 1),
        sizes: [Math.min(...sizes), Math.max(...sizes)],
        labels: labels.filter((label) => box(label).height > 0).length,
        half: (box(grid).width - parseFloat(getComputedStyle(grid).columnGap)) / 2
      };
    })
  """

  # Each grid is inside its slide, its copies have one size, and it has the
  # label of each frame.
  defp assert_inside(grids, count) do
    assert length(grids) == 5

    for %{"slide" => slide, "sizes" => [least, most]} = grid <- grids do
      assert {slide, grid["outside"], grid["labels"]} == {slide, 0, count}
      assert {slide, most - least <= 1, least > 20} == {slide, true, true}
    end
  end

  for kind <- [:chart, :tree], count <- @counts do
    describe "a #{kind} with #{count} frames" do
      setup %{page: page, tmp_dir: tmp_dir} do
        element =
          if unquote(kind) == :chart, do: chart(unquote(count)), else: tree(unquote(count))

        %{page: open(page, element |> slides() |> Builder.deck() |> render(tmp_dir))}
      end

      @tag Test.use(viewport: @paper)
      test "stays inside its slide on paper", %{page: page} do
        page |> emulate("print") |> js(@grids) |> assert_inside(unquote(count))
      end

      test "stays inside its slide in the handout view", %{page: page} do
        grids = page |> press("p") |> js(@grids)
        assert_inside(grids, unquote(count))

        # A page without notes is as high as the window.
        assert for(%{"slide" => name, "page" => 720} <- grids, do: name) ==
                 ["alone", "half", "third"]
      end
    end
  end

  @tag Test.use(viewport: @paper)
  test "two frames alone on a slide are not smaller than half of the grid",
       %{page: page, tmp_dir: tmp_dir} do
    for {name, element} <- [chart: chart(2), tree: tree(2)] do
      deck = Builder.deck([slide("alone", [element])])
      page = page |> open(render(deck, tmp_dir, "#{name}")) |> emulate("print")

      assert [%{"sizes" => [least, _most], "half" => half}] = js(page, @grids)
      assert least >= half - 1
    end
  end

  @tag Test.use(viewport: @paper)
  test "a label with more than one line does not give its copy a different size",
       %{page: page, tmp_dir: tmp_dir} do
    %{timeline: [long]} = chart(1, "The visits to each page of the documentation in week")
    %{timeline: [_first | rest]} = chart = chart(6)
    element = %{chart | timeline: [long | rest]}

    deck = Builder.deck([slide("long", [columns([[text("Left")], [element]])])])
    page = page |> open(render(deck, tmp_dir)) |> emulate("print")

    assert [%{"sizes" => [size, size], "outside" => 0}] = js(page, @grids)
  end
end
