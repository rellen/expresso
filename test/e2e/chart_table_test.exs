defmodule Expresso.E2E.ChartTableTest do
  use Expresso.E2E, async: true

  alias Expresso.Builder

  # A chart in the right half of a slide. Its table has a column for each of 12
  # frames.
  defp deck do
    chart =
      Builder.chart(:bar,
        title: "Visits",
        categories: ["Home", "Docs"],
        timeline:
          for n <- 1..12 do
            Builder.frame("Week #{n}", elements: [Builder.series("Visits", [n, 2 * n])])
          end
      )

    columns =
      for element <- [Builder.text_area(text: "Left"), chart],
          do: Builder.column(elements: [element])

    Builder.deck([Builder.slide("wide", elements: [Builder.columns(elements: columns)])])
  end

  # The width of A4 in landscape inside its margins, in CSS pixels. A browser
  # makes each page of the print smaller when the document is wider than that.
  @tag Test.use(viewport: %{width: 1047, height: 718})
  test "a table with many columns does not make the document wider than the page", %{
    page: page,
    tmp_dir: tmp_dir
  } do
    width = "document.documentElement.scrollWidth"
    page = open(page, render(deck(), tmp_dir))

    assert {"present", js(page, width)} == {"present", 1047}
    assert {"paper", page |> emulate(:print) |> js(width)} == {"paper", 1047}
    page |> emulate(:screen) |> press("p")
    assert {"handout", js(page, width)} == {"handout", 1047}
  end

  # The element that cuts the caption: its `display`, its width and its height.
  @cut """
  (() => {
    let element = document.querySelector("#slide-1 .chart-table caption");
    while (getComputedStyle(element).clipPath === "none") element = element.parentElement;
    const box = element.getBoundingClientRect();
    return [getComputedStyle(element).display, box.width, box.height];
  })()
  """

  # Firefox does not cut the caption when the rule is on the table. Chromium
  # cuts it, so the test examines the element that has the rule.
  test "a block of 1 px cuts the table with its caption", %{page: page, tmp_dir: tmp_dir} do
    page = open(page, render(deck(), tmp_dir))
    assert js(page, @cut) == ["block", 1, 1]
  end

  test "a screen reader gets the table with its caption, its headers and its values", %{
    context: context,
    page: page,
    tmp_dir: tmp_dir
  } do
    open(page, render(deck(), tmp_dir))
    session = Playwright.BrowserContext.new_cdp_session!(context, page)
    %{"nodes" => nodes} = Playwright.CDPSession.send!(session, "Accessibility.getFullAXTree")

    names =
      for %{"ignored" => false, "role" => %{"value" => role}, "name" => %{"value" => name}} <-
            nodes,
          reduce: %{},
          do: (names -> Map.update(names, role, [name], &(&1 ++ [name])))

    assert names["table"] == ["Visits"]
    assert names["columnheader"] == for(n <- 1..12, do: "Week #{n}")
    assert names["rowheader"] == ["Home", "Docs"]
    assert length(names["row"]) == 3
    assert "24" in names["cell"]
  end
end
