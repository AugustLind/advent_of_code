lines <- readLines("input.txt", warn = FALSE)

group_id <- cumsum(lines == "")
blocks <- split(lines[lines != ""], group_id[lines != ""])

mazes <- unname(lapply(blocks, function(block) {
  do.call(rbind, strsplit(block, ""))
}))

sapply(mazes, dim)

comb_matrix <- function(grid) {
  robots <- robot_pos(grid)
  shelters <- shelters_pos(grid)

  lr <- length(robots)
  ls <- length(shelters)

  distances <- matrix(NA_integer_, nrow = lr, ncol = ls)

  for (i in seq_len(lr)) {
    bfs <- bfs_grid(grid, robots[[i]])
    for (j in seq_len(ls)) {
      pos <- shelters[[j]]
      distances[i, j] <- bfs$distance[pos[1], pos[2]]
    }
  }
  return(distances)
}


robot_pos <- function(grid) {
  nr <- nrow(grid)
  nc <- ncol(grid)

  robot <- list()

  for (i in 1:nr) {
    for (j in 1:nc) {
      if (grid[i, j] == "@") {
        robot[[length(robot) + 1]] <- c(i, j)
      }
    }
  }
  return(robot)
}

shelters_pos <- function(grid) {
  nr <- nrow(grid)
  nc <- ncol(grid)

  shelters <- list()

  for (i in 1:nr) {
    for (j in 1:nc) {
      if (grid[i, j] == "S") {
        shelters[[length(shelters) + 1]] <- c(i, j)
      }
    }
  }
  return(shelters)
}

bfs_grid <- function(grid, start) {
  nr <- nrow(grid)
  nc <- ncol(grid)

  visited <- matrix(FALSE, nrow = nr, ncol = nc)
  distance <- matrix(NA_integer_, nrow = nr, ncol = nc)

  dr <- c(-1, 1, 0, 0)
  dc <- c(0, 0, -1, 1)

  r0 <- start[1]
  c0 <- start[2]
  visited[r0, c0] <- TRUE
  distance[r0, c0] <- 0L

  queue <- list(c(r0, c0))
  traversal_order <- list()

  while (length(queue) > 0) {
    curr <- queue[[1]]
    queue <- queue[-1]

    r <- curr[1]
    c <- curr[2]
    traversal_order[[length(traversal_order) + 1]] <- c(r, c)

    for (i in 1:4) {
      nr_next <- r + dr[i]
      nc_next <- c + dc[i]

      if (nr_next >= 1 && nr_next <= nr && nc_next >= 1 && nc_next <= nc) {
        if (!visited[nr_next, nc_next] && grid[nr_next, nc_next] != "#") {
          visited[nr_next, nc_next] <- TRUE
          distance[nr_next, nc_next] <- distance[r, c] + 1L
          queue[[length(queue) + 1]] <- c(nr_next, nc_next)
        }
      }
    }
  }

  list(
    distance = distance,
    visited = visited,
    order = traversal_order
  )
}

robot_state_key <- function(robots) {
  paste(sapply(robots, paste, collapse = ","), collapse = "|")
}

remaining_instructions <- function(robots, robot_distances) {
  remaining <- 0L
  for (k in seq_along(robots)) {
    pos <- robots[[k]]
    remaining <- max(remaining, robot_distances[[k]][pos[1], pos[2]])
  }
  return(remaining)
}

lower_priority <- function(first, second) {
  first$priority < second$priority ||
    (first$priority == second$priority && first$steps > second$steps)
}

queue_add <- function(queue, state) {
  queue$size <- queue$size + 1L
  index <- queue$size
  while (index > 1L) {
    parent <- index %/% 2L
    if (!lower_priority(state, queue$states[[as.character(parent)]])) {
      break
    }
    queue$states[[as.character(index)]] <- queue$states[[as.character(parent)]]
    index <- parent
  }
  queue$states[[as.character(index)]] <- state
}

