# `reveal_with_slide` option

The `reveal_with_slide` option shows the first child of `reveal` together with its slide. It
removes the [step 0](overlay-options.md#step-0) that such a slide has by default. For the
steps of a list, see
[Show a list one item at a time](../how-to/animate-elements.md#show-a-list-one-item-at-a-time).

```elixir
slide "the plan" do
  reveal_with_slide true

  heading "The plan"

  list do
    reveal true
    item "Freeze the code on Monday"
    item "Test on Tuesday and Wednesday"
    item "Release on Thursday"
  end
end
```

`Expresso.Builder` takes the same option, such as `slide("the plan", reveal_with_slide: true)`
and `deck(slides, reveal_with_slide: true)`.

## Values

| Value | Effect |
| --- | --- |
| No option, or `reveal_with_slide false` | A slide whose first child of `reveal` takes step 1 opens at step 0 with no such child. This is the default. |
| `reveal_with_slide true` | A slide has no step 0. The first child of `reveal` shows together with the slide. |

The option changes no step number, with one exception. With `reveal_with_slide true`, an
element with `reveal` under [`auto_reveal`](overlay-options.md#auto_reveal) takes a step
of its own, so each later step number is one more.

## Deck and slide

The option applies to the deck and to a slide. A slide with no option takes the option of
the deck, and an option of a slide replaces it. This deck turns off step 0 for each slide
except one:

```elixir
defmodule MyDeck do
  use Expresso

  reveal_with_slide true

  slide "the plan" do
    reveal_with_slide false

    list do
      reveal true
      item "Freeze the code"
    end
  end
end
```

## When to use the option

Use `reveal_with_slide true` when the first child of a slide must show with the slide, and
when a slide has no heading and only a `reveal` element. Such a slide opens blank at
step 0, and the option opens it with its first child.

For the design, see
[Step 0 of a slide](https://github.com/rellen/expresso/blob/main/docs/reveal-first-step.md).
