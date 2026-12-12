ExUnit.start()
Code.require_file("day_12.exs", __DIR__)

defmodule WorkshopTest do
  use ExUnit.Case

  test "Dijkstra improves previously discovered distances and skips unreachable nodes" do
    graph = %{
      a: [b: 10, c: 1],
      b: [d: 2],
      c: [b: 1],
      d: [],
      isolated: []
    }

    assert Workshop.dijkstra(graph, :a) == %{a: 0, b: 2, c: 1, d: 4}
  end

  test "example without recursive expansions" do
    {rec_maps, mun_maps} = Workshop.parse_input(Path.join(__DIR__, "sample.txt"))
    assert Workshop.solve(rec_maps, mun_maps, 0) == 40
  end

  test "example after eight recursive expansions" do
    {rec_maps, mun_maps} = Workshop.parse_input(Path.join(__DIR__, "sample.txt"))
    assert Workshop.solve(rec_maps, mun_maps, 8) == 19_472_200
  end
end
