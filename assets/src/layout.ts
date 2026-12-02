// The layout check of `?check` in the address.
//
// The check shows each step of the deck in the present view, one after the
// other, and it measures the elements of the slide. It finds three kinds of
// problem:
//
// - `outside`: an element goes past an edge of the window, so a part of it
//   does not show. The check measures what the element shows: its text and
//   its content, and not its box. A text box is as wide as the slide, so its
//   box goes past an edge when it moves, while its text stays in the window.
// - `wrap`: a line of a code element is too long for its box, so the browser
//   breaks it into two or more lines on the slide.
// - `small`: a chart, a diagram or a tree has text that is smaller than
//   `legible`. Its SVG scales to the height that is left in the slide, and
//   its text scales with it. Thus a long heading can make the text too small
//   to read, while the SVG stays in the window.
//
// The size of the window changes the layout, so the report gives the size.
// The check sets the time of each animation to zero, and it then reads the
// final place of each element at each step.
//
// The functions that calculate take numbers and return numbers, so the tests
// run them without a document. `audit` and `report` read and write the
// document.

import { visible } from "./morph.ts";
import { ELEMENT_KINDS } from "./schema.ts";

// A rectangle in the coordinates of the window.
export type Box = Readonly<{
  left: number;
  top: number;
  right: number;
  bottom: number;
}>;

export type Edge = "left" | "top" | "right" | "bottom";

// One problem of the layout. `amount` is the distance past the edge in
// pixels for `outside`, the number of broken lines for `wrap`, and the size
// of the smallest text in pixels for `small`. `limit` is the smallest size
// that the check accepts, for `small` only. `step` is the first step that has
// the problem.
export type Problem = Readonly<{
  slide: number;
  step: number;
  kind: "outside" | "wrap" | "small";
  edge: Edge | null;
  amount: number;
  limit?: number;
  element: string;
}>;

// A distance of one pixel or less comes from the rounding of the browser.
const TOLERANCE = 1;

// A line of code that is more than this number of times its line height is a
// broken line. A line with no break is one line height.
const BROKEN = 1.5;

// The height of the window divided by this number is the smallest size of
// text in a chart, a diagram or a tree.
const LINES = 60;

// The smallest box that holds each box. No box returns null.
export function union(boxes: readonly Box[]): Box | null {
  if (boxes.length === 0) {
    return null;
  }
  return {
    left: Math.min(...boxes.map((box) => box.left)),
    top: Math.min(...boxes.map((box) => box.top)),
    right: Math.max(...boxes.map((box) => box.right)),
    bottom: Math.max(...boxes.map((box) => box.bottom)),
  };
}

// The part of a text box that shows inside a box that cuts its text, such as a
// box with an ellipsis. The cut is horizontal. No part returns null. A spread
// of a DOMRect is empty, so the result names each side.
export function cut(box: Box, clip: Box): Box | null {
  const left = Math.max(box.left, clip.left);
  const right = Math.min(box.right, clip.right);
  return right > left
    ? { left, top: box.top, right, bottom: box.bottom }
    : null;
}

// The edge that a box goes past by the largest distance, with that distance.
// A box inside the area returns null.
export function past(
  box: Box,
  area: Box,
): { edge: Edge; amount: number } | null {
  const distances: [Edge, number][] = [
    ["left", area.left - box.left],
    ["top", area.top - box.top],
    ["right", box.right - area.right],
    ["bottom", box.bottom - area.bottom],
  ];
  let found: { edge: Edge; amount: number } | null = null;
  for (const [edge, amount] of distances) {
    if (amount > TOLERANCE && (found === null || amount > found.amount)) {
      found = { edge, amount: Math.round(amount) };
    }
  }
  return found;
}

// The number of lines that the browser broke, from the height of each line
// of a code element and the line height of the element.
export function broken(heights: readonly number[], lineHeight: number): number {
  if (!(lineHeight > 0)) {
    return 0;
  }
  return heights.filter((height) => height > lineHeight * BROKEN).length;
}

// The size in pixels of a text of an SVG on the screen: its font size in the
// units of the SVG, times the vertical scale of its transformation matrix.
// The matrix maps the vertical unit of the text to the vector (c, d).
export function scaled(
  fontSize: number,
  matrix: Readonly<{ c: number; d: number }>,
): number {
  return fontSize * Math.hypot(matrix.c, matrix.d);
}

