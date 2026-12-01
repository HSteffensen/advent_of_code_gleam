import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleamy/priority_queue.{type Queue}

fn a_star_search_cost_loop(
  queue: Queue(#(pos_t, Int)),
  visited: Dict(pos_t, Int),
  is_target: fn(pos_t) -> Bool,
  get_neighbors_and_costs: fn(pos_t) -> List(#(pos_t, Int)),
) -> Result(Int, Nil) {
  use #(#(pos, cost), queue) <- result.try(queue |> priority_queue.pop)
  use <- bool.guard(is_target(pos), Ok(cost))
  let have_visited_cheaper = case visited |> dict.get(pos) {
    Ok(c) if c <= cost -> True
    _ -> False
  }
  use <- bool.lazy_guard(have_visited_cheaper, fn() {
    a_star_search_cost_loop(queue, visited, is_target, get_neighbors_and_costs)
  })
  let visited = visited |> dict.insert(pos, cost)
  let queue =
    pos |> get_neighbors_and_costs |> list.fold(queue, priority_queue.push)
  a_star_search_cost_loop(queue, visited, is_target, get_neighbors_and_costs)
}

pub fn a_star_search_cost(
  start: pos_t,
  is_target: fn(pos_t) -> Bool,
  target_heuristic: fn(pos_t) -> Int,
  get_neighbors_and_costs: fn(pos_t) -> List(#(pos_t, Int)),
) -> Result(Int, Nil) {
  a_star_search_cost_loop(
    priority_queue.from_list([#(start, 0)], fn(a, b) {
      let #(a_pos, a_cost) = a
      let #(b_pos, b_cost) = b
      { a_cost + target_heuristic(a_pos) }
      |> int.compare(b_cost + target_heuristic(b_pos))
    }),
    dict.new(),
    is_target,
    get_neighbors_and_costs,
  )
}

fn a_star_search_path_loop(
  queue: Queue(#(pos_t, Int, List(pos_t))),
  visited: Dict(pos_t, Int),
  is_target: fn(pos_t) -> Bool,
  get_neighbors_and_costs: fn(pos_t) -> List(#(pos_t, Int)),
) -> Result(List(pos_t), Nil) {
  use #(#(pos, cost, path), queue) <- result.try(queue |> priority_queue.pop)
  use <- bool.guard(is_target(pos), Ok(path |> list.reverse))
  let have_visited_cheaper = case visited |> dict.get(pos) {
    Ok(c) if c <= cost -> True
    _ -> False
  }
  use <- bool.lazy_guard(have_visited_cheaper, fn() {
    a_star_search_path_loop(queue, visited, is_target, get_neighbors_and_costs)
  })
  let visited = visited |> dict.insert(pos, cost)
  let path = [pos, ..path]
  let queue =
    pos
    |> get_neighbors_and_costs
    |> list.fold(queue, fn(queue, neighbor_and_cost) {
      let #(neighbor, cost) = neighbor_and_cost
      queue |> priority_queue.push(#(neighbor, cost, path))
    })
  a_star_search_path_loop(queue, visited, is_target, get_neighbors_and_costs)
}

pub fn a_star_search_path(
  start: pos_t,
  is_target: fn(pos_t) -> Bool,
  target_heuristic: fn(pos_t) -> Int,
  get_neighbors_and_costs: fn(pos_t) -> List(#(pos_t, Int)),
) -> Result(List(pos_t), Nil) {
  a_star_search_path_loop(
    priority_queue.from_list([#(start, 0, [])], fn(a, b) {
      let #(a_pos, a_cost, _) = a
      let #(b_pos, b_cost, _) = b
      { a_cost + target_heuristic(a_pos) }
      |> int.compare(b_cost + target_heuristic(b_pos))
    }),
    dict.new(),
    is_target,
    get_neighbors_and_costs,
  )
}
