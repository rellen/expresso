# `diagram` element

The `diagram` element shows an SVG file as a part of the document. Each `part` names an
element of the file, and that element can show, hide, move or change at steps.

```elixir
slide "the flow" do
  diagram "flow.svg" do
    width "60%"

    part "arrow", at: [from: 2]

    part "output" do
      at from: 3
      on 4, state: :alert
    end
  end
end
```

`Expresso.Builder` takes the same options, such as
`diagram("flow.svg", width: "60%", elements: [part("arrow", at: [from: 2])])`.

For the steps, see
[Draw a diagram from Mermaid](../how-to/draw-a-diagram-from-mermaid.md),
[Draw a graph from Graphviz or D2](../how-to/draw-a-graph-from-graphviz-or-d2.md) and
[Animate the parts of a diagram](../how-to/move-a-diagram-part.md).

## Options of the diagram

| Option | Value | Effect |
| --- | --- | --- |
| The first argument | The path of an `.svg` file, or of a `.dot`, a `.gv`, a `.d2` or a `.mmd` file | The diagram, or the source of a graph. A path is relative to [the root option](root-option.md) of the deck, or to the working directory of the command. See [A graph from Graphviz](#a-graph-from-graphviz), [A graph from D2](#a-graph-from-d2) and [A diagram from Mermaid](#a-diagram-from-mermaid). |
| `source` | A string | The source of a graph in the deck, in place of a file. It needs `lang`. A diagram takes the first argument or `source`, and not both. |
| `lang` | `:mermaid` | The language of `source`. A file gives its language with its extension, so a file takes no `lang`. |
| `width` | A CSS width, such as `"900px"` or `"60%"` | The width of the diagram. A percentage is relative to the width of the slide. The default is the width that the file gives, and it does not follow [`scale :fit`](scale-option.md). Give a diagram of such a deck a width. |
| `alt` | A string | The text of the diagram for a screen reader. The diagram then has the role `img`, and a screen reader reads this text, and not the text of the SVG. Without it, a screen reader reads the text of the SVG, or the list of a graph. See [A graph and a screen reader](#a-graph-and-a-screen-reader). With an empty string, the diagram is decorative. See [A decorative diagram](#a-decorative-diagram). |
| `class` | CSS class names | See [the class option](class-option.md). |
| `morph` | A string | A key of the morph. See [the morph option](morph-option.md). |
| `layout` | For Graphviz, `:dot`, `:neato`, `:fdp`, `:sfdp`, `:circo` or `:twopi`. For D2, `:elk` or `:dagre`. | The layout engine of the tool. The default is `:dot` for Graphviz and `:elk` for D2. Pele has one layout, so a Mermaid diagram takes no `layout`. |
| `edges` | `:follow` or `:own` | When an edge of a graph without its own part shows. The default is `:follow`. See [The edges of a graph](#edges-of-a-graph). |
| `colors` | `:theme` or `:tool` | The colors of a graph. The default is `:theme`. See [The colors and the font of a graph](#colors-and-font-of-a-graph). |
| `font` | The path of a directory with TTF files | The font of the text in a graph. The default is the font of the built-in theme. A path is relative to the root option of the deck. |

## Options of a part

| Option | Value | Effect |
| --- | --- | --- |
| The first argument | A string | The `id` of an element in the SVG file, or the name of an element in a graph. |

A diagram and a part each take the overlay options, such as `at`, `effect` and the `on`
entity. The `on` entity of a part also takes `move_to`. See
[the overlay options](overlay-options.md#on).

## A graph from Graphviz

A `.dot` or a `.gv` file is the source of a graph in the language of Graphviz. The render
runs Graphviz on the source, and the diagram shows the SVG that Graphviz draws. A part names
a node, an edge or a cluster in the words of the source:

```elixir
slide "the system" do
  diagram "system.dot" do
    layout :dot

    part "web"
    part "web->api", at: [from: 2]
    part "api", at: [from: 2]

    part "cluster_app" do
      on 3, state: :alert
    end
  end
end
```

| Element | Name | Example |
| --- | --- | --- |
| A node | The name of the node | `web` |
| A cluster | The name of the subgraph | `cluster_app` |
| An edge | The two ends, with `->` in a `digraph` and `--` in a `graph` | `web->api` |
| A second edge between the same ends | The name of the first edge, then `:2` | `web->api:2` |

An element with an `id` in the source, such as `db [id="store"]`, keeps that `id`, and a
part names it with the `id`. A part with a name that the graph does not have stops the
render, and the message lists the names that the graph has.

The layout engines `:sfdp`, `:circo` and `:twopi` draw no cluster. With them, a part cannot
name a cluster.

The render finds the program `dot` on the `PATH`. The variable `EXPRESSO_DOT` gives a
different path. A deck without a graph does not need Graphviz.

The watch mode renders the deck again after a change to the source. It keeps the SVG of each
graph. It thus runs the tool again only after a change to the source, the `layout` option, the
font or the program of the tool. D2 can import a different file of D2 into a source. The watch
mode does not find a change to that file, so save the source again after such a change.

The graph gets the colors and the font of the theme. See
[The colors and the font of a graph](#colors-and-font-of-a-graph).

## A graph from D2

A `.d2` file is the source of a graph in the language of D2. The render runs D2 with the
layout engine ELK, or with the engine of the `layout` option. A part names a shape, a
container or a connection by its key in the source:

```elixir
slide "the system" do
  diagram "system.d2" do
    part "app.web"
    part "app.web->app.api", at: [from: 2]
    part "app.api", at: [from: 2]
    part "db", at: [from: 3]

    part "app" do
      on 4, state: :alert
    end
  end
end
```

| Element | Name | Example |
| --- | --- | --- |
| A shape | Its key, with the keys of its containers | `app.web` |
| A container | Its key | `app` |
| A connection | The keys of the two ends and the arrow, with no spaces | `app.api->db`, `db<-cache` |
| A connection inside a container | The key of the container in front of each end | `app.web->app.api` for `web -> api` in `app` |
| A second connection between the same ends | The name of the first connection, then `:2` | `app.api->db:2` |

ELK draws each connection with right angles. Dagre is approximately seven times faster,
but ELK takes only some seconds for a graph of a slide.

The render finds the program `d2` on the `PATH`. The variable `EXPRESSO_D2` gives a
different path. D2 holds the font in the SVG.

## A diagram from Mermaid

A `.mmd` file is the source of a diagram in the language of Mermaid. The `source` option
with `lang: :mermaid` gives the same source in the deck. The render draws it with
[Pele](https://pele.run) in Node. A part names a node, a subgraph or an edge of a
flowchart by its id in the source:

```elixir
slide "the system" do
  diagram "system.mmd" do
    part "web"
    part "web->api", at: [from: 2]
    part "api", at: [from: 2]
    part "db", at: [from: 3]
  end
end

slide "a small flow" do
  diagram source: "flowchart LR\n  a --> b", lang: :mermaid
end
```

| Element of a flowchart | Name | Example |
| --- | --- | --- |
| A node | Its id | `web` for `web[Web]` |
| A subgraph | Its id | `app` for `subgraph app [App]` |
| An edge | The ids of the two ends and the arrow: `->`, `<->`, or `--` for an edge with no head | `web->api` |
| A second edge between the same ends | The name of the first edge, then `:2` | `api->db:2` |
| An edge with an id in the source | That id | `e1` for `web e1@--> api` |

The label of an edge shows at the steps of its edge.

A swimlane diagram and an agent flow name their parts as a flowchart does. A lane or a flow
is a container, such as `Presenter` for `subgraph Presenter` and `intake` for
`flow intake["Intake"]`. A collapsed flow is one node, and an edge to one of its members
goes to the flow, such as `receive->processing`.

Pele draws the 32 diagram types of Mermaid 12.1, and
[Names of the parts of a Mermaid diagram](mermaid-part-names.md) has a table for each
other type. A type that a later version of Pele adds keeps the `data-id` of Pele as the
name of each part, with no marks. Each part of that type can take steps.

Pele is a library in JavaScript, and Expresso holds a copy of it. The render runs it with
the program `node` on the `PATH`, and the variable `EXPRESSO_NODE` gives a different path.
A deck without a Mermaid diagram needs no Node.

## Colors and font of a graph

A graph gets the colors of the theme, so it changes with the theme and with the dark variant
of a theme. With `colors :tool`, the graph keeps the colors of the tool. Use `:tool` for a
graph with colors that have a meaning.

| Tool | The colors of the theme |
| --- | --- |
| Graphviz | The lines and the text take the color `--text`, and the white background goes away. A color that the source gives, such as `color=red`, stays. |
| D2 | Each class of the D2 palette takes a custom property, such as `--graph-B4` for the fill of a shape. The table below gives the default of each property. The background goes away. |
| Pele | Pele writes each color as a custom property, such as `--pele-fg`, and the theme sets each one. The text and the lines take `--text`. The shapes take a tint of `--accent` with a border of `--accent`. The series of a chart take `--chart-1` to `--chart-8`. |

| Properties | D2 uses them for | Default |
| --- | --- | --- |
| `--graph-N1` | The text | `--text` |
| `--graph-N2`, `--graph-N3` | The text of less importance | `--muted` |
| `--graph-N4` to `--graph-N6` | The lines of less importance and the fills | A mix of `--muted` and `--background` |
| `--graph-N7` | The background | `--background` |
| `--graph-B1`, `--graph-B2` | The lines of the shapes and the connections | `--accent` |
| `--graph-B3` to `--graph-B6` | The fills of the shapes and the containers | A mix of `--accent` and `--background` |
| `--graph-AA2` to `--graph-AA5` | The second colors, such as a cylinder | `--chart-2`, and a mix of it with `--background` |
| `--graph-AB4`, `--graph-AB5` | The third colors | A mix of `--chart-3` and `--background` |

The [css option](css-option.md) can change each property, such as
`.diagram-d2 { --graph-B4: var(--chart-4); }`.

The text of a graph gets the font of the slide. The render gives the font to the tool, so the
tool calculates the size of each box for the text in that font. The default is Atkinson
Hyperlegible, the font of the built-in theme. A deck with a different font gives its TTF files
with the `font` option:

```elixir
slide "the system" do
  diagram "system.d2" do
    font "fonts/inter"
  end
end
```

The directory holds a TTF file for each style: regular, bold, italic and bold italic. The
render reads the family and the style from each file. A style without a file takes the
regular file. In Graphviz, a `fontname` of the source still applies to its element. For
Mermaid, the render reads the advance width of each character from the files, and Pele
calculates the size of each box from those widths. A monospace text in a Mermaid diagram takes
a fixed width of 0.6 times the size for each character.

## A graph and a screen reader

A screen reader reads the text of an SVG in the order of the file, and that order is not the
order of the graph. Therefore a graph without the `alt` option gets a nested list for a
screen reader, and the screen reader reads only the links of its SVG. See
[A link in a graph](#a-link-in-a-graph). The screen and paper do not show the list.

The list holds each container with its nodes, and each node with the edges that leave it.
For the graph of the examples above, a screen reader reads this list:

- App
  - web, to api
  - api, to db, to db (replica)
- db

An edge with a label gets the label in parentheses. For an edge with no direction, such as
`a -- b`, a screen reader reads "with b". The label of a node is the text that it shows, or its
name when it shows no text. With the `alt` option, the diagram is one image with that name, and
it gets no list.

The title of a Mermaid diagram is the name of the list. An `accTitle` in the source replaces
it. The list of a diagram with no title has the name "Graph". The list also holds the values of
these Mermaid diagrams:

| Diagram | The text of an item | Example |
| --- | --- | --- |
| A pie | The label of a part and its percentage. With `showData`, the number of the source comes after it. | "Slides, 40%", or "Slides, 40% (40)" |
| An XY chart | The title of a series, the names of the axes, and each category with its value | "Shop, Orders by Month, jan: 30, feb: 60" |
| A quadrant chart | A point and its place on each axis, from 0 to 1 | "Charts, Low effort to High effort: 0.3, Low value to High value: 0.8" |
| A radar chart | The label of a curve, and each axis with its value | "Expresso, Speed: 4, Memory: 3" |
| A user journey | A task, its score and its actors | "Check the slides, score 4, Presenter, Reviewer" |
| A packet diagram | A field and its bits | "Source Port, bits 0 to 15" |

A series of an XY chart without a title gets the text "Bars" or "Line". Its number comes after
that text when the chart has more than one series of that type, such as "Bars 2". A part of a pie
below 1% gets "less than 1%", because Pele draws no slice for it.

The list holds one item for two parts with the same name, such as two tasks of a user journey
with the same text. Give each part a different text.

The list of two other Mermaid diagrams does not hold their values. Give such a diagram an `alt`
option when the values are important:

- The list of a Gantt chart holds the tasks, and not the sections or the dates.
- The list of a Wardley map holds the components and the links, and not the place of a component
  on the axes.

A graph with no node and no container gets no list, and a screen reader reads the text of its
SVG. [The `--check` option](check-option.md#checks-with-no-tool) gives a note for a diagram with
no list and no `alt` option. It gives no note for a graph with a list.

## A link in a graph

Each tool can put a link on a node:

| Tool | Source |
| --- | --- |
| Graphviz | `web [URL="https://example.com"]` |
| D2 | `web: {link: https://example.com}` |
| Mermaid, in a flowchart | `click web "https://example.com"` |

A click on the node opens the link. The `Tab` key goes to each link that shows at the current
step, the browser shows the focus on the node, and `Enter` opens the link.

A screen reader reads the links before the list of the graph. The name of a link is the text
of its node. A link with no text, such as a link on the line of an edge, gets its name from
the list, such as "web to api". A screen reader does not read the tooltip of a link, such as
the attribute `tooltip` of Graphviz, so do not put important text there only.

Graphviz writes one link on the line of an edge and one on its label. The `Tab` key goes to
the link on the label only.

Do not give the `alt` option to a graph with a link. The graph is then one image, and an image
must not hold a link. `--check=a11y` gives the problem `nested-interactive` for a link with an
`href` attribute.

## A decorative diagram

A diagram with an empty `alt` option is decorative, as an image with an empty `alt` is. A
screen reader skips the diagram:

```elixir
slide "the flow" do
  diagram "flow.svg" do
    alt ""
  end
end
```

The root tag of the diagram has `aria-hidden="true"`, and it has no role. A graph gets no list.
An `alt` that holds only spaces has the same effect.

Use an empty `alt` only for a diagram that gives no information, or when the text of the slide
gives the same information. [The `--check` option](check-option.md#checks-with-no-tool) gives a
note for such a diagram, so you can make sure that each one is decorative.

An image and a diagram are different when they have no `alt` option. An image is then
decorative, and a screen reader reads the text or the list of a diagram.

Do not give an empty `alt` to a diagram with a link. The `Tab` key still goes to the link, and
a screen reader gets no name for it. `--check=a11y` gives the problem `aria-hidden-focus` for a
link with an `href` attribute. It finds no problem in a link with `xlink:href`, which Graphviz
writes.

## Edges of a graph

An edge of a graph joins two nodes. With `edges :follow`, the default, an edge without its
own part shows from the step where both of its ends show:

```elixir
slide "the steps of a graph" do
  diagram "system.dot" do
    part "api", at: [from: 2]
    part "store", at: [from: 3]
  end
end
```

| Edge | Ends | Steps |
| --- | --- | --- |
| `web->api` | `web` shows at each step, and `api` from step 2 | From step 2 |
| `api->db` | `api` from step 2, and `store` from step 3 | From step 3 |

An end is a node or a container with its own part. An end without a part, or with a part
without `at`, shows at each step. An edge with two such ends shows at each step. An end of
an edge in Graphviz is the `id` of its node, so the node `db [id="store"]` is the end
`store`.

An edge with its own part keeps the steps of that part, so an edge can show later than its
ends. With `edges :own`, an edge without a part shows at each step, as an element of an SVG
file does.

## Errors

The render gives an error for these:

- a file that it cannot read, or that is not UTF-8;
- a part with an `id` that the file does not have;
- a `move_to` with an `id` that the file does not have, or with an element that has no shape;
- a `.dot` or a `.gv` file when the render does not find Graphviz, and a `.d2` file when
  the render does not find D2;
- a source that the tool cannot draw, such as a source with a syntax error. The message
  gives the message of the tool;
- a source that holds no graph, such as an empty file or a file with only a comment. The
  message names the source. A graph with no node, such as `digraph {}`, is not an error;
- a source of D2 with more than one board. A board is one drawing, and `layers`,
  `scenarios` and `steps` add boards to a source. Put each board into a file of its own.

The DSL and `Expresso.Builder` give an error for the options `layout`, `edges`, `colors` and
`font` of an `.svg` file. They also give an error for a layout of a different tool. The render
gives an error for a font directory without a TTF file, without a regular file, or with more
than one family.

## Theme and SVG file

The document holds the SVG as elements, and not as a picture. The rules of the theme and
of [the css option](css-option.md) thus apply to the parts of the diagram.

The render removes the XML declaration and the DOCTYPE at the start of the file, because
an HTML document cannot hold them. A file from Graphviz, Inkscape or Illustrator thus
works as the tool writes it.

Each view gets its own copy of the file, with its own `id` values. A gradient or a marker
thus works in each view. An `id` in the document is therefore not the same as the `id` in
the file. Write a rule of the css option with a class of the file, and not with an `id`.

A `<style>` element of the file applies only to its copy. Two files with the same class
names, such as two exports of Adobe Illustrator with `.st0`, thus keep their own colors.
An `#id` selector in the `<style>` element gets the `id` of the copy, so a file from
mermaid-cli keeps its colors. The rules of `@keyframes` and `@font-face` stay as they are.

The `id` of a part can hold a point, a colon or a space, such as `step.1`.

## A part that moves

A part with an `on` entity, or with an effect that moves it, goes into a `g` element with
the class `diagram-part`. The theme moves the `g` element, so the part keeps its own
`transform` attribute. A distance in `set: [x: ..., y: ...]` is in the units of the file.

A part inside a `text` element of the file, such as a `tspan`, can fade, dim and change
its color. It cannot move or get an outline.

## Watch mode

The watch mode renders the deck again after a change to the SVG file, or to the source of a
graph. It runs the tool of a graph again only after a change that changes the graph. See
[A graph from Graphviz](#a-graph-from-graphviz).