// The smallest size of text, in pixels, in a chart, a diagram or a tree in a
// window of this height. A projector shows each window at the same height on
// the screen, so a part of the height is a size that the audience sees the
// same way at each size of the window: 12 px at 1280 × 720, and 18 px at
// 1920 × 1080.
export function legible(height: number): number {
  return height / LINES;
}

// The size of the smallest text, rounded down to a tenth of a pixel, when it
// is smaller than the limit. No text, or no text smaller than the limit,
// returns null.
export function smallest(
  sizes: readonly number[],
  limit: number,
): number | null {
  const found = Math.min(...sizes.filter((size) => size > 0));
  return found < limit ? Math.floor(found * 10) / 10 : null;
}

// The text that names an element in the report: its kind and the start of
// its text. A text of more than 40 characters ends with "…".
export function label(kind: string, text: string): string {
  const words = text.replace(/\s+/g, " ").trim();
  const start = words.length > 40 ? `${words.slice(0, 40)}…` : words;
  return start === "" ? kind : `${kind} “${start}”`;
}

// The sentence of the report for one problem.
export function sentence(problem: Problem): string {
  const where = `Slide ${problem.slide}, step ${problem.step}`;
  if (problem.kind === "wrap") {
    const lines =
      problem.amount === 1 ? "1 line breaks" : `${problem.amount} lines break`;
    return `${where}: ${lines} in the ${problem.element}`;
  }
  if (problem.kind === "small") {
    const limit = Math.round((problem.limit ?? 0) * 10) / 10;
    return `${where}: the text in the ${problem.element} is ${problem.amount} px, less than 1/${LINES} of the window height (${limit} px)`;
  }
  return `${where}: the ${problem.element} goes ${problem.amount} px past the ${problem.edge} edge`;
}

// The elements of a slide: each kind of `Expresso.Element.kinds/0`. A part of
// a diagram is not one of them, because a part can move past the box of its
// diagram.
const ELEMENTS = ELEMENT_KINDS.map(([name]) => `.${name}`).join(", ");

// The content of an element: the tags that show their box. The content can
// be wider than the box of its element, so the check also measures each one.
// The `svg` of a line or an arrow covers the whole slide, so the check
// measures its `line`, and not the `svg`. The table of a chart is for a
// screen reader, and the eye does not see it.
const CONTENT =
  "math, img, svg:not(.shape-line), pre, iframe, table:not(.chart-table), .shape-line line";

const MEASURED = `${ELEMENTS}, ${CONTENT}`;

// The kind of an element for the report, such as `text area`. An element
// outside each kind gives its first class or its tag name.
function kind(element: Element): string {
  const found = ELEMENT_KINDS.find(([name]) =>
    element.classList.contains(name),
  );
  return (
    found?.[1] ??
    element.classList[0] ??
    element.tagName.toLowerCase()
  ).replace("-", " ");
}

// The element that the report names. The content of an element takes its
// element.
function named(measured: Element): Element {
  return measured.closest(ELEMENTS) ?? measured;
}

// The name of an element for the report. An image gives its alt text, and a
// diagram gives the title of its SVG.
function name(measured: Element): string {
  const element = named(measured);
  const image = element.querySelector("img");
  if (image !== null) {
    return label(kind(element), image.alt);
  }
  const title = element.querySelector("svg > title");
  if (title !== null) {
    return label(kind(element), title.textContent ?? "");
  }
  return label(kind(element), element.textContent ?? "");
}

// The name of the element of a slide that holds a node, such as
// `text area “Notes for the speaker”`, or null for a node outside each
// element of a slide, such as an entry of the menu. A copy of a slide in the
// overview or in the handout view gives the same name as the slide.
export function owner(node: Element): string | null {
  return node.closest(ELEMENTS) === null ? null : name(node);
}

// The texts for a screen reader. The style sheet hides each from the eye in a
// box of 1 px, and its text runs out of that box, so the check skips them.
const SCREEN_READER =
  ".chart-table, .stat-text, .table-caption-hidden, .tree-list, .graph-list";

function shown(element: Element): boolean {
  const style = getComputedStyle(element);
  return style.visibility !== "hidden" && style.display !== "none";
}

// An element that cuts its text with an ellipsis, such as the label of a box
// of a tree.
function ellipsis(element: Element): boolean {
  const style = getComputedStyle(element);
  return (
    style.textOverflow !== "clip" &&
    (style.overflowX === "hidden" || style.overflowX === "clip")
  );
}

