# Explain a formula step by step

This guide shows how to write a formula in LaTeX and how to give a name to its parts. It shows
how to color each part, show it or put an outline around it at its own step. It also shows a
derivation with a line at each step. For each option, see
[the math element](../reference/math-element.md). To show where each symbol of a new line
comes from, see [Show the steps of a proof](show-the-steps-of-a-proof.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-parts-dark.gif">
  <img alt="The discriminant of the quadratic formula gets a color, and an outline goes around the denominator" src="https://raw.githubusercontent.com/rellen/expresso/media/math-parts.gif">
</picture>

## Write a formula in LaTeX

Give the LaTeX to the `tex` option of a `math` element. Use the `~S` sigil, so that Elixir
does not change a `\`:

```elixir
slide "the formula" do
  math tex: ~S"x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}"
end
```

The render runs [Temml](https://temml.org) in Node, so the computer that renders the deck
needs Node on the `PATH`. Expresso holds its own copy of Temml, so you do not install a
package of npm.

## Color a part of a formula at a step

1. Give a name to each sub-term that changes, with `\part{name}{...}`.
2. Put the LaTeX in a `tex` call inside the block of the `math` element.
3. Add a `part` entity with that name. Give it `at`, `effect` or `on` entities.

```elixir
defmodule Examples.MathParts do
  use Expresso

  slide "the quadratic formula" do
    heading "The quadratic formula"

    math do
      tex ~S"x = \frac{-b \pm \sqrt{\part{disc}{b^2 - 4ac}}}{\part{den}{2a}}"

      part "disc" do
        on [from: 2], set: [color: "var(--accent)"]
      end

      part "den" do
        on 3, state: :alert
      end
    end
  end
end

Examples.MathParts
```

At step 2 the discriminant gets the accent color, and at step 3 an outline goes around the
denominator. A part takes `set: [color: ...]`, `state: :dim`, `state: :alert`, `at` for a
part that shows later, and `set: [x: ..., y: ...]` for a part that moves.

## Show a derivation line by line

1. Give the `math` element a `line` entity for each line.
2. Give each line its relation as the first argument, and its term in `tex`.
3. Give a reason in `why`, as plain text.
4. Add `reveal true` to show each line at its own step.

```elixir
defmodule Examples.MathLines do
  use Expresso

  slide "complete the square" do
    heading "Complete the square"

    math do
      reveal true
      line tex: ~S"x^2 + 6x + 5 = 0"
      line ~S"\iff", tex: ~S"x^2 + 6x + 9 = 4", why: "add 4"
      line ~S"\iff", tex: ~S"(x + 3)^2 = 4", why: "a square"
      line ~S"\iff", tex: ~S"x + 3 = \pm 2", why: "a root"
      line ~S"\iff", tex: ~S"x = -1 \text{ or } x = -5"
    end
  end
end

Examples.MathLines
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-lines-dark.gif">
  <img alt="The derivation of a quadratic equation, one line at each step" src="https://raw.githubusercontent.com/rellen/expresso/media/math-lines.gif">
</picture>

The slide opens at step 0 with the heading and no line. The first line shows at step 1.

The lines align on their relations, and the reasons are in a column at the right. Each line
is a part with the name `line1`, `line2` and so on. Thus a `part` entity with that name can
give the line an `on` entity.

## Use each occurrence of a symbol

A part with `each` names each occurrence of a symbol, such as each `x` of a polynomial. One
entry then colors each occurrence, and one `copy_to` puts a copy of a part in the place of
each occurrence.

```elixir
defmodule Examples.MathEach do
  use Expresso

  # One part names each x of the polynomial, so one entry colors each x, and
  # one copy_to puts the value in the place of each x.

  slide "evaluate a polynomial" do
    heading "Evaluate a polynomial"

    math do
      tex ~S"p(x) = \part{poly}{3 \cdot x^2 + 2 \cdot x + 1}, \quad x = \part{value}{2}"

      # Each x of the polynomial, and not the x of p(x) or of x = 2.
      part "xs" do
        each "x"
        within "poly"
        on [from: 2], set: [color: "var(--accent)"]
        on [from: 3], set: [opacity: 0]
      end

      # At step 3, a copy of the value goes to each x.
      part "value" do
        on [from: 2], set: [color: "var(--success)"]
        on 3, copy_to: ["xs"]
      end

      # The copies of the value, one for each x.
      part "value@xs" do
        on [from: 3], set: [color: "var(--success)"]
      end
    end
  end
end

Examples.MathEach
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-each-dark.gif">
  <img alt="Each x of the polynomial gets a color, then a copy of the value goes into the place of each x" src="https://raw.githubusercontent.com/rellen/expresso/media/math-each.gif">
</picture>

1. At step 1, the polynomial and the value show.
2. At step 2, each `x` of the polynomial and the value get their colors. The `x` of `p(x)`
   and of `x = 2` stay as they are, because `within "poly"` limits the part to the part
   `poly`.
3. At step 3, a copy of the value fades in on the value and moves to the place of each `x`,
   and each `x` fades.

A `part` with the name of the copy, `"value@xs"`, gives each copy its color. The copy to the
occurrence `n` has the name `value@xs-n`. With `bare true`, the part skips a symbol with an
index, such as the `x` of `x_1`. See
[each occurrence of a symbol](../reference/math-element.md#each-occurrence-of-a-symbol).
`examples/animations/math_each.exs` holds the deck.

## Make a wide formula fit

A formula is larger than the text of the slide. The layout check can report that a formula
goes past an edge. Then give the formula a class and a smaller size of text. The deck of
[Mark the parts of a step of a proof](show-the-steps-of-a-proof.md#mark-the-parts-of-a-step-of-a-proof)
does this with `class "small"` and the `css` option. See
[Check that a deck fits the screen](check-the-layout.md).

## Choose a math font

The deck option `math_font` gives the font of each formula: `:latin_modern`, the default,
`:stix`, `:libertinus`, `:noto` or `:system`. The document holds the font, so a formula looks
the same on each computer. See [the math font](../reference/math-element.md#math-font).
