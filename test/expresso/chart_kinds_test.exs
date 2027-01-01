defmodule Expresso.ChartKindsTest do
  use ExUnit.Case, async: true

  import Expresso.Element.Chart.Kinds

  alias Expresso.Builder
  alias Expresso.Element.Chart
  alias Expresso.Element.Chart.Kinds

  doctest Kinds

  # A value of each option of `Kinds.options/0` that is not its default.
  @values [
    levels: ["Division", "Team"],
    separator: " > ",
    shape: :circle,
    sort: true,
    value_range: {0, 100},
    totals: :complete,
    spans: true,
    direction: :horizontal,
    values: false,
    x_label: "Cost",
    y_label: "Load",
    x_range: {0, 100},
    y_range: {0, 100},
    symbol_label: "Region",
    color_label: "Team",
    size_label: "Users",
    opacity: 0.6,
    label: "service",
    x: "cost",
    y: "load",
    symbol: "region",
    color: "team",
    size: "users",
    trend: :linear,
    jitter: 0.02,
    color_scale: :diverging,
    color_mid: 5,
    x_scale: :log,
    y_scale: :log,
    labels: :all
  ]

  defp bars do
    Builder.chart(:bar,
      title: "Orders",
      categories: ["2023", "2024"],
      elements: [Builder.series("Orders", [120, 180])]
    )
  end

  test "each kind has one of the six families" do
    for kind <- Kinds.all() do
      assert Kinds.family(kind) in [:axis, :pie, :parts, :flows, :points, :waterfall],
             inspect(kind)
    end
  end

  test "the guards agree with the families" do
    for kind <- Kinds.all() do
      family = Kinds.family(kind)

      assert is_axis(kind) == (family == :axis), inspect(kind)
      assert is_part(kind) == (family == :parts), inspect(kind)
      assert is_flow(kind) == (family == :flows), inspect(kind)
      assert is_point(kind) == (family == :points), inspect(kind)
      assert is_waterfall(kind) == (family == :waterfall), inspect(kind)
      assert is_single(kind) == family in [:pie, :parts], inspect(kind)
      assert is_path(kind) == family in [:parts, :flows], inspect(kind)
    end

    assert Enum.filter(Kinds.all(), &is_round/1) == [:pie, :sunburst]
    assert Enum.filter(Kinds.all(), &is_titled/1) == [:alluvial, :parallel_sets]

    refute is_axis(:funnel) or is_part(:funnel) or is_flow(:funnel) or is_point(:funnel) or
             is_single(:funnel) or is_waterfall(:funnel)
  end

  test "the DSL takes each kind of the table, and no other kind" do
    [section] = Expresso.Extension.sections()
    [%Spark.Dsl.Entity{} = slide] = section.entities
    [chart] = for entity <- slide.entities[:elements], entity.name == :chart, do: entity

    assert chart.schema[:kind][:type] == {:in, Kinds.all()}

    assert_raise ArgumentError, ~r/:kind option/, fn ->
      Builder.chart(:funnel, title: "Orders", categories: ["a"])
    end
  end

  # The check of a chart with `src` runs before the read of the file, so each
  # kind takes the same chart.
  test "each kind takes its options of the table, and refuses the others" do
    for {options, kinds, reason} <- Kinds.options(), option <- options, kind <- Kinds.all() do
      chart = fn ->
        Builder.chart(kind, [title: "T", src: "a.csv"] ++ [{option, @values[option]}])
      end

      if kind in kinds do
        assert %Chart{} = chart.()
      else
        message =
          "chart: the #{option} option #{reason}, so a #{kind} chart takes no #{option} option"

        assert_raise ArgumentError, message, chart
      end
    end
  end

  test "only a scatter plot and a bubble chart refuse an empty levels option" do
    for kind <- Kinds.all() do
      chart = fn -> Builder.chart(kind, title: "T", src: "a.csv", levels: []) end

      if is_point(kind),
        do: assert_raise(ArgumentError, ~r/takes no levels option/, chart),
        else: assert(%Chart{} = chart.())
    end
  end

  test "a kind without a clause raises, and the chart does not draw it as an axis chart" do
    assigns = bars() |> Chart.get_assigns() |> Map.put(:kind, :funnel)

    assert_raise FunctionClauseError, fn -> Chart.render(assigns) end
  end
end
