# Elements and their places

An element is a part of a slide, such as a text or a chart.

| Element | Use |
| --- | --- |
| [`text_box`](text-box-element.md) | A group of elements that shows, hides and moves as one element |
| [`text_area`](text-area-element.md) | A text |
| [`list`](list-element.md) | A list of points |
| [`columns`](columns-element.md) | Two or more columns |
| [`spacer`](spacer-element.md) | Free space between two elements |
| [`table`](table-element.md) | A table |
| [`quotation`](quotation-element.md) | A quotation and the name of its source |
| [`callout`](callout-element.md) | A note, a tip or a warning |
| [`footnote`](footnote-element.md) | A source or a note at the bottom of the slide |
| [`toc`](toc-element.md) | A list of the sections of the deck |
| [`stat`](stat-element.md) | One large number |
| [`icon`](icon-element.md) | An icon from the Lucide set, or an SVG file of your own |
| [`image`](image-element.md) | An image file |
| [`video`](video-element.md) | A video file |
| [`audio`](audio-element.md) | A sound file |
| [`embed`](embed-element.md) | A web page |
| [`qr_code`](qr-code-element.md) | A QR code of an address |
| [`code`](code-element.md) | Code with colors, from a file or from a text |
| [`math`](math-element.md) | A formula |
| [`diagram`](diagram-element.md) | An SVG file, or a graph of Graphviz, D2 or Mermaid |
| [`tree`](tree-element.md) | A hierarchy |
| [`chart`](chart-element.md) | A chart from data |
| [`shape`](shape-element.md) | A rectangle, an ellipse, a line or an arrow over the slide |
| [`note`](note-element.md) | A note of the speaker for some steps |
| [`pause`](overlay-options.md#pause) | A new step for the elements after it |

## Options of each element

A `note` takes only the option `at`, and a `pause` takes none of these options. An entity
inside an element, such as an `item` or a `row`, can take them too.

| Option | Elements | Effect |
| --- | --- | --- |
| `at` | Each element | The steps that show the element. See [`at`](overlay-options.md#at). |
| `on` | Each element | A state, a move or a different look at some steps. See [`on`](overlay-options.md#on). |
| `effect`, `speed`, `easing` | Each element | How the element shows and hides, and the time and the easing of each animation. See [the overlay options](overlay-options.md). |
| `morph` | Each element | A key that connects the element to an element of the next slide. See [the morph option](morph-option.md). |
| `class` | Each element | CSS class names. See [the class option](class-option.md). |
| `goto` | `text_area`, `image` and `item` | A link to a slide and a step. See [the goto option](goto-option.md). |
| `window` | `code`, `image` and `embed` | A frame that looks like a window. See [the window option](window-option.md). |

Write the options in the call or in the block, and not in both. The first argument, such
as the path of an image, stays in the call:

```elixir
image "logo.png", width: "40%", at: [from: 2]

image "logo.png" do
  width "40%"
  at from: 2
end
```

## Places of the elements

The compiler gives an error for an element in a place that this table does not give.

| Element | Holds |
| --- | --- |
| `slide` | `text_box`, `columns`, `callout`, `toc`, `footnote`, `shape`, `note`, `pause` and each element of a text box |
| `text_box` | `columns`, `callout`, `toc` and each element of a text box |
| `columns` | `column` |
| `column` | `callout`, `toc` and each element of a text box |
| `callout` | each element of a text box |
| `list` | `item` |
| `item` | `list` |
| `table` | `row` |
| `diagram` | `part` |
| `math` | `part`, `line`, `rewrite` and `reduce` |
| `chart` | `series`, `point`, `flow` and `node`, and `frame` in `timeline` |
| `frame` of a chart | `series`, `point` and `flow` |
| `series` in a scatter plot | `point` |
| `tree` | one root `node` and each `node` with [`parent`](tree-element.md#parent-option), or `frame` in `timeline` |
| `frame` of a tree | one root `node` and each `node` with `parent` |
| `node` in a tree | `node` |

The elements of a text box are `text_area`, `image`, `list`, `table`, `quotation`, `spacer`,
`code`, `math`, `diagram`, `embed`, `video`, `audio`, `qr_code`, `chart`, `tree`, `stat` and
`icon`. Each other element holds no elements.

These rules give some facts:

- A `footnote`, a `shape`, a `note` and a `pause` go at the level of the slide only.
- A callout holds no callout and no `columns`.
- A column holds no `columns` and no `text_box`. A text box holds no `text_box`.
- A list nests to each depth: an item holds a list, and that list holds items.
- A `node` entity goes in a chart, in a tree or in a frame of a tree. A frame of a chart
  holds no `node`.
- A tree nests to each depth: a node of a tree holds nodes.

### Error

The error gives the slide, the element, its parent and the elements that the parent holds:

```text
** (Spark.Error.DslError) [MyDeck]
deck -> slide -> s :
  a columns is inside a callout, and a callout holds text_area, image, list, table, ...
```

The error stops the compile.

A `pause` inside an element gives a different error. See
[Errors and warnings](overlay-options.md#errors-and-warnings) of the overlay options.

`Expresso.Builder.deck/2` raises the same `Spark.Error.DslError` when it makes the deck.
A deck struct that a script makes without `Expresso.Builder` does not go through the
compiler, and it gets no error.

### A limit of the check

An element in the block of an element that holds no elements gets no error, and the deck
does not show it. An example is a `text_area` in the block of a `code` element. Spark keeps
only the children of the keys that an element declares, and the check reads the deck that
Spark makes.
