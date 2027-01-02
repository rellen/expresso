# Slide options

This page lists each option that a slide takes. Write an option in the block of the slide:

```elixir
slide "results" do
  heading "Results"
  background color: :code_background
  handout :last

  text_area(text: "The build is two times as fast")
end
```

`Expresso.Builder` takes the same options, such as `slide("results", heading: "Results")`.

The column "Replaces" names the [option of the deck](deck-options.md) that the option
replaces for this slide. Without the option, the slide takes the value of the deck.

| Option | Effect | Replaces |
| --- | --- | --- |
| `name "results"` | The name of the slide. It can also be the first argument, as in `slide "results" do`. A [link](goto-option.md) finds the slide by this name. A slide with no heading shows the name in the menu. | |
| `heading "Results"` | The heading that the slide template shows. Without it, the default template shows no heading. | |
| `subheading "Ten runs"` | A sentence under the heading. See [Subheading](#subheading). | |
| `sr_heading false` | Give the slide no hidden heading. By default, a slide with no `h1` gets one that only a screen reader reads. See [Heading of a slide](accessibility.md#heading-of-a-slide). | |
| `section "The plan"` | The title of the section that starts at this slide. By default, the slide is in the section of the slide before it. See [the section option](toc-element.md#section-option-of-a-slide). | |
| `template MySlideTemplate` | A module that makes the body of the slide. See [the template option](template-option.md). | `slide_template` |
| `meta part: 3` | Values of your own for the templates. See [Values of your own](template-option.md#values-of-your-own). | |
| `class "dense"` | CSS class names for the slide. See [the class option](class-option.md). | |
| `background image: "dusk.png"` | An image, a color or a gradient behind the content, or `:none`. See [the background option](background-option.md). | `background` |
| `notes "Ask the room."` | A note of the speaker for each step, in Markdown. See [the notes option](note-element.md#notes-option-of-a-slide). | |
| `hidden true` | Keep the slide out of the talk. The default is `false`. See [the hidden option](hidden-option.md). | |
| `steps 4` | The maximum step number. By default, it is the last step that an element of the slide takes. See [the steps option](overlay-options.md#steps-option-of-a-slide). | |
| `labels ["The question", "The answer"]` | The name of each step, from step 1. See [Step labels](step-labels.md). | |
| `auto_reveal true` | Show each element of the slide at its own step. The default is `false`. See [the auto_reveal option](overlay-options.md#auto_reveal). | |
| `reveal_with_slide true` | Show the first child of `reveal` together with the slide, with no step 0. See [the reveal_with_slide option](reveal-with-slide-option.md). | `reveal_with_slide` |
| `handout [2, :last]` | The steps that get a page in the handout view and on paper: `:all`, `:last` or step numbers. See [Handout view](presenter.md#handout-view). | `handout` |
| `advance 10_000` | The time of each step in milliseconds, a list of times, or `false`. The present view then goes to the next step after that time. See [the advance option](advance-option.md). | `advance` |
| `time 35_000` | The planned time of each step in milliseconds, or a list of times, for the pace in the speaker view. It needs the `duration` option of the deck. See [the time option](time-option.md). | |
| `transition :zoom` | The transition between the slide before and this slide. See [the transition option](transition-option.md). | `transition` |
| `morph :off` | The mode of the morph between the slide before and this slide. See [the morph option](morph-option.md). | `morph` |
| `effect :grow` | How each element with an `at` option shows and hides. See [the overlay options](overlay-options.md). | `effect` |
| `speed :slow` | The time of each animation of an element. See [the overlay options](overlay-options.md). | `speed` |
| `easing :ease_out` | The easing of each animation of an element. See [the overlay options](overlay-options.md). | `easing` |

## Subheading

The `subheading` option puts one sentence directly under the heading, in the color `--muted`
of the theme:

```elixir
slide "results" do
  heading "Results"
  subheading "Ten runs of <code>mix test</code> :icon:timer:"
end
```

- The text can contain HTML and [icons](icon-element.md#an-icon-in-a-text), as the text of
  [a text area](text-area-element.md#html) can. `heading` takes plain text, and a tag in it
  shows as text.
- The document writes it as a `p` element, so use only inline tags, such as `<b>` or `<a>`.
- It shows at each step. A tag with
  [the attribute `at`](overlay-options.md#a-part-of-a-text) is an error. Put a text with steps
  into a `text_area`.
- A slide can have a subheading and no heading.
