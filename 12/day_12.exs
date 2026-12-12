defmodule Workshop do
  def parse_input(filename) do
    filename
    |> File.read!()
    |> String.trim()
    |> String.split(~r/\R\R+/)
    |> Enum.chunk_every(3)
    |> Enum.reduce({%{}, %{}}, fn [header, rec_block, mun_block], {rec_acc, mun_acc} ->
      [_, room_name, _] = String.split(header, "\"")

      rec_grid = rec_block |> String.split(~r/\R/) |> to_grid_map()
      mun_grid = mun_block |> String.split(~r/\R/) |> to_grid_map()

      {Map.put(rec_acc, room_name, rec_grid), Map.put(mun_acc, room_name, mun_grid)}
    end)
  end

  defp to_grid_map(lines) do
    for {line, r} <- Enum.with_index(lines),
        {char, c} <- Enum.with_index(String.graphemes(line)),
        into: %{} do
      {{r, c}, char}
    end
  end

  def bfs(grid, start) do
    Stream.iterate({[{start, 0}], MapSet.new([start])}, fn {[{pos, dist} | rest], visited} ->
      {r, c} = pos

      neighbors =
        [{r - 1, c}, {r + 1, c}, {r, c - 1}, {r, c + 1}]
        |> Enum.filter(&(Map.get(grid, &1) == "."))
        |> Enum.reject(&MapSet.member?(visited, &1))

      next_items = Enum.map(neighbors, &{&1, dist + 1})
      {rest ++ next_items, Enum.into(neighbors, visited)}
    end)
    |> Stream.take_while(fn {queue, _} -> queue != [] end)
    |> Enum.into(%{}, fn {[head | _], _} -> head end)
  end

  def dijkstra(graph, start) do
    pq = :gb_sets.singleton({0, start})
    do_dijkstra(pq, %{start => 0}, graph)
  end

  defp do_dijkstra(pq, dists, graph) do
    if :gb_sets.is_empty(pq) do
      dists
    else
      {{cost, state}, pq} = :gb_sets.take_smallest(pq)

      if cost > Map.fetch!(dists, state) do
        do_dijkstra(pq, dists, graph)
      else
        {next_pq, next_dists} =
          Enum.reduce(Map.fetch!(graph, state), {pq, dists}, fn {next_state, move_cost},
                                                                {q_acc, d_acc} ->
            new_cost = cost + move_cost

            if new_cost < Map.get(d_acc, next_state, :infinity) do
              {:gb_sets.add({new_cost, next_state}, q_acc), Map.put(d_acc, next_state, new_cost)}
            else
              {q_acc, d_acc}
            end
          end)

        do_dijkstra(next_pq, next_dists, graph)
      end
    end
  end

  defp doors(grid) do
    max_idx = grid |> Map.keys() |> Enum.map(&elem(&1, 0)) |> Enum.max()
    mid = div(max_idx, 2)
    %{N: {0, mid}, S: {max_idx, mid}, W: {mid, 0}, E: {mid, max_idx}}
  end

  def level_0_distances(grid) do
    room_doors = doors(grid)
    expected = MapSet.new(Map.values(room_doors))
    {max_idx, _} = room_doors[:S]

    actual =
      for {{r, c} = pos, "."} <- grid,
          r == 0 or c == 0 or r == max_idx or c == max_idx,
          into: MapSet.new() do
        pos
      end

    if actual != expected, do: raise("Rommet må ha én midtstilt dør på hver side")

    for {d1, pos1} <- room_doors,
        dists = bfs(grid, pos1),
        {d2, pos2} <- room_doors,
        Map.has_key?(dists, pos2),
        into: %{} do
      {{d1, d2}, dists[pos2]}
    end
  end

  defp door_distances(graph, room_doors) do
    for {d1, pos1} <- room_doors,
        distances = dijkstra(graph, pos1),
        {d2, pos2} <- room_doors,
        Map.has_key?(distances, pos2),
        into: %{} do
      {{d1, d2}, distances[pos2]}
    end
  end

  defp room_graph(grid, previous) do
    directions = %{N: {-1, 0, :S}, S: {1, 0, :N}, W: {0, -1, :E}, E: {0, 1, :W}}

    for {{r, c} = pos, room} <- grid,
        {side, {dr, dc, opposite}} <- directions,
        into: %{} do
      internal =
        for {{from, to}, distance} <- Map.fetch!(previous, room), from == side do
          {{pos, to}, distance}
        end

      neighbor = {r + dr, c + dc}

      edges =
        if Map.has_key?(grid, neighbor) do
          [{{neighbor, opposite}, 1} | internal]
        else
          internal
        end

      {{pos, side}, edges}
    end
  end

  defp check_boundary(graph, boundary, central) do
    check_boundary(graph, Map.keys(graph), MapSet.new(), boundary, central)
  end

  defp check_boundary(_graph, [], _visited, _boundary, _central), do: :ok

  defp check_boundary(graph, [pos | rest], visited, boundary, central) do
    if MapSet.member?(visited, pos) do
      check_boundary(graph, rest, visited, boundary, central)
    else
      {component, next_visited} = connected(graph, [pos], MapSet.new(), visited)
      exits = MapSet.intersection(component, boundary)

      if MapSet.size(exits) > 1 and not MapSet.subset?(exits, central) do
        raise "Et utvidet rom har forbindelser via andre dører enn de midtstilte"
      end

      check_boundary(graph, rest, next_visited, boundary, central)
    end
  end

  defp connected(_graph, [], component, visited), do: {component, visited}

  defp connected(graph, [pos | rest], component, visited) do
    if MapSet.member?(visited, pos) do
      connected(graph, rest, component, visited)
    else
      neighbors = Enum.map(Map.fetch!(graph, pos), fn {neighbor, _} -> neighbor end)
      connected(graph, neighbors ++ rest, MapSet.put(component, pos), MapSet.put(visited, pos))
    end
  end

  def next_level(rec_maps, prev_dists) do
    Map.new(rec_maps, fn {room, grid} ->
      graph = room_graph(grid, prev_dists)
      room_doors = Map.new(doors(grid), fn {side, pos} -> {side, {pos, side}} end)
      {last, _} = doors(grid)[:S]

      boundary =
        for {r, c} = pos <- Map.keys(grid),
            {side, outside} <- [N: r == 0, S: r == last, W: c == 0, E: c == last],
            outside,
            into: MapSet.new() do
          {pos, side}
        end

      check_boundary(graph, boundary, MapSet.new(Map.values(room_doors)))
      {room, door_distances(graph, room_doors)}
    end)
  end

  def solve(rec_maps, mun_maps, expansions) when expansions >= 0 do
    level_0 =
      Map.new(mun_maps, fn {room, grid} ->
        {room, level_0_distances(grid)}
      end)

    level_8 =
      Enum.reduce(0..expansions, level_0, fn _step, acc_dists ->
        next_level(rec_maps, acc_dists)
      end)

    Map.fetch!(level_8["T"], {:W, :E})
  end
end

{rec_maps, mun_maps} = Workshop.parse_input("input.txt")
IO.puts("Svar på Del 1 (8 utvidelser): #{Workshop.solve(rec_maps, mun_maps, 8)}")
