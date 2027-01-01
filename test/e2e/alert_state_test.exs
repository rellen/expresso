defmodule Expresso.E2E.AlertStateTest do
  use Expresso.E2E, async: true

  alias Expresso.Builder
  alias Expresso.Element.Chart.Encoding
  alias Playwright.Page

  # The elements that the state does not change. A spacer draws nothing.
  @unchanged [:spacer]

  # One slide for each element, and one more where the style sheet has a
  # different rule: a part of a formula, and a line.
  defp examples do
    alert = [on: [Builder.on(2, state: :alert)]]
    text = Builder.text_area(text: "A text")
    diagram = &Builder.diagram("test/fixtures/move.svg", [alt: "A diagram"] ++ &1)
    chart = [title: "Orders", categories: ["2023", "2024"]]

    [
      text_box: Builder.text_box([elements: [text]] ++ alert),
      text_area: Builder.text_area([text: "A text"] ++ alert),
      columns: Builder.columns([elements: [Builder.column(elements: [text])]] ++ alert),
      column: Builder.columns(elements: [Builder.column([elements: [text]] ++ alert)]),
      callout: Builder.callout(:warning, [elements: [text]] ++ alert),
      toc: Builder.toc(alert),
      image: Builder.image("test/fixtures/dot.png", [alt: "A dot", width: "200px"] ++ alert),
      list: Builder.list([elements: [Builder.item("One")]] ++ alert),
      item: Builder.list(elements: [Builder.item("One", alert), Builder.item("Two")]),
      table: Builder.table([elements: [Builder.row(["j", "The next step"])]] ++ alert),
      row: Builder.table(elements: [Builder.row(["j", "The next step"], alert)]),
      quotation: Builder.quotation("A quotation", alert),
      spacer: Builder.spacer(alert),
      code: Builder.code("elixir", [text: "def one, do: 1"] ++ alert),
      math: Builder.math("<math><mi>x</mi></math>", alert),
      part:
        Builder.math(~s(<math><mi data-part="x">x</mi><mo>=</mo><mn>1</mn></math>),
          elements: [Builder.part("x", alert)]
        ),
      part: diagram.(elements: [Builder.part("token", alert)]),
      copy:
        diagram.(
          elements: [
            Builder.part("token", copies: [Builder.copy("target", [at: [from: 1]] ++ alert)])
          ]
        ),
      diagram: diagram.(alert),
      embed: Builder.embed("test/fixtures/page.html", [title: "A page"] ++ alert),
      video:
        Builder.video(
          "test/fixtures/clip.webm",
          [title: "A clip", poster: "test/fixtures/dot.png"] ++ alert
        ),
      audio: Builder.audio("test/fixtures/chime.wav", [title: "A chime"] ++ alert),
      qr_code: Builder.qr_code("https://example.com", alert),
      chart: Builder.chart(:bar, chart ++ [elements: [Builder.series("A", [1, 2])]] ++ alert),
      series: Builder.chart(:bar, chart ++ [elements: [Builder.series("A", [1, 2], alert)]]),
      point:
        Builder.chart(:scatter,
          title: "Points",
          elements: [
            Builder.point("a", [x: 1, y: 2] ++ alert),
            Builder.point("b", x: 2, y: 1)
          ]
        ),
      tree: Builder.tree([title: "The plant", elements: [Builder.node("Ana")]] ++ alert),
      node:
        Builder.tree(
          title: "The plant",
          elements: [Builder.node("Ana", elements: [Builder.node("Ben", alert)])]
        ),
      stat: Builder.stat(1250, [label: "orders"] ++ alert),
      icon: Builder.icon("rocket", [label: "A rocket"] ++ alert),
      footnote: Builder.footnote("A source.", alert),
      shape:
        Builder.shape(
          :rect,
          [at: [from: 1], x: "30%", y: "30%", width: "30%", height: "30%"] ++ alert
        ),
      shape: Builder.shape(:line, [from: ["20%", "20%"], to: ["60%", "60%"]] ++ alert)
    ]
  end

  # The name of each entity of the DSL that holds an `on` entity.
  defp with_on(entities) do
    Enum.flat_map(entities, fn entity ->
      children = entity.entities |> Keyword.values() |> List.flatten() |> with_on()
      if List.wrap(entity.entities[:on]) == [], do: children, else: [entity.name | children]
    end)
  end

  @tag Test.use(viewport: %{width: 640, height: 360})
  test "the state changes the picture of each element that takes it",
       %{page: page, tmp_dir: tmp_dir} do
    [section] = Expresso.Extension.sections()
    examples = examples()

    assert examples |> Keyword.keys() |> Enum.uniq() |> Enum.sort() ==
             section.entities |> with_on() |> Enum.uniq() |> Enum.sort()

    slides =
      for {name, element} <- examples,
          do: Builder.slide(to_string(name), section: to_string(name), elements: [element])

    # The browser loads the content of a frame and of a player late.
    css = """
    iframe, video, audio { visibility: hidden; }
    .no-alert * { --alert: 0 !important; }
    """

    deck = Builder.deck(slides, name: "alert", progress: false, css: css)

    page = open(page, render(deck, tmp_dir))

    unchanged =
      for {{name, _element}, index} <- Enum.with_index(examples, 1) do
        page |> press("j") |> wait_for_position("#{index}.2")
        picture = Page.screenshot!(page)
        js(page, ~s|document.body.classList.add("no-alert")|)
        without_state = Page.screenshot!(page)
        js(page, ~s|document.body.classList.remove("no-alert")|)
        again = Page.screenshot!(page)

        refute different?(page, picture, again), "the picture of #{name} is not stable"
        changed = different?(page, picture, without_state)
        press(page, "j")
        if not changed, do: name
      end

    assert Enum.reject(unchanged, &is_nil/1) == @unchanged
  end

  # Tell if two pictures are different. The browser can draw an edge with a
  # difference of one level of a color when it draws only a part of the page
  # again, so a small difference does not count.
  defp different?(page, one, two) do
    js(page, """
    (async (pictures) => {
      const [one, two] = await Promise.all(pictures.map(async (png) => {
        const image = new Image();
        image.src = "data:image/png;base64," + png;
        await image.decode();
        const context = new OffscreenCanvas(image.width, image.height).getContext("2d");
        context.drawImage(image, 0, 0);
        return context.getImageData(0, 0, image.width, image.height).data;
      }));
      return one.some((value, at) => Math.abs(value - two[at]) > 32);
    })(#{JSON.encode!(Enum.map([one, two], &Base.encode64/1))})
    """)
  end

  defp boxes do
    alert = Builder.on(2, state: :alert)

    nodes = [
      Builder.node("Ben", on: [alert]),
      Builder.node("Eve", on: [alert, Builder.on(2, state: :dim)])
    ]

    tree = Builder.tree(title: "The plant", elements: [Builder.node("Ana", elements: nodes)])
    Builder.deck([Builder.slide("tree", elements: [tree])], name: "boxes")
  end

  # The width and the color of the outline of each box with the state.
  defp outlines(page) do
    page
    |> js("""
    [...document.querySelectorAll("#slide-1 .tree-outline")].map((outline) => {
      const style = getComputedStyle(outline);
      return [style.strokeWidth, style.stroke];
    })
    """)
    |> Enum.map(fn [width, color] -> {width, rgb(color)} end)
  end

  test "the outline of a box of a tree shows at its step, and it dims with the box",
       %{page: page, tmp_dir: tmp_dir} do
    page = open(page, render(boxes(), tmp_dir))
    assert [{"0px", _}, {"0px", _}] = outlines(page)

    page |> press("j") |> wait_for_position("1.2")

    [text, dimmed] =
      js(page, """
      ["--text", "--text-dim"].map((name) => {
        const probe = document.body.appendChild(document.createElement("i"));
        probe.style.color = `var(${name})`;
        return getComputedStyle(probe).color;
      })
      """)

    assert text != dimmed
    assert outlines(page) == [{"3px", rgb(text)}, {"3px", rgb(dimmed)}]
  end

  for {scheme, color} <- [light: "rgb(0, 0, 0)", dark: "rgb(255, 255, 255)"] do
    @tag Test.use(forced_colors: :active, color_scheme: scheme)
    test "the outline of a box has the color of the text in forced colors with the #{scheme} color scheme",
         %{page: page, tmp_dir: tmp_dir} do
      page = open(page, render(boxes(), tmp_dir))
      page |> press("j") |> wait_for_position("1.2")
      assert outlines(page) == List.duplicate({"3px", unquote(color)}, 2)
    end
  end

  # A point for each symbol, with the name of its symbol as the label.
  defp points(kind, options) do
    points =
      for {symbol, index} <- Enum.with_index(Encoding.symbols(), 1) do
        size = if kind == :bubble, do: [size: index], else: []
        on = [Builder.on(2, state: :alert)]
        Builder.point(to_string(symbol), [x: index, y: index, symbol: symbol, on: on] ++ size)
      end

    chart = Builder.chart(kind, [title: "Points", labels: :all, elements: points] ++ options)
    Builder.slide(to_string(kind), elements: [chart])
  end

  # The outline of each point: its width, its color and its radius. Then the
  # distances from its center to the farthest edge of the mark and to the
  # label, and the color of the label.
  defp circles(page, slide) do
    js(page, """
    [...document.querySelectorAll("#slide-#{slide} .chart-point-group")].map((point) => {
      const box = (name) => point.querySelector(name).getBoundingClientRect();
      const outline = box(".chart-point-outline");
      const [x, y] = [outline.left + outline.width / 2, outline.top + outline.height / 2];
      const [mark, label] = [box(".chart-point"), box(".chart-point-label")];
      const { strokeWidth, stroke } = getComputedStyle(point.querySelector(".chart-point-outline"));
      return {
        width: strokeWidth,
        color: stroke,
        radius: outline.width / 2,
        mark: Math.max(x - mark.left, mark.right - x, y - mark.top, mark.bottom - y),
        label: Math.hypot(
          Math.max(label.left - x, x - label.right, 0),
          Math.max(label.top - y, y - label.bottom, 0)
        ),
        text: getComputedStyle(point.querySelector(".chart-point-label")).fill
      };
    })
    """)
  end

  test "the outline of a point is around its mark, and its label is outside the outline",
       %{page: page, tmp_dir: tmp_dir} do
    deck = Builder.deck([points(:scatter, []), points(:bubble, effect: :grow)], name: "points")
    page = open(page, render(deck, tmp_dir))

    for slide <- 1..2 do
      assert page |> circles(slide) |> Enum.map(& &1["width"]) == List.duplicate("0px", 6)
      page |> press("j") |> wait_for_position("#{slide}.2")

      for circle <- circles(page, slide) do
        assert circle["width"] == "3px"
        assert rgb(circle["color"]) == rgb(circle["text"])
        assert circle["mark"] < circle["radius"]
        assert circle["radius"] < circle["label"]
      end

      press(page, "j")
    end
  end
end
