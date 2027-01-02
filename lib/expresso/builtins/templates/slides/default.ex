defmodule Expresso.Builtins.Templates.Slides.Default do
  @moduledoc """
  The default slide template

  It gives the heading, the subheading and the elements of a slide. The style
  sheet gives the margin and the alignment of the heading and of the
  subheading, so a rule of the `css` option of a deck can change them.
  """

  use Expresso.Template

  @doc """
  Make the body of a slide, with the heading, the subheading and the elements
  """
  # The author of the deck writes the subheading, as the text of a text area.
  # sobelow_skip ["XSS.Raw"]
  @impl Expresso.Template.Slide
  @spec render(map()) :: Phoenix.HTML.safe()
  def render(assigns) do
    temple do
      div class: "slide-body" do
        if heading = Map.get(@metadata, :heading) do
          div class: "slide-heading-container",
              data_morph_signature: Expresso.Morph.signature("heading", heading) do
            h1 do
              heading
            end
          end
        end

        if subheading = Map.get(@metadata, :subheading) do
          p class: "slide-subheading",
            data_morph_signature: Expresso.Morph.html_signature("subheading", subheading) do
            Phoenix.HTML.raw(subheading)
          end
        end

        div class: "slide-main" do
          c(&Expresso.Template.render_elements(&1), elements: @elements)
        end
      end
    end
  end
end
