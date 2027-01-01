defmodule Expresso.LinkPreviewVerifier do
  @moduledoc """
  Makes sure that a deck with a `card` option has a `url` option

  `Expresso.VerifierTransformer` runs this check one time for each deck module
  at compile time, so an error stops the compile. The `card` option gives the
  picture of a link preview, and the tag `og:image` holds its absolute address.
  The address comes from the `url` option. `Expresso.LinkPreview` holds the
  rules of the options.
  """

  use Spark.Dsl.Verifier

  alias Expresso.{Dsl, LinkPreview}
  alias Spark.Dsl.Verifier

  @doc """
  Return an error for a deck with the `card` option and no `url` option
  """
  @impl Verifier
  @spec verify(map()) :: :ok | {:error, Spark.Error.DslError.t()}
  def verify(dsl_state) do
    card = Verifier.get_option(dsl_state, [:deck], :card)
    url = Verifier.get_option(dsl_state, [:deck], :url)

    if card != nil and url == nil do
      module = Verifier.get_persisted(dsl_state, :module)
      {:error, Dsl.error(module, [:deck, :card], LinkPreview.card_needs_url())}
    else
      :ok
    end
  end
end
