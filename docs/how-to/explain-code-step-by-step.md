# Explain code step by step

This guide shows how to take the audience through the code of a slide, one group of lines at
each step. To put the code on the slide, see [Show code on a slide](show-code.md). For each
option, see [The code element](../reference/code-element.md).

Use `reveal` to show new lines at each step. Use `highlight` to put in focus the lines that the
audience already sees. A code element takes one of the two options.

## Show the lines in groups

Write `reveal` with a range for each group. Each group shows at its own step. A line that does
not show keeps its space, so the code does not move:

```elixir
defmodule Examples.OverlayCode do
  use Expresso

  slide "code" do
    heading "Code"

    code "elixir" do
      reveal [1..3, 5..6]

      text ~S"""
      defmodule Greeter do
        def greet(name), do: "Hello, #{name}!"
      end

      Greeter.greet("world")
      |> IO.puts()
      """
    end
  end
end

Examples.OverlayCode
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/overlay-code-dark.gif">
  <img alt="The last two lines of the code fade in at step 2" src="https://raw.githubusercontent.com/rellen/expresso/media/overlay-code.gif">
</picture>

With `src`, give the numbers of the file, such as `reveal [40..44, 45..52, 53..58]` for the
excerpt `lines 40..58`. For the steps of a slide, see
[Animate elements in a slide](animate-elements.md). To show the lines one character at a time,
see [Type a text or a line of code](animate-elements.md#type-a-text-or-a-line-of-code).

## Dim the earlier lines

Add `dim true` to `reveal`. Each group of lines dims when the next group shows. A line in no
group, such as an empty line, does not dim:

```elixir
defmodule Examples.OverlayDimCode do
  use Expresso

  slide "dim code" do
    heading "Dim the earlier lines"

    code "elixir" do
      reveal [1..3, 5, 6]
      dim true

      text ~S"""
      defmodule Greeter do
        def greet(name), do: "Hello, #{name}!"
      end

      Greeter.greet("world")
      |> IO.puts()
      """
    end
  end
end

Examples.OverlayDimCode
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/overlay-dim-code-dark.gif">
  <img alt="Each group of lines dims when the next group shows" src="https://raw.githubusercontent.com/rellen/expresso/media/overlay-dim-code.gif">
</picture>

## Point at lines one group at a time

Write `highlight` with a range for each group. Each line shows at each step. At the step
of a group, its lines show in full color with a bar at the left, and the other lines dim:

```elixir
code "elixir" do
  src "lib/my_app/server.ex"
  lines 40..58
  line_numbers true
  highlight [40..44, 45..52, 53..58]
end
```

## Keep the groups on their lines

With `src`, a change above the excerpt moves the lines of the file. Each group then shows other
lines with no error. Give each group by its text, in the form of
[`lines`](show-code.md#find-the-lines-by-their-text). The group starts at the line of `from`
and ends at the line of `to`, inside the excerpt. A group with only `from` is one line. A
group with `to: :block` ends at the end of the block that its first line opens:

```elixir
defmodule Examples.CodeTextGroups do
  use Expresso

  root __DIR__

  slide "the counter" do
    heading "The counter"

    code "elixir" do
      src "counter.ex"
      lines from: "def handle_call(", to: :block
      line_numbers true
      highlight [[from: "def handle_call("], [from: "next = ", to: "{:reply"]]
    end
  end
end

Examples.CodeTextGroups
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/code-text-groups-dark.gif">
  <img alt="The first line of the function is in focus, then the two lines that count and reply" src="https://raw.githubusercontent.com/rellen/expresso/media/code-text-groups.gif">
</picture>

The `from` text must be in the excerpt one time only, and the `to` text must come after it.
Otherwise, the compiler gives an error. One option can hold groups by their text and groups by
their numbers, such as `[1, [from: "next = "]]`.

To keep the numbers, but count them from the excerpt, give `relative true`. Then `1` is the
first line of the excerpt, whatever its number in the file:

```elixir
code "elixir" do
  src "lib/my_app/server.ex"
  lines from: "def handle_call(", to: :block
  relative true
  highlight [1, 2..3]
end
```

A line added inside the excerpt still moves the numbers. Texts move with the code.

## Show the whole code first

The first group of `highlight` is in focus at the first step of the code. To show the
whole code in full color first, write `whole_first true`. The code then takes one step
with no group in focus, as a `pause()` in front of it does.

This deck shows the function `handle_call/3` of the file
`examples/animations/counter.ex`. It finds the lines by their text, and it puts line 13,
then line 14, in focus:

```elixir
defmodule Examples.CodeWholeFirst do
  use Expresso

  slide "the counter" do
    heading "The counter"

    code "elixir" do
      src "examples/animations/counter.ex"
      lines from: "def handle_call(", to: :block
      line_numbers true
      highlight [13, 14]
      whole_first true
    end
  end
end

Examples.CodeWholeFirst
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/code-whole-first-dark.gif">
  <img alt="The whole function shows at step 1, then line 13 and line 14 are in focus" src="https://raw.githubusercontent.com/rellen/expresso/media/code-whole-first.gif">
</picture>

## Change the code with the items of a list

A list with `reveal true` in front of the code takes its steps first, so the groups of
`highlight` come into focus after the last item. Write `at from: 1` in the code element to give
it [a counter of its own](../reference/overlay-options.md#counter-inside-an-element). The code
then shows from step 1, and its first group is in focus with the first item.

## Show each line during a question

A question from the audience can be about a line that dims. The key `d` shows each dimmed line
in full color until the next step. See
[Show dimmed code and charts during a question](present-a-deck.md#show-dimmed-code-and-charts-during-a-question).

In this deck, line 14 dims at the first step. In the recording, the presenter presses `d`,
then `j`:

```elixir
defmodule Examples.CodeUndim do
  use Expresso

  slide "the counter" do
    heading "The counter"

    code "elixir" do
      src "examples/animations/counter.ex"
      lines from: "def handle_call(", to: :block
      line_numbers true
      highlight [13, 14]
    end
  end
end

Examples.CodeUndim
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/code-undim-dark.gif">
  <img alt="The dimmed lines show in full color after d, and the next step dims them again" src="https://raw.githubusercontent.com/rellen/expresso/media/code-undim.gif">
</picture>
