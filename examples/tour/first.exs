defmodule First do
  use Expresso

  name "My first deck"

  slide "hits" do
    heading "Hits"

    text_area do
      text "One process that counts"
    end
  end
end
