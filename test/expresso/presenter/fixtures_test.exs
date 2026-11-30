defmodule Expresso.Presenter.FixturesTest do
  use ExUnit.Case, async: true

  alias Expresso.Test.PresenterFixtures

  # `Expresso.Test.PresenterFixtures` tells what the file holds and why Git
  # holds it.
  test "the fixture file of the TypeScript tests agrees with the definition of the presenter" do
    text = PresenterFixtures.json()

    if System.get_env("EXPRESSO_FIXTURES") == "write" do
      File.write!(PresenterFixtures.path(), text)
    end

    assert File.read!(PresenterFixtures.path()) == text, """
    The fixture file #{PresenterFixtures.path()} is not current. Write it again:

        EXPRESSO_FIXTURES=write mix test test/expresso/presenter/fixtures_test.exs
    """
  end

  test "the fixtures hold decks with a step 0, and events that reach it" do
    fixtures = PresenterFixtures.json() |> JSON.decode!()

    assert Enum.any?(Map.keys(fixtures["decks"]), &String.contains?(&1, "0-"))

    events =
      for fixture <- fixtures["cases"],
          String.contains?(fixture["deck"], "0-"),
          do: fixture["events"]

    events = Enum.concat(events)
    assert Enum.any?(events, &match?(["hash", "#" <> _], &1))
    assert Enum.any?(events, &match?(["hash", <<"#", _, ".0">>], &1))
    assert Enum.any?(events, &match?(["message", _, 0, _], &1))
  end
end
