defmodule Expresso.SubheadingTest do
  use ExUnit.Case, async: true

  import Expresso.Test.HTML

  alias Expresso.Builder

  defmodule Deck do
    use Expresso

    slide "one" do
      heading "The <b>plan</b>"
      subheading "Three parts in <b>ten</b> minutes"
      text_area(text: "The content")
    end
  end

  # A slide template with the sentence above the heading.
  defmodule Template do
    use Expresso.Template

    def render(assigns) do
      temple do
        div class: "above" do
          Phoenix.HTML.raw(@metadata[:subheading])
        end

        h1 do: @metadata[:heading]
      end
    end
  end

  defp subheading(document), do: document |> screen("p.slide-subheading") |> only!()

  test "the subheading is a paragraph with HTML, between the heading and the elements" do
    document = document(Deck)

    assert document |> subheading() |> LazyHTML.query("b") |> LazyHTML.text() == "ten"

    assert count(
             document,
             ".screen .slide-heading-container + p.slide-subheading + .slide-main"
           ) == 1

    # The heading takes plain text.
    assert document |> screen("h1") |> LazyHTML.text() == "The <b>plan</b>"
  end

  test "a space between two tags stays" do
    html = [] |> one_slide(subheading: "<b>Bold</b> <i>italic</i>") |> document()

    assert html |> subheading() |> LazyHTML.text() == "Bold italic"
  end

  test "each page of the handout view shows it, and a slide without the option has no paragraph" do
    slides = [Builder.slide("a", subheading: "A sentence"), Builder.slide("b", heading: "B")]
    document = slides |> Builder.deck() |> document()

    assert texts(document, ".screen .slide-subheading") == ["A sentence"]
    assert texts(document, ".handout-page .slide-subheading") == ["A sentence"]
  end

  test "the name of the slide and the title of the document do not hold it" do
    document =
      [Builder.slide("plan", subheading: "A sentence"), Builder.slide("b", heading: "B")]
      |> Builder.deck()
      |> document()

    assert texts(document, "title") == ["B"]
    assert texts(document, ".menu-name") == ["plan", "B"]
    assert texts(document, ".screen h1.slide-hidden-heading") == ["plan"]

    assert document |> LazyHTML.query(".screen section") |> LazyHTML.attribute("aria-label") ==
             ["Slide 1 of 2: plan", "Slide 2 of 2: B"]
  end

  @tag :tmp_dir
  test "an icon goes into it, and each copy of the icon has its own ids", %{tmp_dir: tmp_dir} do
    svg = ~s|<svg><clipPath id="c"/><path clip-path="url(#c)"/></svg>|
    File.write!(Path.join(tmp_dir, "logo.svg"), svg)

    document =
      []
      |> one_slide([subheading: "By :icon:logo:"], root: tmp_dir, icons: [logo: "logo.svg"])
      |> document()

    ids =
      document
      |> LazyHTML.query(".slide-subheading svg.icon-inline [id]")
      |> LazyHTML.attribute("id")

    assert length(ids) > 1
    assert ids == Enum.uniq(ids)

    assert_raise Spark.Error.DslError, ~r/no icon has the name "nope"/, fn ->
      one_slide([], subheading: ":icon:nope:")
    end
  end

  test "a tag with steps in it is an error" do
    for tag <- [~s(<b at="2-">), ~s(<b at="2" state="alert">), ~s(<b state="alert">)] do
      assert_raise Spark.Error.DslError, ~r/the subheading takes no steps/, fn ->
        one_slide([], subheading: "A #{tag}word</b>")
      end
    end
  end

  test "a slide template of a deck gets it in the metadata" do
    document =
      []
      |> one_slide(heading: "Plan", subheading: "In <b>ten</b> minutes", template: Template)
      |> document()

    assert texts(document, ".screen .above b") == ["ten"]
    assert count(document, ".slide-subheading") == 0
  end

  test "the morph compares its text, and not its tags" do
    signatures =
      ["A <b>word</b>", "A  <em>word</em>", "A sentence", ":icon:check:"]
      |> Enum.map(&Builder.slide(heading: "A word", subheading: &1))
      |> Builder.deck()
      |> document()
      |> screen("p.slide-subheading")
      |> Enum.map(&LazyHTML.attribute(&1, "data-morph-signature"))

    assert [[first], [first], [other], []] = signatures
    assert other != first
    assert first != Expresso.Morph.signature("heading", "A word")
  end
end
