# `columns` element

The `columns` element puts its `column` elements side by side. A column holds elements, as a
text box does.

```elixir
slide "two sides" do
  columns do
    column do
      width "40%"

      list do
        item "A column of 40 percent"
        item "with a list"
      end
    end

    column do
      at from: 2

      text_area do
        text "A column that takes the rest, and shows at step 2."
      end
    end
  end
end
```

`Expresso.Builder` takes the same options, such as
`columns(elements: [column(width: "40%", elements: [...]), column(elements: [...])])`.

## Options of the columns

| Option | Value | Effect |
| --- | --- | --- |
| `align` | `:top`, `:center` or `:bottom` | The place of the elements in the height of each column. See [Place of the elements](#place-of-the-elements). |
| `class` | CSS class names | See [the class option](class-option.md). |
| `morph` | A string | A key of the morph. See [the morph option](morph-option.md). |

## Options of a column

| Option | Value | Effect |
| --- | --- | --- |
| `width` | A CSS width, such as `"30%"` or `"400px"` | The width of the column. The default is an equal part of the free space. |
| `align` | `:top`, `:center` or `:bottom` | The place of the elements of this column. It replaces the value of the columns. |
| `class` | CSS class names | See [the class option](class-option.md). |
| `morph` | A string | A key of the morph. See [the morph option](morph-option.md). |

The columns element and a column each take the overlay options, such as `at`, `effect`
and the `on` entity. See [the overlay options](overlay-options.md).

## Width of a column

| Columns | The result |
| --- | --- |
| No column has a `width` | Each column takes an equal part. |
| Some columns have a `width` | Those columns take their width, and the other columns share the rest. |
| Each column has a `width` | Each column takes its width. |

The document writes the custom properties `--column-width` and `--column-grow` on each
column with a `width` option, and the theme reads them. A column without the option gets
the defaults of the theme: it grows, and its base width is 0%.

## Place of the elements

Without the `align` option, each element has its default place in the height of the column:

| Element | Default place |
| --- | --- |
| `list`, `table`, `callout`, `audio`, and each `code` of a column with two or more | The top |
| `text_area`, `image`, `chart`, `tree`, `diagram`, `math`, `quotation`, `qr_code`, `video`, `embed`, `stat`, `icon`, `toc`, and a `code` with no other `code` in the column | The center of its part of the free space |

With the option, the elements of a column stay together at one place. This list and this code
start at the same height:

```elixir
slide "aligned" do
  columns do
    align :top

    column do
      code "elixir", text: "Hits.visit()"
    end

    column do
      list do
        item "A request comes in"
        item "Hits adds one"
      end
    end
  end
end
```

A `spacer` in the column still takes the free space. The option does not remove the space inside
an element, such as the space above the letters of a line or around a pie, a QR code and the
drawing of an SVG file. With `:bottom`, the elements can end at the edge of the window. The
custom property `--slide-padding` adds a space there, such as `0 1rem 0.5rem`.

## Children

[Elements and their places](placement.md) gives the elements that a column holds. A column
cannot hold a `columns` element or a text box.

A slide or a text box can hold a `columns` element.
