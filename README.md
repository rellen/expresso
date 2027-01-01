# expresso

Declarative slide deck DSL and presenter in Elixir.

Expresso makes one HTML document from a deck. The document holds each slide, the styles and
a small script. Open the document in a browser, and present from there.

## Status

Expresso is at an early stage. It has 27 built-in themes.
[Elements and their places](docs/reference/placement.md) lists the elements of a slide.

Overlays are the steps inside one slide. A slide takes steps, and an element shows at a set
of steps. [How the steps of a slide work](docs/explanation/how-steps-work.md) gives the
model. The document also holds a handout view for a printer.

## Install

Expresso needs Elixir 1.20 and Erlang/OTP 29. A formula in LaTeX and a diagram from Mermaid
also need Node.

1. Add Expresso to the dependencies in the `mix.exs` of your project:

   ```elixir
   {:expresso, github: "rellen/expresso", only: :dev, runtime: false}
   ```

2. Get the dependencies:

   ```sh
   mix deps.get
   ```

[Render a deck in your project](docs/how-to/render-a-deck-in-your-project.md) tells how to
give the paths of a deck from the project.

## Quick start

Write a deck in `my_deck.exs`:

```elixir
defmodule MyDeck do
  use Expresso

  name "my deck"

  slide do
    heading "Hello"

    list do
      reveal true
      item "Each item is one step"
      item "Press j for the next step"
    end
  end
end
```

Render it, and open `my_deck.html` in a browser:

```sh
mix expresso my_deck.exs my_deck.html
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/present-keys-dark.gif">
  <img alt="Three steps forward, one step back, a black screen, and the last slide" src="https://raw.githubusercontent.com/rellen/expresso/media/present-keys.gif">
</picture>

Two more options help while you write a deck:

```sh
mix expresso my_deck.exs --watch   # serve the deck, and reload it after each change
mix expresso my_deck.exs --check   # check the deck, and write a report
```

Three options write the slides in a different form, with Chrome or Chromium:

```sh
mix expresso my_deck.exs --pdf my_deck.pdf   # a PDF with one page for each slide
mix expresso my_deck.exs --png slides        # a PNG file of each slide
mix expresso my_deck.exs --card card.png     # the picture of a link preview
```

`mix expresso --help` shows each option. The page of
[the mix task](https://rellen.github.io/expresso/Mix.Tasks.Expresso.html) gives the same
text. [Make your first deck](docs/tutorials/make-your-first-deck.md) takes you through
each step.

[The tour](https://github.com/rellen/expresso/blob/main/examples/tour.exs) is a deck that
shows most features of Expresso next to their code. It needs Node. Render it from your
project:

```sh
mix expresso deps/expresso/examples/tour.exs tour.html
```

## Documents

https://rellen.github.io/expresso/ shows the documents and the API. The documents have
four types:

- **Tutorial**: [Make your first deck](docs/tutorials/make-your-first-deck.md) teaches the
  basics in one session.
- **How-to guides** give the steps of one task, such as
  [Show code on a slide](docs/how-to/show-code.md),
  [Animate elements in a slide](docs/how-to/animate-elements.md) and
  [Present a deck](docs/how-to/present-a-deck.md).
- **Reference** pages describe each element and each option:
  [the deck options](docs/reference/deck-options.md),
  [the slide options](docs/reference/slide-options.md),
  [the elements](docs/reference/placement.md),
  [the overlay options](docs/reference/overlay-options.md) and
  [the presenter](docs/reference/presenter.md), which gives each key.
- **Explanation**: [How the steps of a slide work](docs/explanation/how-steps-work.md) gives
  the model of the steps and its reasons.

To write a deck with an AI agent, first
[give the agent the rules of Expresso](docs/how-to/render-a-deck-in-your-project.md#give-an-ai-agent-the-rules-of-expresso).

## Develop

To change the code of Expresso, read
[Contributing](https://github.com/rellen/expresso/blob/main/CONTRIBUTING.md) and
[Development](https://github.com/rellen/expresso/blob/main/docs/development.md).

## License

Apache License 2.0. See `LICENSE`.

The built-in theme uses Atkinson Hyperlegible, Copyright 2020 Braille Institute of
America, Inc. That font is under the SIL Open Font License, Version 1.1, and
`assets/fonts/OFL.txt` holds the license. Each document that Expresso makes holds the
bytes of the font, so the document needs no network.

Expresso holds the Lucide icons, Copyright Lucide Icons and Contributors, under the ISC
license. The icons that come from Feather are Copyright Cole Bemis, under the MIT license.
`priv/icons/LICENSE` holds the two licenses. A document holds the SVG of each icon that
its deck uses.
