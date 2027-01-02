defmodule Expresso.CodeIndentTest do
  use ExUnit.Case, async: true

  import Expresso.Test.HTML

  alias Expresso.{Builder, Highlight}

  @moduletag :tmp_dir

  @nested ~S'''
  defmodule Site do
    defmodule Hits do
      def handle_call(:visit, _from, count) do

        {:reply, count + 1, count + 1}
      end

      def help do
        """
        Count with "visit"

            Hits.visit()
        """
      end
    end
  end
  '''

  # The code element of a deck that shows a file with the text.
  defp code(text, %{tmp_dir: tmp_dir}, lang \\ "elixir", opts) do
    path = Path.join(tmp_dir, "code.txt")
    File.write!(path, text)

    opts = if lang, do: [lang: lang] ++ opts, else: opts

    [src: path]
    |> Keyword.merge(opts)
    |> Builder.code()
    |> one_slide()
    |> document()
    |> screen(".code")
  end

  defp lines(code), do: texts(code, ".line")

  @handle_call [
    "def handle_call(:visit, _from, count) do\n",
    "\u200B\n",
    "  {:reply, count + 1, count + 1}\n",
    "end\n"
  ]

  test "an excerpt starts at the left edge, and its lines keep their relative indent", context do
    assert @nested |> code(context, lines: [from: "def handle_call", to: :block]) |> lines() ==
             @handle_call

    assert @nested |> code(context, lines: 3..6) |> lines() == @handle_call
  end

  test "an excerpt with no lexer starts at the left edge", context do
    assert @nested |> code(context, nil, lines: 3..6) |> lines() == @handle_call
  end

  test "an excerpt with no shared indent, a whole file and a text do not change", context do
    assert @nested |> code(context, lines: 1..2) |> lines() ==
             ["defmodule Site do\n", "  defmodule Hits do\n"]

    assert "  a\n    b\n" |> code(context, []) |> lines() == ["  a\n", "    b\n"]

    text = "elixir" |> Builder.code(text: "  a\n    b") |> one_slide() |> document()
    assert text |> screen(".code") |> lines() == ["  a\n", "    b\n"]
  end

  test "only the exact tabs and spaces that each line shares go away", context do
    for lang <- [nil, "elixir"] do
      assert "\t  a\n\t\tb\n" |> code(context, lang, lines: 1..2) |> lines() == ["  a\n", "\tb\n"]
      assert "\ta\n  b\n" |> code(context, lang, lines: 1..2) |> lines() == ["\ta\n", "  b\n"]
    end
  end

  test "a line with no text does not count", context do
    for lang <- [nil, "elixir"] do
      assert "    a\n  \n\t\n      \n    b\n" |> code(context, lang, lines: 1..5) |> lines() ==
               ["a\n", "\u200B\n", "\u200B\t\n", "\u200B  \n", "b\n"]

      assert "\n  \n" |> code(context, lang, lines: 1..2) |> lines() == ["\u200B\n", "\u200B  \n"]
    end
  end

  test "the groups read the text and the numbers of the file", context do
    groups = [[from: "      {:reply", to: "\n    end"], [from: "    def handle_call"]]
    code = code(@nested, context, lines: 3..6, line_numbers: true, highlight: groups)

    assert texts(code, ".line-number") == ["3", "4", "5", "6"]

    # The lines 5 and 6 are one group, the line 3 is one group, and the line 4
    # is the group of the other lines.
    assert [one, two, three, three] =
             code |> LazyHTML.query(".line") |> Enum.flat_map(&LazyHTML.attribute(&1, "data-el"))

    assert Enum.uniq([one, two, three]) == [one, two, three]
  end

  test "the indent of wrap is the indent that the slide shows", context do
    code = code(@nested, context, lines: 3..6, wrap: true)

    assert code |> LazyHTML.query(".line") |> Enum.flat_map(&LazyHTML.attribute(&1, "style")) ==
             ["--indent: 0ch", "--indent: 0ch", "--indent: 2ch", "--indent: 0ch"]
  end

  test "the lexer reads the indent, so the colors do not change" do
    heredoc = @nested |> String.split("\n") |> Enum.slice(7..13) |> Enum.join("\n")

    tokens = fn opts ->
      for line <- Highlight.lines(heredoc, "elixir", opts),
          {"span", attributes, [text]} <- LazyHTML.to_tree(LazyHTML.from_fragment(line)),
          text != "\u200B\n",
          do: {attributes, String.trim(text)}
    end

    assert tokens.(drop_indent: "    ") == tokens.([])
    assert hd(Highlight.lines(heredoc, "elixir", drop_indent: "    ")) =~ ~r/^<span[^>]*>def /
  end
end