// The box of the part of a text that shows: the box of the range, cut by each
// element from the parent of the text to `element` that cuts it with an
// ellipsis. A text that these elements cut whole returns null.
function textBox(node: Node, element: Element): Box | null {
  const range = document.createRange();
  range.selectNodeContents(node);
  let box: Box | null = range.getBoundingClientRect();
  for (
    let each = node.parentElement;
    box !== null && each !== null;
    each = each === element ? null : each.parentElement
  ) {
    if (ellipsis(each)) {
      box = cut(box, each.getBoundingClientRect());
    }
  }
  return box;
}

// The box of what an element shows. A tag of the content shows its box. Each
// other element shows its text and its content, so its box is the union of
// the boxes of each text and each tag of its content that show. An element
// that shows nothing returns null.
function extent(element: Element): Box | null {
  if (element.matches(CONTENT)) {
    return element.getBoundingClientRect();
  }
  const boxes: Box[] = [];
  const walker = document.createTreeWalker(element, NodeFilter.SHOW_TEXT);
  for (let node = walker.nextNode(); node !== null; node = walker.nextNode()) {
    const parent = node.parentElement;
    if (
      (node.textContent ?? "").trim() !== "" &&
      parent !== null &&
      shown(parent) &&
      parent.closest(SCREEN_READER) === null
    ) {
      const box = textBox(node, element);
      if (box !== null) {
        boxes.push(box);
      }
    }
  }
  for (const content of Array.from(element.querySelectorAll(CONTENT))) {
    if (shown(content)) {
      boxes.push(content.getBoundingClientRect());
    }
  }
  return union(
    boxes.filter((box) => box.right > box.left || box.bottom > box.top),
  );
}

// The problems of the slide that shows now. An element that goes past an edge
// counts only when no element inside it goes past the same edge, so the
// report names the innermost element. The height of a line comes from
// `offsetHeight`, which does not change when an `on` entity turns the code.
// Each problem comes with the element that the report names.
function measure(
  slide: HTMLElement,
  number: number,
  step: number,
): [Element, Problem][] {
  const area: Box = {
    left: 0,
    top: 0,
    right: window.innerWidth,
    bottom: window.innerHeight,
  };
  const elements = Array.from(slide.querySelectorAll(MEASURED)).filter(shown);
  const outside = new Map<Element, { edge: Edge; amount: number }>();
  for (const element of elements) {
    const box = extent(element);
    const found = box === null ? null : past(box, area);
    if (found !== null) {
      outside.set(element, found);
    }
  }
  const problems: [Element, Problem][] = [];
  for (const [element, { edge, amount }] of outside) {
    const inner = Array.from(outside).some(
      ([other, found]) =>
        other !== element && element.contains(other) && found.edge === edge,
    );
    if (!inner) {
      const problem = { kind: "outside", edge, amount } as const;
      problems.push([
        named(element),
        { slide: number, step, ...problem, element: name(element) },
      ]);
    }
  }
  // A code element with `wrap` breaks its long lines on purpose.
  for (const code of elements.filter(
    (each) => each.matches(".code") && !each.matches(".code-wrap"),
  )) {
    const pre = code.querySelector("pre");
    const lineHeight =
      pre === null ? 0 : parseFloat(getComputedStyle(pre).lineHeight);
    const heights = Array.from(code.querySelectorAll(".line"))
      .filter(shown)
      .map((line) => (line as HTMLElement).offsetHeight);
    const amount = broken(heights, lineHeight);
    if (amount > 0) {
      problems.push([
        named(code),
        {
          slide: number,
          step,
          kind: "wrap",
          edge: null,
          amount,
          element: name(code),
        },
      ]);
    }
  }
  const limit = legible(window.innerHeight);
  for (const svg of Array.from(slide.querySelectorAll(SCALED)).filter(shown)) {
    const amount = smallest(sizes(svg), limit);
    if (amount !== null) {
      problems.push([
        named(svg),
        {
          slide: number,
          step,
          kind: "small",
          edge: null,
          amount,
          limit,
          element: scaledName(svg),
        },
      ]);
    }
  }
  return problems;
}

// The SVGs that scale with their element, and their text with them.
const SCALED = ".chart > svg, .diagram > svg, .tree > svg";

