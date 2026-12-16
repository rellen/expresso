defmodule Expresso.E2E.MirroredLayoutTest do
  use Expresso.E2E, async: false

  alias PlaywrightEx.Page

  # One slide with two columns. The text of the right column is far from the
  # center of the slide, where an error of the layout is large.
  defmodule Deck do
    use Expresso

    name "mirrored layout deck"

    slide "columns" do
      heading "Columns"

      columns do
        column do
          text_area(text: "Left")
        end

        column do
          text_area(text: "Right")
        end
      end
    end
  end

  @screen ".screen"
  @current ~s(.handout-page[data-speaker="current"])

  setup %{page: page, context: context, tmp_dir: tmp_dir} do
    audience = open(page, render(Deck, tmp_dir))
    speaker = popup(context, fn -> press(audience, "s") end)
    %{audience: audience, speaker: speaker}
  end

  defp resize(page, width, height) do
    response =
      PlaywrightEx.send(
        %{
          guid: page.guid,
          method: :set_viewport_size,
          params: %{viewportSize: %{width: width, height: height}}
        },
        timeout: 10_000
      )

    refute is_map_key(response, :error), "set_viewport_size failed: #{inspect(response)}"
    wait_for(page, "innerWidth === #{width} && innerHeight === #{height}")
    page
  end

  # The element that holds the text, the nearest one with a box of its own.
  @find """
  const find = (text) => {
    const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
    while (walker.nextNode()) {
      if (walker.currentNode.textContent.trim() === text) {
        return walker.currentNode.parentElement;
      }
    }
    return null;
  };
  """

  # The box of the element with the text as parts of the box of the slide:
  # left, top, right, bottom.
  defp parts(page, selector, text) do
    js(page, """
    (() => {
      const root = document.querySelector(#{JSON.encode!(selector)});
      #{@find}
      const box = root.getBoundingClientRect();
      const rect = find(#{JSON.encode!(text)}).getBoundingClientRect();
      return [
        (rect.left - box.left) / box.width,
        (rect.top - box.top) / box.height,
        (rect.right - box.left) / box.width,
        (rect.bottom - box.top) / box.height
      ];
    })()
    """)
  end

  # The center of the element with the text, in pixels of the window.
  defp center(page, selector, text) do
    js(page, """
    (() => {
      const root = document.querySelector(#{JSON.encode!(selector)});
      #{@find}
      const rect = find(#{JSON.encode!(text)}).getBoundingClientRect();
      return [rect.left + rect.width / 2, rect.top + rect.height / 2];
    })()
    """)
  end

  defp sized(audience, speaker) do
    resize(audience, 1920, 1080)
    resize(speaker, 1440, 900)
    wait_for(speaker, "document.querySelector('#{@current}') !== null")
  end

  test "the same part of the slide holds the same content in two windows of different sizes",
       %{audience: audience, speaker: speaker} do
    sized(audience, speaker)

    for text <- ["Left", "Right", "Columns"] do
      [left, top, right, bottom] = parts(audience, @screen, text)

      wait_for(
        speaker,
        """
        (() => {
          const root = document.querySelector(#{JSON.encode!(@current)});
          #{@find}
          const box = root.getBoundingClientRect();
          const rect = find(#{JSON.encode!(text)}).getBoundingClientRect();
          return Math.abs((rect.left - box.left) / box.width - #{left}) < 0.004;
        })()
        """
      )

      [speaker_left, speaker_top, speaker_right, speaker_bottom] =
        parts(speaker, @current, text)

      assert_in_delta speaker_left, left, 0.004
      assert_in_delta speaker_top, top, 0.004
      assert_in_delta speaker_right, right, 0.004
      assert_in_delta speaker_bottom, bottom, 0.004
    end
  end

  test "the dot of the laser lands on the same element in the other window",
       %{audience: audience, speaker: speaker} do
    sized(audience, speaker)
    speaker |> press("l")
    wait_for(audience, ~s|document.body.dataset.laser === "true"|)

    [x, y] = center(speaker, @current, "Right")
    {:ok, _result} = Page.mouse_move(speaker.guid, timeout: 10_000, x: x, y: y)
    wait_for(audience, ~s|getComputedStyle(document.getElementById("laser")).display !== "none"|)

    [dot_x, dot_y] =
      js(audience, """
      (() => {
        const rect = document.getElementById("laser").getBoundingClientRect();
        return [rect.left + rect.width / 2, rect.top + rect.height / 2];
      })()
      """)

    [target_x, target_y] = center(audience, @screen, "Right")
    assert_in_delta dot_x, target_x, 2
    assert_in_delta dot_y, target_y, 2
  end
end
