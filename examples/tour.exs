# A deck that teaches Expresso with Expresso. Render it from the root of this
# repository. The render needs Node, for the formula and for the diagram:
#
#     mix expresso examples/tour.exs tour.html

defmodule Tour.Frame do
  @moduledoc "The header of each slide: the section and the name of the deck."

  use Expresso.Template.Deck

  def header(assigns) do
    temple do
      div class: "tour-header" do
        span(do: @slide.metadata[:section])
        span(do: @deck.name)
      end
    end
  end

  def footer(_assigns), do: temple(do: nil)
end

defmodule Tour.Example do
  @moduledoc "Shows a block of the deck and its source."

  @doc "Show one sentence under the heading."
  defmacro lead(text), do: quote(do: text_area(text: unquote(text), class: "lead"))

  @doc """
  Show the source of the block at the left, and the elements of the block at the right.

  | Option | Effect |
  | --- | --- |
  | `below: true` | The elements are under the source. |
  | `width` | The width of the source. |
  | `focus` | The texts of the lines in focus, one for each step of the slide. |
  """
  defmacro example(opts \\ [], do: block) do
    code = [text: source(__CALLER__), class: "source"] ++ focus(opts[:focus])

    if opts[:below] do
      quote do
        code "elixir", unquote(code)
        unquote(block)
      end
    else
      quote do
        columns do
          class "example"
          align :center

          column do
            width unquote(opts[:width] || "48%")
            code "elixir", unquote(code)
          end

          column do
            unquote(block)
          end
        end
      end
    end
  end

  # The element with `at from: 1` has its own counter. The steps of the source
  # and of the result thus agree.
  defp focus(nil), do: []
  defp focus(texts), do: [at: [from: 1], highlight: for(text <- texts, do: [from: text])]

  # The lines between the call of the macro and its `end`, with no indent.
  defp source(%{file: file, line: line}) do
    [call | rest] = file |> File.read!() |> String.split("\n") |> Enum.drop(line - 1)
    [indent] = Regex.run(~r/^ */, call)

    rest
    |> Enum.take_while(&(&1 != indent <> "end"))
    |> Enum.map_join("\n", &String.replace_prefix(&1, indent <> "  ", ""))
  end
end

