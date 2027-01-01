# `video` element

The `video` element plays a WebM or an MP4 file in a slide. The document holds the file
one time, and the presenter plays it only in the present view.

```elixir
slide "demo" do
  video "demo/demo.webm" do
    title "The counter restarts"
    poster "demo/demo.png"
    width "60%"
  end
end
```

`Expresso.Builder` takes the same options, such as
`video("demo/demo.webm", title: "The counter restarts", poster: "demo/demo.png")`.

## Options

| Option | Value | Effect |
| --- | --- | --- |
| The first argument | The path of a `.webm` or a `.mp4` file, relative to [the root option](root-option.md) of the deck, or to the working directory of the command | The video. Required. |
| `title` | A string | The name of the video for a screen reader, and the text of the poster. Required. |
| `poster` | The path of an image | The image that shows on paper, in the handout view, in the speaker view, in the overview, in the menu and while the video loads. Required. |
| `captions` | The path of a `.vtt` file, relative to [the root option](root-option.md) of the deck | The captions of the video, in the WebVTT format. The browser shows them on the video. See "Captions". |
| `width` | A width, such as `900px` or `60%` | The largest width of the video. The default is `80%`. The video is narrower when the slide does not have the height for this width, as an embed is. |
| `aspect` | A ratio, such as `"4/3"` | The ratio of the width to the height. The default is `"16/9"`. |
| `loop` | `true` or `false` | Play the video again from the start at its end. The default is `true`. |
| `controls` | `true` or `false` | Show the controls of the browser, so the presenter can turn the sound on. The default is `false`. See "Controls in forced colors". |
| `external` | `true` or `false` | Keep the file next to the document, in place of a data URI in the document. The default is [the external option](external-option.md) of the deck, or `false`. See "A file next to the document". |
| `at`, `on`, `effect`, `speed`, `easing` | See [the overlay options](overlay-options.md) | The steps of the video, as for each other element. |
| `class` | CSS class names | See [the class option](class-option.md). |
| `morph` | A string | A key of the morph. See [the morph option](morph-option.md). |

The box of a video is the box of an embed. A deck can set `--embed-width` and
`--embed-aspect` in a rule of its CSS.

## When the video plays

| Place | Result |
| --- | --- |
| The present view, while the slide and the step of the video show | The video plays, with no sound. |
| A black screen, the menu or the overview | The video pauses, and it goes on from the same time after. |
| A move to another slide, and a move back | The video pauses, and it starts again from the start. |
| A later step on the same slide | A video that ended, or that the presenter paused with the controls, stays paused. |
| The speaker view, the handout view, the overview, the menu and paper | The poster shows. |

A browser starts a video with sound only after a click. Therefore the video has no sound,
and `controls true` lets the presenter turn the sound on.

## Controls

With `controls true`, a click on the video goes to the controls, and not to the presenter.
The next key goes to the presenter or to the controls, as for a sound. See
[Controls of the audio element](audio-element.md#controls).

After a click on the button for full screen, each key goes to the presenter: `j` shows the
next step in full screen, and `f` or `Esc` ends the full screen.

These keys of the present view and of the speaker view control a video without controls:

| Key | Result |
| --- | --- |
| `j`, `→`, `↓`, `Page Down`, `Space` to the slide or to the step of the video | The video plays from the start. |
| `b` or `w` | The video pauses behind the black screen or the white screen. The next key or click shows the slide again, and the video goes on from the same time. |
| `o` or `m` | The video pauses behind the overview or the menu. When the overview or the menu closes with no move, the video goes on from the same time. |
| A key that goes to another slide | The video pauses. A move back starts it again from the start. |

A video without controls has no sound. A click on the video goes to the next step. The
captions show, and the presenter cannot turn them off.

## Controls in forced colors

In forced colors, such as the high contrast mode of Windows, Chromium does not show the
controls of a video. See
[A video in forced colors](accessibility.md#a-video-in-forced-colors).

## Document

The renderer writes each file one time, as a data URI, into the element `expresso-videos`. The
element comes after the presenter script, so the deck answers a key before the browser received
the file. For a video with `external true`, it writes the address of the file's copy. Two video
elements with the same file share it. Each copy of the slide holds only a `video` element with
`data-video`, the number of the file, and the poster under it. The presenter gives the `video`
element of the present view its source the first time that it plays.

## A file next to the document

With `external true`, the document does not hold the video file. The element
`expresso-videos` holds the relative address of the copy, such as
`talk_files/run-3f2a1c9e.webm`.

- The browser asks for the file only when the video plays first, so the first slide does
  not wait for it. The browser can go to a time of the video before the whole file
  arrives.
- The poster and the captions stay in the document, as data URIs.

[The external option](external-option.md) gives the directory of the copies and their
rules.

## Captions

The `captions` option gives a WebVTT file. The renderer writes it into the `video` element as a
`track` with `kind="captions"`, the label "Captions" and the attribute `default`. Therefore the
browser shows the captions from the start. The track holds the file as a data URI, because the
document is one file. With `controls true`, the controls of the browser can turn the captions
off.

```text
WEBVTT

00:00:00.000 --> 00:00:01.000
A test pattern moves to the right.
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/rellen/expresso/media/video-captions-dark.png">
  <img alt="A video with a line of captions at its bottom" src="https://raw.githubusercontent.com/rellen/expresso/media/video-captions.png">
</picture>

## Errors

The compiler gives an error for:

- a first argument that is not the path of a `.webm` or a `.mp4` file,
- a video with no `title` or no `poster`,
- a `captions` option that is not the path of a `.vtt` file.

The renderer raises an `ArgumentError` for a captions file that it cannot read.

The renderer raises an `ArgumentError` for a video file or a poster that it cannot read.

The renderer raises an `ArgumentError` for a video with `external true` when the output is
the standard output. See [the error of the external option](external-option.md#error).

For the steps, see [Show a video](../how-to/show-a-video.md). For the settings of a web
host, see [Put a deck on a web host](../how-to/put-a-deck-on-a-web-host.md).
