defmodule Expresso.E2E.DimTest do
  use Expresso.E2E, async: true

  import ExUnit.CaptureIO

  alias Expresso.Builder

  # An image and a part of a diagram dim at step 2. Their colors come from
  # their files, so they dim with the shared opacity of the theme.
  defmodule Deck do
    use Expresso

    name "dim deck"
    theme :dracula

    slide "graphics" do
      image "test/fixtures/dot.png" do
        alt "A dot"
        on 2, state: :dim
      end

      diagram "test/fixtures/flow.svg" do
        part "output" do
          on 2, state: :dim
        end
      end
    end
  end

  # Issue #358: at a dim contrast of 4.5, the default theme has
  # `--dim-opacity` 1.0, so a graphic does not dim. The verifier gives a
  # warning for such a deck. The test makes the deck with `Expresso.Builder`,
  # and it asserts the warning. Returns the deck and the warning.
  defp light_deck(opts) do
    slide =
      Builder.slide("graphics",
        elements: [
          Builder.image("test/fixtures/dot.png", alt: "A dot", on: [Builder.on(2, state: :dim)]),
          Builder.diagram("test/fixtures/flow.svg",
            elements: [Builder.part("output", on: [Builder.on(2, state: :dim)])]
          )
        ]
      )

    with_io(:stderr, fn -> Builder.deck([slide], [dim_contrast: 4.5] ++ opts) end)
  end

  # The opacity of the picture in the image, of the wrapper of the part and of
  # the SVG. The part is inside an SVG, where WebKit ignores a filter.
  defp opacities(page) do
    js(page, """
    [
      getComputedStyle(document.querySelector(".screen .image img")).filter,
      getComputedStyle(document.querySelector(".screen .diagram-part")).opacity,
      getComputedStyle(document.querySelector(".screen .diagram svg")).filter
    ]
    """)
  end

  test "an image and a part of a diagram dim with the shared opacity, and the SVG does not dim",
       %{page: page, tmp_dir: tmp_dir} do
    %{dim_opacity: opacity} = Expresso.Palette.Builtin.fetch!(:dracula)
    page = open(page, render(Deck, tmp_dir))

    assert opacities(page) == ["opacity(1)", "1", "opacity(1)"]

    press(page, "j")

    assert opacities(page) == [
             "opacity(#{opacity})",
             "#{opacity}",
             "opacity(1)"
           ]
  end

  test "at a dim contrast of 4.5, the graphics of a light theme do not dim without the option",
       %{page: page, tmp_dir: tmp_dir} do
    {deck, warning} = light_deck(name: "light deck")
    assert warning =~ "a dimmed image, SVG file, embed and video do not dim"

    page = open(page, render(deck, tmp_dir))
    press(page, "j")

    assert opacities(page) == ["opacity(1)", "1", "opacity(1)"]
  end

  test "the dim_graphic_opacity option dims the graphics of a light theme at a dim contrast of 4.5",
       %{page: page, tmp_dir: tmp_dir} do
    {deck, warning} = light_deck(name: "graphic deck", dim_graphic_opacity: 0.5)
    assert warning =~ "the theme gives --dim-opacity 1.0, so the roles"
    refute warning =~ "image"

    page = open(page, render(deck, tmp_dir))

    assert opacities(page) == ["opacity(1)", "1", "opacity(1)"]

    press(page, "j")

    assert opacities(page) == ["opacity(0.5)", "0.5", "opacity(1)"]
  end

  # A tree with an image, an icon, a legend and an outline. At step 2, it dims
  # in three ways: each box has the state, the `highlight` option of the tree
  # dims each box, and the tree has the state. The last tree has frames.
  defp trees do
    dim = [on: [Builder.on(2, state: :dim)]]
    alert = Builder.on(2, state: :alert)

    tree = fn on, options ->
      boxes = [
        Builder.node("Ben", image: "test/fixtures/dot.png", on: [alert | on]),
        Builder.node("Eve", icon: "factory", color: :danger, detail: "Quality", on: on)
      ]

      root = Builder.node("Ana", fields: [site: "Berlin"], elements: boxes)
      Builder.tree([title: "T", color: {:field, "site"}, elements: [root]] ++ options)
    end

    frames = for label <- ["1", "2"], do: Builder.frame(label, elements: [Builder.node("Ana")])

    Builder.deck(
      [
        Builder.slide("state", elements: [tree.(dim[:on], [])]),
        Builder.slide("option", elements: [tree.([], whole_first: true, highlight: ["Ana"])]),
        Builder.slide("tree", elements: [tree.([], dim)]),
        Builder.slide("frames", elements: [Builder.tree([title: "T", timeline: frames] ++ dim)])
      ],
      name: "tree deck",
      theme: :dracula
    )
  end

  # The color of each part of a tree, and the opacity that the part gets from
  # itself and from each element around it.
  defp parts(page, slide, parts) do
    page
    |> js("""
    #{JSON.encode!(parts)}.map(([part, property]) => {
      const element = document.querySelector("#slide-#{slide} " + part);
      let opacity = 1;
      for (let at = element; at; at = at.parentElement) {
        const style = getComputedStyle(at);
        const filter = style.filter.match(/opacity\\(([^)]+)\\)/);
        opacity *= Number(style.opacity) * Number(filter?.[1] ?? 1);
      }
      return [part, getComputedStyle(element)[property], opacity];
    })
    """)
    |> Map.new(fn [part, color, opacity] -> {part, {rgb(color), opacity}} end)
  end

  test "each part of a dimmed box of a tree dims one time, and the same in each way",
       %{page: page, tmp_dir: tmp_dir} do
    %{dim_opacity: opacity} = Expresso.Palette.Builtin.fetch!(:dracula)
    page = open(page, render(trees(), tmp_dir))

    parts = [
      [".tree-node:has(.tree-image) .tree-label", "color"],
      [".tree-outline", "stroke"],
      [".tree-detail", "color"],
      [".tree-icon-svg", "color"],
      [".tree-node:has(.tree-icon) .tree-edge", "stroke"],
      [".tree-line", "stroke"],
      [".tree-image", "color"],
      [".tree-legend li", "color"],
      [".tree-swatch", "backgroundColor"]
    ]

    assert [full, full, full] = for(slide <- 1..3, do: parts(page, slide, parts))

    [state, option, tree] =
      for slide <- 1..3 do
        page |> press("j") |> wait_for_position("#{slide}.2")
        dimmed = parts(page, slide, parts)
        press(page, "j")
        dimmed
      end

    assert state == option
    # The legend is not in a box, so it dims only with the tree.
    legend = [".tree-legend li", ".tree-swatch"]
    assert Map.drop(tree, legend) == Map.drop(state, legend)

    for {part, {color, shown}} <- tree do
      # An image has no dimmed color, so only the image gets an opacity.
      expected = if part == ".tree-image", do: opacity, else: 1
      assert {part, full[part] |> elem(1), shown} == {part, 1, expected}
      assert {part, color} != {part, full[part] |> elem(0)}
    end

    page |> press("j") |> wait_for_position("4.2")
    label = ".tree-frame-label:last-child"
    assert parts(page, 4, [[label, "color"]]) == %{label => tree[".tree-detail"]}
  end

  test "a box of a tree keeps the blur of an effect, and its opacity",
       %{page: page, tmp_dir: tmp_dir} do
    on = [Builder.on(2, state: :dim, set: [opacity: 0.5])]
    boxes = [Builder.node("Ben", at: 2, effect: :blur, on: on)]
    tree = Builder.tree(title: "T", elements: [Builder.node("Ana", elements: boxes)])
    deck = Builder.deck([Builder.slide("tree", elements: [tree])], name: "effects")
    page = open(page, render(deck, tmp_dir))

    styles = fn ->
      js(page, """
      [...document.querySelectorAll("#slide-1 .tree [data-el]")]
        .map((element) => getComputedStyle(element))
        .map((style) => [style.filter, style.opacity])
      """)
    end

    assert [[hidden, "0"], [hidden, "0"]] = styles.()
    assert [_, blur] = Regex.run(~r/^blur\(([\d.]+)px\)$/, hidden)
    assert String.to_float(blur) > 0

    press(page, "j")
    assert styles.() == List.duplicate(["blur(0px)", "0.5"], 2)
  end

  # Issue #890: WebKit ignores a `filter` on an element inside an SVG, and it
  # draws HTML with a filter or an opacity in an SVG at a wrong place.
  test "an element inside an SVG dims with `opacity`, and HTML in an SVG has no filter",
       %{page: page, tmp_dir: tmp_dir} do
    on = [Builder.on(2, state: :dim), Builder.on(3, set: [opacity: 0.3])]
    child = Builder.node("Ben", at: [from: 2], image: "test/fixtures/dot.png", on: on)
    root = Builder.node("Ana", image: "test/fixtures/dot.png", elements: [child])

    points = [Builder.point("a", x: 1, y: 2, on: on), Builder.point("b", x: 2, y: 1)]

    deck =
      Builder.deck(
        [
          Builder.slide("part",
            elements: [
              Builder.diagram("test/fixtures/flow.svg",
                elements: [Builder.part("input", on: on)]
              )
            ]
          ),
          Builder.slide("point",
            elements: [Builder.chart(:scatter, title: "P", elements: points)]
          ),
          Builder.slide("node", elements: [Builder.tree(title: "T", elements: [root])])
        ],
        name: "svg deck",
        theme: :dracula,
        dim_graphic_opacity: 0.5
      )

    page = open(page, render(deck, tmp_dir))

    opacities = fn selector ->
      for step <- 1..3 do
        if step > 1, do: press(page, "j")

        js(page, """
        (() => {
          const style = getComputedStyle(document.querySelector("#{selector}"));
          return [style.opacity, style.filter];
        })()
        """)
      end
    end

    filter = "blur(0px)"

    assert opacities.("#slide-1 .diagram-part[data-el]") ==
             [["1", filter], ["0.5", filter], ["0.3", filter]]

    page |> press("j") |> wait_for_position("2.1")

    assert opacities.("#slide-2 .chart-point-group[data-el]") ==
             [["1", filter], ["0.5", filter], ["0.3", filter]]

    # The text of a box has dimmed colors, so only the image of the box dims.
    page |> press("j") |> wait_for_position("3.1")

    assert opacities.("#slide-3 .tree-node[data-el]") ==
             [["0", filter], ["1", filter], ["0.3", filter]]

    images =
      js(page, """
      [...document.querySelectorAll(".tree-image")]
        .map((image) => getComputedStyle(image))
        .map((style) => [style.filter, style.opacity])
      """)

    assert Enum.uniq(images) == [["none", "1"]]
  end
end
