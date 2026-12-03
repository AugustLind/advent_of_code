#include <fstream>
#include <iostream>
#include <string>
#include <vector>

int main() {
  std::ifstream file("input.txt");

  if (!file.is_open()) {
    std::cerr << "Error: Could not open the file.\n";
    return 1;
  }

  std::vector<std::string> grid;
  std::string line;

  while (std::getline(file, line)) {
    grid.push_back(line);
  }

  int count = 0;
  std::vector<std::pair<int, int>> hashtags_pos;

  for (int i = 0; i < grid.size(); i++) {
    std::string line = grid[i];

    for (int j = 0; j < line.length(); j++) {
      if (line[j] == '.') {
        continue;
      }
      hashtags_pos.push_back({i, j});
      for (int k = j + 1; k < line.length(); k++) {
        if (line[k] == '.' or i + k - j >= grid.size()) {
          continue;
        }
        if (grid[i + k - j][j] == '#' and grid[i + k - j][k] == '#') {
          count++;
        }
      }
    }
  }

  std::cout << count << std::endl;

  // part 2

  int count2 = 0;

  for (auto pos1 : hashtags_pos) {
    for (auto pos2 : hashtags_pos) {
      if (pos1 == pos2) {
        continue;
      }
      int x = pos2.first - pos1.first;
      int y = pos2.second - pos1.second;

      if (pos2.first - y < 0 or pos2.first - y >= grid.size() or
          pos2.second + x < 0 or pos2.second + x >= grid[0].length() or
          pos1.first - y < 0 or pos1.first - y >= grid.size() or
          pos1.second + x < 0 or pos1.second + x >= grid[0].length()) {
        continue;
      }

      if (grid[pos2.first - y][pos2.second + x] == '#' and
          grid[pos1.first - y][pos1.second + x] == '#') {
        count2++;
      }
    }
  }

  std::cout << count2 / 4;

  return 0;
}
