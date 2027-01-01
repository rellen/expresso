# Show the steps of a proof

This guide shows how to animate a proof one step at a time, with each step of each
β-reduction. The example is the proof that the Y combinator returns a fix point: `Y g` is
equal to `g (Y g)`.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/y-combinator-dark.gif">
  <img alt="The proof that Y g is a fix point of g, one step at a time" src="https://raw.githubusercontent.com/rellen/expresso/media/y-combinator.gif">
</picture>

The proof is a `math` element with one `line` entity for the first line. A `rewrite` entity
unfolds the definition of `Y`, a `reduce` entity makes each β-reduction, and a second
`rewrite` folds the last line. You write no line after the first by hand. For each option,
see [the math element](../reference/math-element.md). To write a formula, to name its parts
and to make a wide formula fit, see
[Explain a formula step by step](explain-a-formula-step-by-step.md).

For each step of a proof, use the first method that fits:
[`reduce`](#reduce-a-λ-term), [`rewrite`](#make-the-next-line-by-a-rule),
[`\from`](#build-the-next-line-from-the-line-before),
[`copy_to`](#copy-the-argument-into-each-hole),
[`move_to`](#move-the-argument-into-each-hole), or
[parts with colors](#mark-the-parts-of-a-step-of-a-proof).

## Reduce a λ-term

A `reduce` entity makes the next line by one β-reduction. It finds the redex, its bound
variables and its argument in the LaTeX of the line before it, so the line needs no names.

```elixir
defmodule Examples.MathReduce do
  use Expresso

  # Two β-reductions make the next lines. Each reduce finds the leftmost
  # outermost redex, its bound variables and its argument, so the first line
  # needs no names. The second reduce puts its first two phases in one step.

  slide "reduce a term" do
    heading "Reduce a term"

    math do
      reveal true

      line tex: ~S"(\lambda f.\,\lambda x.\,f\,(f\,x))\,g\,y"

      reduce :leftmost

      reduce :leftmost, steps: [[:redex, :bound], :body, :argument]

      # The first line dims when the third line starts.
      part "line1" do
        on [from: 6], state: :dim
      end
    end
  end
end

Examples.MathReduce
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-reduce-dark.gif">
  <img alt="The λ and the argument get colors, then the bound variable, then the body moves down, then the argument goes into its place, and the next reduction does the same in three steps" src="https://raw.githubusercontent.com/rellen/expresso/media/math-reduce.gif">
</picture>

Each reduction takes four steps:

1. The λ with its variable gets the color `--binder`, and the argument gets the color
   `--argument`.
2. Each bound variable gets the color `--binder`.
3. The rest of the body moves down from the old line to its place in the new line.
4. A copy of the argument moves into the place of each bound variable, and the relation and
   the reason show.

`:leftmost` takes the leftmost outermost redex. To reduce a different redex, give it a name
with `\part`. Then give the name to `reduce`.

The option `steps` puts phases together, so the second reduction takes three steps. The first
result is a λ with a term after it, so it keeps its parentheses. See
[reduce a λ-term](../reference/math-element.md#reduce-a-λ-term).
`examples/animations/math_reduce.exs` holds the deck.

## Make the next line by a rule

A `rewrite` entity makes the next line from the line before it, so you do not write the new
line. A rule with variables applies an equation, and `replace` with `by_tex` puts a value in
the place of a symbol.

```elixir
defmodule Examples.MathRule do
  use Expresso

  # Two rewrites make the next lines. A rule with variables expands the
  # product, and a substitution puts the value of x into each place.

  slide "apply a rule" do
    heading "Apply a rule"

    math do
      reveal true

      line tex: ~S"k\,(x + h)"

      rewrite rule: {~S"a\,(b + c)", ~S"a \cdot b + a \cdot c"},
              vars: ~w(a b c),
              why: "distribute"

      rewrite replace: "x", by_tex: "2", why: "x := 2"

      # The first line dims when the third line starts.
      part "line1" do
        on [from: 5], state: :dim
      end
    end
  end
end

Examples.MathRule
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-rule-dark.gif">
  <img alt="The product gets a color, then each part of it moves down and the sum fades in, then the value goes into the place of x" src="https://raw.githubusercontent.com/rellen/expresso/media/math-rule.gif">
</picture>

Each rewrite takes three steps:

1. The match of the rule, or each occurrence of `x`, gets the accent color.
2. Each kept symbol of the old line moves down to its place in the new line.
3. A copy of each part in the match moves into its place, the new content fades in, and the
   relation and the reason show.

The rule binds `a` to `k`, `b` to `x` and `c` to `h`, so a copy of `k` goes to two places.
The old line needs no names. See
[write the next line by a rewrite](../reference/math-element.md#write-the-next-line-by-a-rewrite).
`examples/animations/math_rule.exs` holds the deck.

## Write the lines

The proof of the Y combinator uses `reduce` and `rewrite`. Its code is in
[Example deck](#example-deck).

1. Write the first line with `line`. Give a name with `\part` only to a sub-term that a later
   step copies, such as `Y`.
2. Unfold a definition with `replace` and `by_tex`. The definition needs no names.
3. Write each β-reduction with `reduce :leftmost`. The render also writes the reason
   `x := argument`.
4. Fold a term back with a rule. In the example, the argument of `g` is a term applied to
   itself, so the rule `a\,a` with the variable `a` matches it. The right side
   `\use{Y}\,g` takes a copy of `Y` from the first line.

A reduction stops the render for a capture: a λ of the body that binds a free variable of the
argument. Give that λ a different variable.

## Write the steps

1. Give the math element `reveal true`. The first line takes one step, a rewrite takes
   three, and a reduction takes four. The option `steps` of each one puts its phases into
   groups.
2. Each line stays on the slide. Dim an old line with `state: :dim` in the part of that line,
   such as `"line2"`.

A reduction and a rewrite give their parts colors themselves, so the deck needs no color of
its own.

## Example deck

```elixir
defmodule Examples.YCombinator do
  use Expresso

  # The proof that Y g is equal to g (Y g), with each step of each
  # β-reduction. Only the first line is written by hand. A rewrite unfolds
  # the definition of Y, each reduce makes the next line by one β-reduction
  # of the leftmost outermost redex, and a rule folds the last line. The
  # definition of Y needs no names, because each reduce finds the λ, the
  # bound variables and the argument of its redex.

  css ".small { font-size: 1rem; }"

  slide "Y is a fix point" do
    heading "Y is a fix point"

    math do
      class "small"
      reveal true

      line tex: ~S"\part{Y}{Y}\,g"

      rewrite "=",
        replace: "Y",
        by_tex: ~S"(\lambda f.\,(\lambda x.\,f\,(x\,x))\,(\lambda x.\,f\,(x\,x)))",
        why: "the definition of Y"

      reduce :leftmost
      reduce :leftmost

      # The argument of g is a term applied to itself: the line 3.
      rewrite ~S"=_\beta",
        rule: {~S"a\,a", ~S"\use{Y}\,g"},
        vars: ["a"],
        why: "line 3 =β Y g"

      # An old line dims when the line after the next one starts.
      for {line, step} <- [{"line1", 5}, {"line2", 9}, {"line3", 13}] do
        part line do
          on [from: step], state: :dim
        end
      end
    end
  end
end

Examples.YCombinator
```

## Write a step by hand

When `reduce` and `rewrite` do not fit, write the new line with a `line` entity. A line can
hold parts of its own, and the `name` option gives the part of the line a name. Each of these
methods then shows how the new line comes from the line before it.

### Build the next line from the line before

`\from{name}{…}` in a line marks a sub-term that comes from the part `name` of an earlier
line. At the step of the line, a copy of that part moves to its place. Thus the audience sees
where each sub-term of the new line comes from.

```elixir
defmodule Examples.MathLink do
  use Expresso

  css ".small { font-size: 1.25rem; }"

  slide "build the next line" do
    heading "Build the next line"

    math do
      class "small"
      reveal true

      line tex:
             ~S"(\lambda \part{bind}{f}.\,\part{f1}{f}\,\part{open}{(}\part{f2}{f}\,\part{x}{x)})\,\part{arg}{g}"

      line ~S"\to_\beta",
        tex: ~S"\from{arg}{\part{g1}{g}}\,\from{open}{(}\from{arg}{\part{g2}{g}}\,\from{x}{x)}",
        why: "f := g",
        steps: 2

      for bound <- ["bind", "f1", "f2"] do
        part bound do
          on [from: 1], set: [color: "var(--accent)"]
        end
      end

      for argument <- ["arg", "g1", "g2"] do
        part argument do
          on [from: 1], set: [color: "var(--success)"]
        end
      end
    end
  end
end

Examples.MathLink
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-link-dark.gif">
  <img alt="The redex has its colors, then a copy of the argument moves into each hole of the next line, then the relation and the reason show" src="https://raw.githubusercontent.com/rellen/expresso/media/math-link.gif">
</picture>

1. At step 0, only the heading shows. At step 1, the redex shows, with the binder, the bound
   variables and the argument in their colors.
2. At step 2, a copy of `g` moves into each hole of the second line. A hole is the place of a
   bound variable. A copy of `(` and of `x)` moves down from the body.
3. At step 3, the relation and the reason of the second line show, because the line has
   `steps: 2`.

The body is in parts around its holes, so no bound variable shows under a copy of the
argument. A `\part` inside a `\from`, such as `\part{g1}{g}`, gives the copy a color.

### Copy the argument into each hole

A β-reduction keeps its argument and puts a copy of it in the place of each bound variable.
`copy_to` makes one copy of a part for each target, and the part stays at its place.

```elixir
defmodule Examples.MathCopy do
  use Expresso

  css ".small { font-size: 1.25rem; }"

  slide "copy the argument" do
    heading "Copy the argument"

    math do
      class "small"

      line tex: ~S"(\lambda \part{bind}{f}.\,\part{f1}{f}\,(\part{f2}{f}\,x))\,\part{arg}{g}"

      line ~S"\to_\beta",
        tex: ~S"\part{h1}{g}\,(\part{h2}{g}\,x)",
        why: "f := g",
        name: "reduced"

      part "bind" do
        on [from: 2], set: [color: "var(--accent)"]
      end

      for bound <- ["f1", "f2"] do
        part bound do
          on [from: 2], set: [color: "var(--accent)"]
        end
      end

      part "arg" do
        on [from: 2], set: [color: "var(--success)"]
        on 3, copy_to: ["h1", "h2"]
      end

      part "line1" do
        on [from: 4], state: :dim
      end

      part "reduced", at: [from: 3]

      for hole <- ["h1", "h2"] do
        part hole do
          at from: 4
          on [from: 4], set: [color: "var(--success)"]
        end

        part "arg@#{hole}" do
          on [from: 3], set: [color: "var(--success)"]
          on [from: 4], set: [opacity: 0]
        end
      end
    end
  end
end

Examples.MathCopy
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-copy-dark.gif">
  <img alt="The binder, the bound variables and the argument get colors, then a copy of the argument goes into each hole of the reduced term, then the redex dims" src="https://raw.githubusercontent.com/rellen/expresso/media/math-copy.gif">
</picture>

1. At step 2, the binder, each bound variable and the argument get their colors.
2. At step 3, the reduced term shows without its two `g`. A copy of the argument fades in on
   the argument and moves into each hole.
3. At step 4, the two `g` of the reduced term show, the copies fade, and the redex dims.

The two holes are parts with `at [from: 4]`, so they show when the copies fade. A `part`
with the name of a copy, such as `"arg@h1"`, gives that copy its options.
`examples/animations/math_copy.exs` holds the deck.

### Move the argument into each hole

`move_to` moves a part to the place of a different part in the same formula. In this deck,
each copy of the argument starts on the argument and then moves into its hole.

```elixir
defmodule Examples.MathMove do
  use Expresso

  css ".small { font-size: 1rem; }"

  slide "the argument moves into each hole" do
    heading "The argument moves into each hole"

    math do
      class "small"

      line tex: ~S"""
           (\lambda \part{bind}{f}.\,(\lambda x.\part{f1}{f}\,(x\,x))\,
           (\lambda x.\part{f2}{f}\,(x\,x)))\,\part{arg}{g}
           """

      line ~S"\to_\beta",
        tex: ~S"(\lambda x.\part{g1}{g}\,(x\,x))\,(\lambda x.\part{g2}{g}\,(x\,x))",
        why: "f := g",
        name: "reduced"

      part "arg" do
        on [from: 2], set: [color: "var(--success)"]
        on [from: 4], state: :dim
      end

      part "f1" do
        on [from: 2], set: [color: "var(--accent)"]
      end

      part "f2" do
        on [from: 2], set: [color: "var(--accent)"]
      end

      part "reduced", at: [from: 3]

      part "g1" do
        on 3, move_to: "arg"
        on [from: 3], set: [color: "var(--success)"]
      end

      part "g2" do
        on 3, move_to: "arg"
        on [from: 3], set: [color: "var(--success)"]
      end
    end
  end
end

Examples.MathMove
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-move-dark.gif">
  <img alt="The holes get a color, then the reduced term shows with each copy of the argument on the argument, then each copy moves into its hole" src="https://raw.githubusercontent.com/rellen/expresso/media/math-move.gif">
</picture>

1. At step 2, the argument and the two holes get their colors.
2. At step 3, the reduced term shows. Each copy of the argument is on the argument, so the
   holes of the reduced term are empty.
3. At step 4, each copy moves into its hole, and the argument dims.

The presenter script measures each move in the browser, so the move stays correct with each
font and each size of the window. `examples/animations/math_move.exs` holds the deck.

### Mark the parts of a step of a proof

This deck marks each part of one β-reduction:

```elixir
defmodule Examples.MathRedex do
  use Expresso

  css ".small { font-size: 1rem; }"

  slide "a beta reduction" do
    heading "A beta reduction"

    math do
      class "small"

      line tex: ~S"""
           (\lambda \part{bind}{f}.\,(\lambda x.\part{f1}{f}\,(x\,x))\,
           (\lambda x.\part{f2}{f}\,(x\,x)))\,\part{arg}{g}
           """

      line ~S"\to_\beta",
        tex: ~S"(\lambda x.\part{g1}{g}\,(x\,x))\,(\lambda x.\part{g2}{g}\,(x\,x))",
        why: "f := g",
        name: "reduced"

      part "bind" do
        on [from: 2], set: [color: "var(--accent)"]
      end

      part "arg" do
        on [from: 2], set: [color: "var(--success)"]
      end

      part "f1" do
        on 3, set: [color: "var(--accent)"]
      end

      part "f2" do
        on 3, set: [color: "var(--accent)"]
      end

      part "reduced", at: [from: 4]

      part "g1" do
        on 4, set: [color: "var(--success)"]
      end

      part "g2" do
        on 4, set: [color: "var(--success)"]
      end
    end
  end
end

Examples.MathRedex
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/math-redex-dark.gif">
  <img alt="The binder and the argument get colors, then the bound variables, then the reduced term shows with the argument in each place" src="https://raw.githubusercontent.com/rellen/expresso/media/math-redex.gif">
</picture>

1. At step 2, the binder `f` and the argument `g` get their colors.
2. At step 3, each `f` that the binder binds gets the color of the binder.
3. At step 4, the reduced term shows, with `g` in the color of the argument.
