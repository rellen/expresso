defmodule Expresso.TextSpaceTest do
  use ExUnit.Case, async: true

  import Expresso.Test.HTML

  alias Expresso.{Builder, Element}

  @text "<b>Bold</b> <i>italic</i>"

  defmodule IconDeck do
    use Expresso

    slide "icons" do
      text_area(text: ":icon:check: :icon:x:")

      list do
        item(":icon:check: :icon:x:")
      end
    end
  end

  # The HTML of the block that holds a text, in the present view.
  defp inner(elements, selector) do
    elements |> one_slide() |> document() |> screen(selector) |> only!() |> inner()
  end

  defp inner(node), do: node |> LazyHTML.child_nodes() |> LazyHTML.to_html()

  describe "a space between two tags stays in" do
    test "a text area, also with a link" do
      assert inner(Builder.text_area(text: @text), ".text-area > div") == @text

      link = Builder.text_area(text: @text, goto: [slide: 1])
      assert inner(link, ".text-area > a > div") == @text
    end

    test "an item, also with a link" do
      assert inner(Builder.list(elements: [Builder.item(@text)]), ".item > div") == @text

      link = Builder.item(@text, goto: [slide: 1])
      assert inner(Builder.list(elements: [link]), ".item > a > div") == @text
    end

    test "each cell of a table" do
      rows = [Builder.row([@text]), Builder.row([@text, @text])]
      table = Builder.table(header: true, row_header: true, elements: rows)

      assert inner(table, "th[scope=col]") == @text
      assert inner(table, "th[scope=row]") == @text
      assert inner(table, "td") == @text
    end

    test "a quotation" do
      assert inner(Builder.quotation(@text), "blockquote > div") == @text
    end

    test "a footnote, and its copy on the page of the sources" do
      html = @text |> Builder.footnote() |> one_slide() |> document()

      assert html |> screen(".footnote > div") |> only!() |> inner() == @text
      assert [source] = texts(html, ".sources li")
      assert source =~ "Bold italic"
    end

    test "a note of the speaker" do
      html = [] |> one_slide(notes: "**Bold** *italic*") |> document()

      assert [note] = texts(html, ".note")
      assert note =~ "Bold italic"
    end

    test "a text with two icon marks" do
      html = document(IconDeck)

      for selector <- [".text-area > div", ".item > div"] do
        block = html |> screen(selector) |> only!()

        assert [{"svg", _, _}, " ", {"svg", _, _}] =
                 block |> LazyHTML.child_nodes() |> LazyHTML.to_tree()
      end
    end
  end

  describe "the document" do
    test "keeps a line break with its indentation, also in a pre element" do
      text = "<b>a</b>\n  <i>b</i><pre><b>c</b>\n\t<i>d</i></pre>"

      assert inner(Builder.text_area(text: text), ".text-area > div") == text
    end

    test "keeps the space beside a part with steps" do
      text = ~s(<b at="2-">a</b> <i at="3-">b</i>)

      assert Builder.text_area(text: text)
             |> one_slide()
             |> document()
             |> texts(".screen .text-area") == ["a b"]
    end

    test "has no character reference in a comment, a style or a script" do
      text =
        "<!-- <b>a</b> <i>b</i> --><style>/* <b> <i> */</style>" <>
          ~s(<script type="text/plain"><b> <i></script>)

      assert inner(Builder.text_area(text: text), ".text-area > div") == text
    end

    test "keeps the value of an attribute" do
      html =
        [text: ~s(<b title="a> <b">c</b>)] |> Builder.text_area() |> one_slide() |> document()

      assert html |> screen(".text-area b") |> LazyHTML.attribute("title") == ["a> <b"]
    end

    test "has no space in a place where the text has none" do
      assert inner(Builder.text_area(text: "<b>a</b><i>b</i>"), ".text-area > div") ==
               "<b>a</b><i>b</i>"
    end
  end

  describe "keep_spaces/1" do
    test "does not change a text with no white space between two tags" do
      for text <- [
            "",
            "a b",
            "<b>a</b>, <i>b</i>",
            " <b>a</b> ",
            "1 < 2 <b>a</b>",
            "a > <b>b</b>"
          ],
          do: assert(Element.keep_spaces(text) == text)
    end

    test "writes only the first character of the white space as a reference" do
      assert Element.keep_spaces("<br>\n  <b>") == "<br>&#10;  <b>"
      assert Element.keep_spaces("<br/>\t<!-- a --> <b>") == "<br/>&#9;<!-- a -->&#32;<b>"
    end
  end
end