// The size on the screen of each text that the eye sees in a scaled SVG: each
// `text` element, and each HTML text in a `foreignObject`, such as a box of a
// tree. The HTML text takes the scale of its `foreignObject`.
function sizes(svg: Element): number[] {
  const size = (element: Element, graphic: Element): number => {
    const matrix = (graphic as SVGGraphicsElement).getScreenCTM();
    return matrix === null
      ? 0
      : scaled(parseFloat(getComputedStyle(element).fontSize), matrix);
  };
  const found = Array.from(svg.querySelectorAll("text"))
    .filter(seen)
    .map((text) => size(text, text));
  for (const object of Array.from(svg.querySelectorAll("foreignObject"))) {
    const walker = document.createTreeWalker(object, NodeFilter.SHOW_TEXT);
    for (
      let node = walker.nextNode();
      node !== null;
      node = walker.nextNode()
    ) {
      const parent = node.parentElement;
      if (
        parent !== null &&
        (node.textContent ?? "").trim() !== "" &&
        shown(parent) &&
        visible(parent)
      ) {
        found.push(size(parent, object));
      }
    }
  }
  return found;
}

// A text that the eye sees at this step. A layer of a chart with frames, or
// a series before its step, has the opacity 0.
function seen(text: Element): boolean {
  return (text.textContent ?? "").trim() !== "" && visible(text);
}

// The name of a chart is its title, which its SVG holds in `aria-label`. A
// tree gives the `aria-label` of its first list. A diagram gives the title of
// its SVG.
function scaledName(svg: Element): string {
  const parent = svg.parentElement;
  if (parent?.matches(".chart") === true) {
    return label("chart", svg.getAttribute("aria-label") ?? "");
  }
  if (parent?.matches(".tree") === true) {
    const list = parent.querySelector(".tree-list");
    return label("tree", list?.getAttribute("aria-label") ?? "");
  }
  return name(svg);
}

// Keep the first step of each problem. Each problem comes with its element.
// Two problems are the same problem when they have the element, the slide,
// the kind and the edge. Two elements with the same name stay two problems.
export function first<K>(found: readonly (readonly [K, Problem])[]): Problem[] {
  const keys = new Map<K, Set<string>>();
  const kept: Problem[] = [];
  for (const [element, problem] of found) {
    const key = [problem.slide, problem.kind, problem.edge].join("|");
    const known = keys.get(element) ?? new Set<string>();
    if (!known.has(key)) {
      known.add(key);
      keys.set(element, known);
      kept.push(problem);
    }
  }
  return kept;
}

// Show each step with `show`, and measure the slide of the step. `steps`
// gives the slide and the step of each index. The animations take no time
// during the check, and they take their own time again after it.
export function audit(
  steps: readonly { slide: number; step: number }[],
  show: (index: number) => void,
): Problem[] {
  const root = document.documentElement.style;
  root.setProperty("--dur", "0s");
  root.setProperty("--motion", "0");
  const problems: [Element, Problem][] = [];
  try {
    steps.forEach(({ slide, step }, index) => {
      show(index);
      const element = document.getElementById(`slide-${slide}`);
      if (element !== null) {
        problems.push(...measure(element, slide, step));
      }
    });
  } finally {
    root.removeProperty("--dur");
    root.removeProperty("--motion");
  }
  return first(problems);
}

// Write the report into the document, and each problem to the console. The
// report is an element `layout-check` with a link to the step of each problem.
// `data-layout` on the `body` holds `ok` or `problems`, so a test can read the
// result.
export function report(problems: readonly Problem[]): void {
  const size = `${window.innerWidth} × ${window.innerHeight}`;
  const panel = document.createElement("aside");
  panel.id = "layout-check";
  panel.setAttribute("aria-label", "Layout check");
  const heading = document.createElement("p");
  heading.textContent =
    problems.length === 0
      ? `Layout check at ${size}: no problems`
      : `Layout check at ${size}: ${problems.length} ${problems.length === 1 ? "problem" : "problems"}`;
  panel.append(heading);
  const list = document.createElement("ol");
  for (const problem of problems) {
    const item = document.createElement("li");
    const link = document.createElement("a");
    link.href = `#${problem.slide}.${problem.step}`;
    link.textContent = sentence(problem);
    item.append(link);
    list.append(item);
    console.warn(`Expresso layout check: ${sentence(problem)}`);
  }
  panel.append(list);
  const close = document.createElement("button");
  close.type = "button";
  close.textContent = "Close";
  close.addEventListener("click", () => panel.remove());
  panel.append(close);
  document.body.append(panel);
  document.body.dataset.layout = problems.length === 0 ? "ok" : "problems";
}