queue_remove <- function(queue) {
  curr <- queue$states[[as.character(1)]]
  last <- queue$states[[as.character(queue$size)]]
  queue$states[[as.character(queue$size)]] <- NULL
  queue$size <- queue$size - 1L
  index <- 1L
  while (2L * index <= queue$size) {
    child <- 2L * index
    if (child < queue$size &&
      lower_priority(queue$states[[as.character(child + 1L)]], queue$states[[as.character(child)]])) {
      child <- child + 1L
    }
    if (!lower_priority(queue$states[[as.character(child)]], last)) {
      break
    }
    queue$states[[as.character(index)]] <- queue$states[[as.character(child)]]
    index <- child
  }
  if (queue$size > 0L) {
    queue$states[[as.character(index)]] <- last
  }
  return(curr)
}

bfs_all_robots <- function(grid, start) {
  nr <- nrow(grid)
  nc <- ncol(grid)
  ns <- length(start)

  dr <- c(-1, 1, 0, 0)
  dc <- c(0, 0, -1, 1)

  shelters <- shelters_pos(grid)
  shelter_distances <- lapply(shelters, function(pos) {
    bfs_grid(grid, pos)$distance
  })
  robot_distances <- list()
  for (k in 1:ns) {
    pos <- start[[k]]
    reachable <- which(sapply(shelter_distances, function(distance) {
      !is.na(distance[pos[1], pos[2]])
    }))
    stopifnot(length(reachable) == 1L)
    robot_distances[[k]] <- shelter_distances[[reachable]]
  }

  queue <- new.env(parent = emptyenv())
  queue$states <- new.env(hash = TRUE, parent = emptyenv())
  queue$size <- 0L

  visited <- new.env(hash = TRUE, parent = emptyenv())
  visited[[robot_state_key(start)]] <- 0L
  queue_add(queue, list(
    robots = start,
    steps = 0L,
    priority = remaining_instructions(start, robot_distances)
  ))

  while (queue$size > 0L) {
    curr <- queue_remove(queue)

    robots <- curr$robots
    steps <- curr$steps
    if (steps > visited[[robot_state_key(robots)]]) {
      next
    }

    all_in_shelter <- TRUE
    for (k in 1:ns) {
      pos <- robots[[k]]
      if (grid[pos[1], pos[2]] != "S") {
        all_in_shelter <- FALSE
        break
      }
    }
    if (all_in_shelter) {
      return(steps)
    }

    for (i in 1:4) {
      next_robots <- list()

      for (k in 1:ns) {
        pos <- robots[[k]]
        nr_next <- pos[1] + dr[i]
        nc_next <- pos[2] + dc[i]

        if (nr_next >= 1 && nr_next <= nr && nc_next >= 1 && nc_next <= nc &&
          grid[nr_next, nc_next] != "#") {
          next_robots[[k]] <- c(nr_next, nc_next)
        } else {
          next_robots[[k]] <- pos
        }
      }

      key <- robot_state_key(next_robots)

      if (!exists(key, envir = visited, inherits = FALSE) ||
        steps + 1L < visited[[key]]) {
        visited[[key]] <- steps + 1L
        queue_add(queue, list(
          robots = next_robots,
          steps = steps + 1L,
          priority = steps + 1L + remaining_instructions(next_robots, robot_distances)
        ))
      }
    }
  }

  return(NA_integer_)
}


min_assignment_sum <- function(mat) {
  n <- nrow(mat)
  used_cols <- rep(FALSE, ncol(mat))
  best_sum <- Inf

  search <- function(row, current_sum) {
    if (current_sum >= best_sum) {
      return()
    }

    if (row > n) {
      best_sum <<- current_sum
      return()
    }

    for (col in 1:ncol(mat)) {
      if (!used_cols[col] && !is.na(mat[row, col])) {
        used_cols[col] <<- TRUE
        search(row + 1, current_sum + mat[row, col])
        used_cols[col] <<- FALSE
      }
    }
  }

  search(1, 0)
  return(best_sum)
}

all_distances <- lapply(mazes, comb_matrix)

lowest_total <- 1

for (i in 1:length(all_distances)) {
  maze_min <- min_assignment_sum(all_distances[[i]])
  lowest_total <- lowest_total * maze_min
}

print(paste("Overall lowest sum:", lowest_total))

part2_total <- 1

for (i in 1:length(mazes)) {
  starts <- robot_pos(mazes[[i]])
  steps <- bfs_all_robots(mazes[[i]], starts)
  part2_total <- part2_total * steps
}

print(paste("Part 2 total:", part2_total))
