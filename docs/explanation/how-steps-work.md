# How the steps of a slide work

For the tasks, see [Animate elements in a slide](../how-to/animate-elements.md).

## A slide has one state for each step

A slide is a function of a step number. For each step, the deck tells which elements show,
and how they look. Expresso writes all these states into the HTML document one time. The
browser then shows the state of the current step.

The document holds no timeline. The step number alone gives the state of the slide, so a
step back shows the earlier state again. The browser calculates the values between two
states, such as the places of a box that moves.

An element that does not show keeps its space. Thus the other elements stay in place when
it shows.

## A counter gives the step numbers

An element can name its step with a number, such as `at 3`, or with `at :next`. Each slide
has a counter that starts at 1. `:next` takes the current value of the counter, and then
it adds 1 to the counter.

With `:next`, you can move an element to a different position in the slide and change no
number. One element can also take two steps. Its `at` option takes the step at which it
shows, and its `on` entity takes the step at which it changes.

## A pause shows no element

An element with no `at` option shows at each step. `pause()` only adds 1 to the counter,
so it shows nothing by itself. An element after it reads the new value with `:next`. In
Beamer, `\pause` shows the content after it. The slide option `auto_reveal true` gives a
similar result: the elements of the slide show one after the other.

## A list opens at step 0, with no item

With `reveal true`, each item of a list shows at its own step. The slide opens at
[step 0](../reference/overlay-options.md#step-0) with its heading and no item, and the first
item shows at step 1. The audience thus cannot read an item before the presenter introduces
the slide. PowerPoint, Keynote and reveal.js open such a slide in the same way.

A different solution is to show the first item at step 2. Each number that you wrote, such
as `at 2` for a box that shows with the second item, is then wrong by one. With a step 0,
the second item stays at step 2, and the box still shows with it.

## A child shows only with its parent

An element can hold other elements, and each of them can have its own steps. A child shows
only when each of its parents shows. A child with a step at which its parent does not show
is a mistake, so the compiler gives an error.

## An element changes its look, and not its content

An `on` entity changes the look of an element at a step, such as its place, its size or
its color. It cannot change the text, the children or the kind of the element. CSS can
animate one element, but it has no values between two different elements.

Thus a change of the content needs two elements with different steps. See
[Show an element from a step](../how-to/animate-elements.md#show-an-element-from-a-step).

## The handout has one page for each step

On one page with all the steps, an element that moves has one place only, and the sequence
is lost. The handout view and a print therefore have one page for each step. Step 0 has no
page, because it shows less than step 1.

For each form and each option, see [Overlay options](../reference/overlay-options.md).
