package main

import (
	"bufio"
	"fmt"
	"log"
	"os"
	"slices"
	"strings"
)

func main() {
	file, err := os.Open("input.txt")
	if err != nil {
		log.Fatal(err)
	}
	defer file.Close()
	
	scanner := bufio.NewScanner(file)
	
	graph := make(map[string][]string)
		
	for scanner.Scan() {

		parts := strings.Split(scanner.Text(), "-")
		
		val := parts[0]
		rest := strings.Split(parts[1], ",")
		
		for _, r := range rest {
			if !slices.Contains(graph[val], r) {
				graph[val] = append(graph[val], r)
			}
			if !slices.Contains(graph[r], val) {
				graph[r] = append(graph[r], val)
			}
		}
	}

	
	corners := []string{}

	for k, v := range graph {
		if len(v) == 2 {
			corners = append(corners, k)
		}
	}

	var corner1 = bfs(graph, corners[0])
	var corner2 = bfs(graph, corners[1])
	var corner3 = bfs(graph, corners[2])
	var corner4 = bfs(graph, corners[3])

	for k, v := range corner1 {
		if v == corner2[k] && v == corner3[k] && v == corner4[k] {
				fmt.Println("Center:", k)
		}
	}
	
	// part 2 

	var topleft = corner1
	
	var topright = corner2 
	var length = topleft[corners[1]]
	
	if topleft[corners[1]] > topleft[corners[2]] {
		topright = corner3
		length = topleft[corners[2]]
	}

	var light_1 = getPos("1", topleft, topright, length)

	var light_2 = getPos("2", topleft, topright, length)
	var light_3 = getPos("3", topleft, topright, length)
	var light_2026 = getPos("2026", topleft, topright, length)

	for i := 0; i < 8; i++ {
		l1 := getRotation(light_1, i)
		l2 := getRotation(light_2, i)
		l3 := getRotation(light_3, i)
		l2026 := getRotation(light_2026, i)

		change_x := 47 - l1[0]
		change_y := 30 - l1[1]
		
		if l2[0] + change_x == 29 && l2[1] + change_y == 59 && l3[0] + change_x == 56 && l3[1] + change_y == 35 {
			l2026[0] = l2026[0] + change_x
			l2026[1] = l2026[1] + change_y
			fmt.Println("Pos 7:", l2026)
			return
		}
	}	


	if err := scanner.Err(); err != nil {
		log.Fatal(err)
	}
}

func getRotation(p []int, i int) []int {
    x, y := p[0], p[1]
    switch i {
    case 0: return []int{x, y}
    case 1: return []int{-x, y}
    case 2: return []int{x, -y}
    case 3: return []int{-x, -y}
    case 4: return []int{y, x}
    case 5: return []int{-y, x}
    case 6: return []int{y, -x}
    default: return []int{-y, -x}
    }
}

func getPos(id string, topleft, topright map[string]int, length int) []int {
	y := (topleft[id] + topright[id] - length) / 2
	x := topleft[id] - y
	return []int{x, y}
}


func bfs(graph map[string][]string, start string) map[string]int {

	distance := make(map[string]int)
	visited := make(map[string]bool)
	queue := []string{start}
	
	visited[start] = true
	distance[start] = 0

	for len(queue) > 0 {
			
			curr := queue[0]
			queue = queue[1:]

			for _, neighbor := range graph[curr] {
				if !visited[neighbor] {
					visited[neighbor] = true
					queue = append(queue, neighbor)
					distance[neighbor] = distance[curr] + 1
			}
		
		}
	}

	return distance
}