defmodule Tour do
  use Expresso

  import Tour.Example

  name "Expresso in Expresso"
  description "A tutorial that teaches you to write a deck with Expresso."
  root __DIR__
  template Tour.Frame

  theme dark: :catppuccin_mocha, light: :one_light
  css "tour/tour.css"
  scale :fit
  slide_numbers true
  duration 20

  slide "title" do
    class "cover"
    heading "Expresso in Expresso"
    notes "Welcome the audience. This deck takes 15 to 20 minutes."

    columns do
      column do
        width "66%"
        align :top
        text_area text: "Learn to write slides in Elixir"

        text_area do
          class "hint"
          text "Press <kbd>j</kbd> for the next step, and <kbd>?</kbd> for the list of keys."
        end
      end

      column do
        icon "coffee", size: "7rem", color: :accent
      end
    end
  end

  slide "plan" do
    heading "The plan"

    notes """
    Each section needs one to three minutes.
    The option `section` of a slide starts a section, and the element `toc` makes this list.
    """

    columns do
      class "example"
      align :center

      column do
        list do
          item "Most slides show code and what it makes"

          item "The examples are about <b>Hits</b>, a process that counts the visits to a web page"

          item "Click a section to go to it, or press <kbd>m</kbd> for the menu"
        end
      end

      column do
        toc()
      end
    end
  end

  # ── The first slide ──

  slide "one file" do
    section "The first slide"
    heading "A deck is one file"

    notes """
    The file is `examples/tour/first.exs`.
    The name after `slide` is the name for links and for error messages.
    """

    lead("A module with <code>use Expresso</code> is a deck. A slide has a heading and elements.")

    columns do
      class "example"
      align :center

      column do
        width "48%"

        code "elixir" do
          class "source"
          src "tour/first.exs"
        end
      end

      column do
        image "tour/first.png" do
          alt "The slide of this file, with the heading Hits and one sentence"
          window :macos
          window_title "first.html"
        end
      end
    end
  end

  slide "render" do
    heading "Render the file, or watch it"

    notes """
    The watch mode is the fastest way to write a deck. Save the file, and look at the browser.
    """

    lead("The result is one HTML file. It needs no network and no server.")

    code do
      class "source"
      window :terminal
      window_title "~/talks"

      text """
      # Add {:expresso, github: "rellen/expresso", only: :dev, runtime: false} to mix.exs
      $ mix deps.get

      # Write one HTML file, and open it in a browser
      $ mix expresso first.exs first.html

      # Or open http://127.0.0.1:4100/, which shows each change of the file
      $ mix expresso first.exs --watch
      """
    end
  end

  slide "text and lists" do
    heading "Text and lists"

    notes """
    A text accepts HTML, so write `&lt;` for the character `<`.
    The icons come from Lucide, which has more than 2,000 of them.
    """

    lead("A text accepts HTML. <code>&#58;icon:eye:</code> in a text is an icon.")

    example do
      text_area do
        text "Hits is <b>one process</b>"
      end

      list do
        item "It holds a count"

        item "It takes two messages" do
          list do
            item ":icon:plus: a visit"
            item ":icon:eye: a question"
          end
        end
      end
    end
  end

  slide "columns" do
    heading "Columns"

    notes """
    A slide puts its elements one below the other. `columns` puts them side by side.
    The option `align` puts the elements of the columns at the top, in the center or at the bottom.
    """

    lead("Columns share the width. The option <code>width</code> gives one column its own part.")

    example below: true do
      columns do
        column do
          width "30%"
          stat 1250
        end

        column do
          text_area text: "visits today, each one a message to Hits"
        end
      end
    end
  end

  # ── Steps ──

  slide "reveal" do
    section "Steps"
    heading "Show one item at a time"

    notes """
    Press j three times. Then press k to go back.
    The slide opens with an empty list, which is step 0.
    """

    lead(
      "<code>reveal</code> gives each item a step. <code>dim</code> dims the items before it. Press <kbd>j</kbd>."
    )

    example do
      list do
        reveal true
        dim true
        item "A browser asks for a page"
        item "The web server calls Hits"
        item "Hits adds one"
      end
    end
  end

  slide "at" do
    heading "Choose the steps of an element"

    notes """
    An element without `at` shows at each step.
    A hidden element keeps its place, so nothing else moves.
    """

    lead(
      "<code>at</code> takes a step, a range such as <code>2..4</code>, or <code>from: 2</code>."
    )

    example focus: ["Each", "From", "Only"] do
      text_area do
        text "Each step"
      end

      text_area do
        at from: 2
        text "From step 2"
      end

      text_area do
        at 3
        text "Only step 3"
      end
    end
  end

  slide "on" do
    heading "Point at an element"

    notes """
    `on` changes the look for its step only. Use a range, such as `2..4`, for a longer time.
    """

    lead("<code>on</code> changes an element at a step. Each theme has these three states.")

    example focus: ["on 1", "on 2", "on 3"] do
      list do
        item "An outline" do
          on 1, state: :alert
        end

        item "A bar at the left" do
          on 2, state: :highlight
        end

        item "Less contrast" do
          on 3, state: :dim
        end
      end
    end
  end

  slide "set" do
    heading "Move, scale, turn and fade"
    notes "Each value is for one step. The element goes back to its own look after that."

    lead(
      "<code>set</code> takes values of your own. The element moves from one value to the next."
    )

    example focus: ["on 1", "on 2", "on 3", "on 4"] do
      stat 42 do
        label "visits"
        on 1, set: [x: "-3rem"]
        on 2, set: [scale: 1.6]
        on 3, set: [rotate: "-10deg"]
        on 4, set: [opacity: 0.3]
      end
    end
  end

  slide "part of a text" do
    heading "Change a part of a text"
    notes "A hidden word keeps its place, so the sentence does not move."

    lead("A tag in a text takes steps too. <code>2-</code> is step 2 and each step after it.")

    example focus: ["Hits", "<b", "<em"] do
      text_area do
        text """
        Hits answers
        <b at="2-">1,251</b>,
        <em at="3" state="alert">one</em>
        more than before.
        """
      end
    end
  end

  slide "effects" do
    heading "Choose how an element comes in"
    notes "Choose one effect for a talk. This slide uses each of them so that you can compare."

    lead(
      "Give <code>effect</code> to an element, to a slide or to the deck. Press <kbd>j</kbd> six times."
    )

    example do
      list do
        reveal true
        item "fade, the default"
        item "fly_up", effect: :fly_up
        item "grow", effect: :grow
        item "wipe", effect: :wipe
        item "blur", effect: :blur
        item "type", effect: :type
      end
    end
  end

  # ── Code ──

  slide "code" do
    section "Code"
    heading "Show code from a file"

    notes """
    The line numbers can change, and the slide stays correct.
    The render stops with an error if it does not find a text.
    """

    lead(
      "The slide finds the lines by their text. <code>highlight</code> puts one group in focus at a step."
    )

    example below: true do
      code "elixir" do
        src "tour/hits.ex"
        lines from: "def handle_call", to: :block
        highlight [[from: "def"], [from: "count ="], [from: "{:reply"]]
        window :macos
      end
    end
  end

  slide "version 1" do
    heading "Go from one version to the next"
    notes "Show the problem first: all pages share one count."

    lead("Hits has one count. We want a count for each page. Press <kbd>j</kbd>.")

    code "elixir" do
      src "tour/hits.ex"
      lines from: "def handle_call", to: :block
      window :macos
    end
  end

  slide "version 2" do
    heading "Go from one version to the next"

    notes """
    The state is now a map with a count for each page. No option is necessary for the movement.
    """

    lead("Two slides with one code element each. The words that they share move.")

    code "elixir" do
      src "tour/hits_by_page.ex"
      lines from: "def handle_call", to: :block
      window :macos
    end
  end

  # ── Charts, diagrams and trees ──

  slide "chart" do
    section "Charts, diagrams and trees"
    heading "Draw a chart from numbers"

    notes """
    `title` is the name of the chart for a screen reader. `effect :grow` makes the bars grow.
    """

    lead(
      "<code>reveal</code> shows one series at each step. <code>:bar</code> is one of 13 kinds of chart."
    )

    example width: "44%" do
      chart :bar do
        title "Visits each day"
        categories ["Mon", "Tue", "Wed"]
        reveal true
        effect :grow
        series "Home", [120, 180, 240]
        series "Docs", [60, 90, 150]
      end
    end
  end

  slide "frames" do
    heading "Show a change over time"

    notes """
    The file has one row for each week and each page.
    `sort` puts the largest bar first, so Docs goes past Home in week 3.
    """

    lead("Each week of the CSV file is a frame, and each frame takes a step.")

    example width: "44%" do
      chart :bar do
        title "Visits to each page"
        src "tour/visits.csv"
        frames "week"
        sort true
        count true
      end
    end
  end

  slide "diagram" do
    heading "Draw a diagram from text"
    notes "Node draws the diagram at the render. The browser needs no script for it."

    lead(
      "The source is Mermaid. A <code>part</code> is a node, and an edge shows with its two nodes."
    )

    example do
      diagram do
        lang :mermaid
        width "15%"

        source """
        flowchart TD
          browser[Browser] --> web[Web]
          web --> hits[(Hits)]
        """

        part "web", at: [from: 2]
        part "hits", at: [from: 3]
      end
    end
  end

  slide "tree" do
    heading "Show a hierarchy as a tree"

    notes """
    `reveal :levels` shows one level at each step. A tree can also get its nodes from a file.
    """

    lead("A supervisor and its children. Each node takes steps, as each other element does.")

    example do
      tree do
        title "The processes of the site"
        reveal :levels
        box width: 150, height: 72

        node "Site" do
          node "Web"
          node "Database"

          node "Hits" do
            on 3, state: :highlight
          end
        end
      end
    end
  end

  # ── Math ──

  slide "math" do
    section "Math"
    heading "Explain a formula"
    notes "With 2,000 visits a second and 0.2 ms for each visit, Hits works 40% of the time."

    lead("Hits works for a part ρ of the time: λ visits a second, and s seconds for each visit.")

    example width: "67%", focus: ["tex ~S", "on 2", "on 3"] do
      math do
        tex ~S"\rho = \part{rate}{\lambda}\,\part{time}{s}"

        part "rate" do
          on 2, state: :alert
        end

        part "time" do
          on 3, set: [color: "var(--accent)"]
        end
      end
    end
  end

  # ── Pictures, video and web pages ──

  slide "image" do
    section "Pictures and pages"
    heading "Show a picture"
    notes "An image without `alt` is decorative, and a screen reader skips it."

    lead("The document holds the file. <code>alt</code> is the text for a screen reader.")

    example do
      image "tour/page.png" do
        alt "A page with the number 3"
        width "42%"
        window :macos
        window_title "localhost:4000"
      end
    end
  end

  slide "video" do
    heading "Play a recording"
    notes "The video has no sound. `controls true` lets you turn the sound on."

    lead("The video plays when its slide shows. Paper and the overview show the poster.")

    example do
      video "tour/page.webm" do
        title "Three visits to the page"
        poster "tour/page.png"
        width "42%"
      end
    end
  end

  slide "embed" do
    heading "Run a web page"
    notes "This is a real page in a frame. Without `interactive`, a click goes to the next step."

    lead("Click the button. Then click the slide next to the page to go on.")

    example do
      embed "tour/page.html" do
        title "The page of Hits"
        fallback "tour/page.png"
        interactive true
        width "42%"
        window :macos
        window_title "localhost:4000"
      end
    end
  end

  # ── The look ──

  slide "theme" do
    section "The look"
    heading "Choose a theme"
    notes "The browser uses the variant that agrees with the setting of the computer."

    lead(
      "These are the options of this deck. Press <kbd>t</kbd> for the other variant of its theme."
    )

    columns do
      class "example"
      align :center

      column do
        width "63%"

        # The `\s` is a space. With it, this text is not a second match in the file.
        code "elixir" do
          class "source"
          src "tour.exs"
          lines from: "theme\sdark:", to: "duration 20"
        end
      end

      column do
        stat 27, label: "built-in themes"
      end
    end
  end

  slide "background" do
    background image: "animations/dusk.png", dim: 0.85
    transition :zoom
    heading "Make one slide different"
    notes "`dim` puts the background color over the picture, so that you can read the text."

    lead("A slide can replace options of the deck. This is the start of this slide.")

    code "elixir" do
      class "source"
      src "tour.exs"
      lines from: "slide \"background\" do", to: "heading"
    end
  end

  slide "css" do
    heading "Write your own style"

    notes """
    `--accent` is a color of the theme, so the rule is correct in the light and the dark variant.
    """

    lead(
      "<code>css</code> gives the deck a style sheet, and <code>class</code> connects an element to a rule."
    )

    example do
      text_area do
        class "loud"
        text "1,251 visits"
      end

      code "css" do
        src "tour/tour.css"
        lines from: ".loud", to: :block
      end
    end
  end

  # ── The presenter ──

  slide "keys" do
    section "The presenter"
    heading "Learn these keys"
    notes "Give each person a minute to try the keys."

    lead("Try each one. Press <kbd>?</kbd> for the list of all keys.")

    table do
      header true
      row ["Key", "Action"]
      row ["<kbd>j</kbd> <kbd>k</kbd>", "The next step, and the step before"]

      row [
        "<kbd>o</kbd> <kbd>m</kbd>",
        "All slides as pictures, and the menu of slides and steps"
      ]

      row ["<kbd>12</kbd> <kbd>Enter</kbd>", "Go to slide 12"]
      row ["<kbd>b</kbd> <kbd>f</kbd>", "A black screen, and the full screen"]
      row ["<kbd>s</kbd>", "The speaker view, in a second window"]
    end
  end

  slide "speaker" do
    heading "Write notes"
    notes "Notes are **Markdown**."
    note "This is for step 2.", at: 2

    lead("Press <kbd>s</kbd>. A second window shows the notes, the next step and a timer.")

    columns do
      class "example"
      align :center

      column do
        width "48%"

        code "elixir" do
          class "source"
          src "tour.exs"
          lines from: "slide \"speaker\" do", to: "at: 2"
        end
      end

      column do
        list do
          reveal true
          item "The notes of the step"
          item "The next step"
          item "The time, and the time left"
        end
      end
    end
  end

  slide "point" do
    heading "Point, draw and zoom"
    notes "Press the key again to stop. Esc ends a zoom."

    lead("Try the keys on the tree. The two windows show the same marks.")

    columns do
      class "example"
      align :center

      column do
        width "48%"

        table do
          row ["<kbd>l</kbd>", "A laser pointer"]
          row ["<kbd>x</kbd>", "A pen: drag to draw"]
          row ["<kbd>h</kbd>", "Highlighter or pen"]
          row ["<kbd>c</kbd>", "Remove the lines"]
          row ["<kbd>z</kbd>", "A click zooms in"]
        end
      end

      column do
        tree do
          title "The processes of the site"
          box width: 150, height: 72

          node "Site" do
            node "Web"
            node "Hits"
            node "Database"
          end
        end
      end
    end
  end

  slide "time" do
    heading "Keep to the time"

    notes """
    Add `?rehearse` to the address of the deck. Then press e in the speaker view after the last slide.
    """

    lead("The speaker view shows the time left. It is amber when you are late.")

    table do
      header true
      row ["Write, or open", "Effect"]
      row ["<code>duration 20</code>", "The length of the talk in minutes"]
      row ["<code>time 30_000</code>", "The planned time of each step of a slide"]
      row ["<code>advance 10_000</code>", "The deck goes to the next step by itself"]

      row [
        "<code>?rehearse</code>",
        "A rehearsal: <kbd>e</kbd> shows the time of each slide"
      ]
    end
  end

  # ── The end ──

  slide "export" do
    section "The end"
    heading "Check it and export it"
    notes "The layout check, the PDF and the PNG files need Chrome or Chromium."

    lead("Give one of these options to <code>mix expresso first.exs</code>.")

    table do
      header true
      row ["Option", "Result"]
      row ["<code>--check</code>", "A report of problems, such as a low contrast"]
      row ["<code>--check=layout</code>", "Also each element that does not fit the slide"]
      row ["<code>--check=a11y</code>", "Also each problem for a screen reader"]
      row ["<code>--pdf first.pdf</code>", "A page for each slide"]
      row ["<code>--png slides</code>", "A picture of each slide"]
    end
  end

  slide "more" do
    heading "What this deck left out"
    notes "Use a hidden slide for the answer to a question that you expect."

    lead(
      "The link goes to a slide with <code>hidden true</code>. The keys <kbd>j</kbd> and <kbd>k</kbd> skip that slide."
    )

    list do
      item "More elements", goto: [slide: "more elements"]
      item "A deck from data, with a <code>for</code> loop or with <code>Expresso.Builder</code>"
      item "Templates for the header and for the slides"
      item "Graphs from Graphviz and D2, and the steps of a proof"
      item "Sounds, and large files next to the document"
    end
  end

  slide "more elements" do
    hidden true
    heading "More elements"

    columns do
      class "example"
      align :center

      column do
        callout :tip do
          text_area text: "This is a <code>callout</code>."
        end

        quotation "This is a quotation." do
          by "The source"
        end
      end

      column do
        qr_code "https://rellen.github.io/expresso/"
      end
    end

    shape :arrow, from: ["50%", "78%"], to: ["61%", "62%"]
    footnote "This is a footnote, and the arrow is a <code>shape</code>."
  end

  slide "end" do
    heading "Write your deck"
    notes "Thank the audience. The QR code goes to the documents."

    columns do
      class "example"
      align :center

      column do
        width "62%"

        list do
          item ~s(<a href="https://rellen.github.io/expresso/make-your-first-deck.html">Make your first deck</a>: a tutorial)

          item ~s(<a href="https://rellen.github.io/expresso/placement.html">The elements</a> and their options)

          item ~s(<a href="https://rellen.github.io/expresso/animate-elements.html">Animate elements</a>, for more steps)

          item ~s(<a href="https://github.com/rellen/expresso/blob/main/examples/tour.exs">The source of this deck</a>)
        end
      end

      column do
        qr_code "https://rellen.github.io/expresso/"
      end
    end
  end
end
