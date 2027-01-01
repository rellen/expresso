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

  # The filters of the picture in the image, of the wrapper of the part and of
  # the SVG.
  defp filters(page) do
    js(page, """
    [
      getComputedStyle(document.querySelector(".screen .image img")).filter,
      getComputedStyle(document.querySelector(".screen .diagram-part")).filter,
      getComputedStyle(document.querySelector(".screen .diagram svg")).filter
    ]
    """)
  end

  test "an image and a part of a diagram dim with the shared opacity, and the SVG does not dim",
       %{page: page, tmp_dir: tmp_dir} do
    %{dim_opacity: opacity} = Expresso.Palette.Builtin.fetch!(:dracula)
    page = open(page, render(Deck, tmp_dir))

    assert filters(page) == ["opacity(1)", "blur(0px) opacity(1)", "opacity(1)"]

    press(page, "j")

    assert filters(page) == [
             "opacity(#{opacity})",
             "blur(0px) opacity(#{opacity})",
             "opacity(1)"
           ]
  end

  test "at a dim contrast of 4.5, the graphics of a light theme do not dim without the option",
       %{page: page, tmp_dir: tmp_dir} do
    {deck, warning} = light_deck(name: "light deck")
    assert warning =~ "a dimmed image, SVG file, embed and video do not dim"

    page = open(page, render(deck, tmp_dir))
    press(page, "j")

    assert filters(page) == ["opacity(1)", "blur(0px) opacity(1)", "opacity(1)"]
  end

  test "the dim_graphic_opacity option dims the graphics of a light theme at a dim contrast of 4.5",
       %{page: page, tmp_dir: tmp_dir} do
    {deck, warning} = light_deck(name: "graphic deck", dim_graphic_opacity: 0.5)
    assert warning =~ "the theme gives --dim-opacity 1.0, so the roles"
    refute warning =~ "image"

    page = open(page, render(deck, tmp_dir))

    assert filters(page) == ["opacity(1)", "blur(0px) opacity(1)", "opacity(1)"]

    press(page, "j")

    assert filters(page) == ["opacity(0.5)", "blur(0px) opacity(0.5)", "opacity(1)"]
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

  test "a box of a tree keeps the blur and the opacity of its filter",
       %{page: page, tmp_dir: tmp_dir} do
    on = [Builder.on(2, state: :dim, set: [opacity: 0.5])]
    boxes = [Builder.node("Ben", at: 2, effect: :blur, on: on)]
    tree = Builder.tree(title: "T", elements: [Builder.node("Ana", elements: boxes)])
    deck = Builder.deck([Builder.slide("tree", elements: [tree])], name: "effects")
    page = open(page, render(deck, tmp_dir))

    filters = fn ->
      js(page, """
      [...document.querySelectorAll("#slide-1 .tree [data-el]")]
        .map((element) => getComputedStyle(element).filter)
      """)
    end

    assert [hidden, hidden] = filters.()
    assert [_, blur] = Regex.run(~r/^blur\(([\d.]+)px\) opacity\(1\)$/, hidden)
    assert String.to_float(blur) > 0

    press(page, "j")
    assert filters.() == List.duplicate("blur(0px) opacity(0.5)", 2)
  end
end
