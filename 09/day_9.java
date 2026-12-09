import java.awt.Choice;
import java.io.File;
import java.io.FileNotFoundException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Scanner;

public class day_9 {
  public static void main(String[] args) {
    File myObj = new File("input.txt");
    List<char[]> rows = new ArrayList<>();

    try (Scanner myReader = new Scanner(myObj)) {
      while (myReader.hasNextLine()) {
        String data = myReader.nextLine();
        if (data.isEmpty())
          continue;
        String paddedLine = "#" + data + "#";
        rows.add(paddedLine.toCharArray());
      }
    } catch (FileNotFoundException e) {
      System.out.println("An error occurred.");
      e.printStackTrace();
    }

    if (!rows.isEmpty()) {
      int width = rows.get(0).length;
      char[] borderRow = new char[width];
      Arrays.fill(borderRow, '#');

      rows.add(0, borderRow);
      rows.add(borderRow.clone());
    }

    char[][] originalMatrix = rows.toArray(new char[0][]);

    char[][] part1Board = copy_matrix(originalMatrix);
    System.out.println("Part 1: " + solve_part1(part1Board));

    char[][] part2Board = copy_matrix(originalMatrix);
    part2Board = solve_part2(part2Board);
    System.out.println("Part 2: " + calculate_cost(part2Board));
  }

  public static long solve_part1(char[][] matrix) {
    int changes = 1;

    while (changes != 0) {
      changes = 0;
      for (int i = 1; i < matrix.length - 1; i++) {
        for (int j = 1; j < matrix[0].length - 1; j++) {
          if (matrix[i][j] == '.') {
            char val = check_value(j, i, matrix, null, 0);
            if (val != '.') {
              changes += 1;
              matrix[i][j] = val;
            }
          }
        }
      }
    }

    return calculate_cost(matrix);
  }

  // part 2

  public static char[][] solve_part2(char[][] matrix) {
    int remainingDots = 0;
    int[][] group = new int[matrix.length][matrix[0].length];
    int nextId = 0;

    for (int i = 0; i < matrix.length; i++) {
      for (int j = 0; j < matrix[0].length; j++) {
        group[i][j] = nextId;
        nextId += 1;
        if (matrix[i][j] == '.') {
          remainingDots += 1;
        }
      }
    }

    update_groups(matrix, group);

    int changes = 1;
    while (changes != 0) {
      changes = 0;
      for (int i = 1; i < matrix.length - 1; i++) {
        for (int j = 1; j < matrix[0].length - 1; j++) {

          if (matrix[i][j] == '.') {
            char val = check_value(j, i, matrix, group, remainingDots);
            if (val != '.' &&
                !can_place(j, i, val, matrix, group, remainingDots)) {
              return null;
            }

            if (val != '.') {
              changes += 1;
              matrix[i][j] = val;
              remainingDots -= 1;
              update_group(j, i, matrix, group);
            }
          }
        }
      }
    }

    int bestX = -1;
    int bestY = -1;
    int numChoices = 1000;

    char[] pieces = {'|', '-', 'F', '7', 'L', 'J'};
    for (int i = 1; i < matrix.length - 1; i++) {
      for (int j = 1; j < matrix[0].length - 1; j++) {
        if (matrix[i][j] == '.') {
          int choices = 0;
          for (char piece : pieces) {
            if (can_place(j, i, piece, matrix, group, remainingDots)) {
              choices += 1;
            }
          }
          if (choices < numChoices) {
            numChoices = choices;
            bestX = j;
            bestY = i;
          }
        }
      }
    }

    if (bestY != -1) {
      for (char p : pieces) {
        if (can_place(bestX, bestY, p, matrix, group, remainingDots)) {
          char[][] next = copy_matrix(matrix);
          next[bestY][bestX] = p;
          char[][] res = solve_part2(next);
          if (res != null) {
            return res;
          }
        }
      }
      return null;
    }

    int circuit = -1;
    for (int i = 1; i < matrix.length - 1; i++) {
      for (int j = 1; j < matrix[0].length - 1; j++) {
        if (matrix[i][j] == '#')
          continue;

        if (circuit == -1)
          circuit = find_group(group, i, j);
        else if (find_group(group, i, j) != circuit)
          return null;
      }
    }

    return matrix;
  }

  public static boolean can_place(int x, int y, char p, char[][] matrix,
                                  int[][] group, int remainingDots) {
    char up = matrix[y - 1][x];
    char down = matrix[y + 1][x];
    char left = matrix[y][x - 1];
    char right = matrix[y][x + 1];

    int needUp = 0;
    if (p == '|' || p == 'L' || p == 'J')
      needUp = 1;

    int needDown = 0;
    if (p == '|' || p == 'F' || p == '7')
      needDown = 1;

    int needLeft = 0;
    if (p == '-' || p == '7' || p == 'J')
      needLeft = 1;

    int needRight = 0;
    if (p == '-' || p == 'F' || p == 'L')
      needRight = 1;

    // 1. Check if neighbors match p's connections
    if (up != '.') {
      int upPointsDown = 0;
      if (up == '|' || up == 'F' || up == '7')
        upPointsDown = 1;
      if (needUp != upPointsDown)
        return false;
    }

    if (down != '.') {
      int downPointsUp = 0;
      if (down == '|' || down == 'L' || down == 'J')
        downPointsUp = 1;
      if (needDown != downPointsUp)
        return false;
    }

    if (left != '.') {
      int leftPointsRight = 0;
      if (left == '-' || left == 'F' || left == 'L')
        leftPointsRight = 1;
      if (needLeft != leftPointsRight)
        return false;
    }

    if (right != '.') {
      int rightPointsLeft = 0;
      if (right == '-' || right == '7' || right == 'J')
        rightPointsLeft = 1;
      if (needRight != rightPointsLeft)
        return false;
    }

    if (remainingDots > 1) {
      int group1 = -1;
      int group2 = -1;

      if (needUp == 1) {
        group1 = find_group(group, y - 1, x);
      }
      if (needDown == 1) {
        if (group1 == -1)
          group1 = find_group(group, y + 1, x);
        else
          group2 = find_group(group, y + 1, x);
      }
      if (needLeft == 1) {
        if (group1 == -1)
          group1 = find_group(group, y, x - 1);
        else
          group2 = find_group(group, y, x - 1);
      }
      if (needRight == 1) {
        if (group1 == -1)
          group1 = find_group(group, y, x + 1);
        else
          group2 = find_group(group, y, x + 1);
      }

      if (group1 == group2) {
        return false;
      }
    }

    return true;
  }

  public static char check_value(int x, int y, char[][] matrix, int[][] group,
                                 int remainingDots) {
    char up = matrix[y - 1][x];
    char down = matrix[y + 1][x];
    char left = matrix[y][x - 1];
    char right = matrix[y][x + 1];

    int mustUp = 0;
    if (up == '|' || up == 'F' || up == '7') {
      mustUp = 1;
    }

    int mustDown = 0;
    if (down == '|' || down == 'L' || down == 'J') {
      mustDown = 1;
    }

    int mustLeft = 0;
    if (left == '-' || left == 'F' || left == 'L') {
      mustLeft = 1;
    }

    int mustRight = 0;
    if (right == '-' || right == '7' || right == 'J') {
      mustRight = 1;
    }

    int blockedUp = 0;
    if (up != '.' && mustUp == 0) {
      blockedUp = 1;
    }

    int blockedDown = 0;
    if (down != '.' && mustDown == 0) {
      blockedDown = 1;
    }

    int blockedLeft = 0;
    if (left != '.' && mustLeft == 0) {
      blockedLeft = 1;
    }

    int blockedRight = 0;
    if (right != '.' && mustRight == 0) {
      blockedRight = 1;
    }

    if (group != null && remainingDots > 1) {
      if (mustUp == 1) {
        int g = find_group(group, y - 1, x);
        if (blockedDown == 0 && find_group(group, y + 1, x) == g)
          blockedDown = 1;
        if (blockedLeft == 0 && find_group(group, y, x - 1) == g)
          blockedLeft = 1;
        if (blockedRight == 0 && find_group(group, y, x + 1) == g)
          blockedRight = 1;
      }
      if (mustDown == 1) {
        int g = find_group(group, y + 1, x);
        if (blockedUp == 0 && find_group(group, y - 1, x) == g)
          blockedUp = 1;
        if (blockedLeft == 0 && find_group(group, y, x - 1) == g)
          blockedLeft = 1;
        if (blockedRight == 0 && find_group(group, y, x + 1) == g)
          blockedRight = 1;
      }
      if (mustLeft == 1) {
        int g = find_group(group, y, x - 1);
        if (blockedUp == 0 && find_group(group, y - 1, x) == g)
          blockedUp = 1;
        if (blockedDown == 0 && find_group(group, y + 1, x) == g)
          blockedDown = 1;
        if (blockedRight == 0 && find_group(group, y, x + 1) == g)
          blockedRight = 1;
      }
      if (mustRight == 1) {
        int g = find_group(group, y, x + 1);
        if (blockedUp == 0 && find_group(group, y - 1, x) == g)
          blockedUp = 1;
        if (blockedDown == 0 && find_group(group, y + 1, x) == g)
          blockedDown = 1;
        if (blockedLeft == 0 && find_group(group, y, x - 1) == g)
          blockedLeft = 1;
      }
    }

    int mustCount = mustUp + mustDown + mustLeft + mustRight;
    if (mustCount == 2) {
      if (mustUp == 1 && mustDown == 1)
        return '|';
      if (mustLeft == 1 && mustRight == 1)
        return '-';
      if (mustDown == 1 && mustRight == 1)
        return 'F';
      if (mustDown == 1 && mustLeft == 1)
        return '7';
      if (mustUp == 1 && mustRight == 1)
        return 'L';
      if (mustUp == 1 && mustLeft == 1)
        return 'J';
    }

    int blockedCount = blockedUp + blockedDown + blockedLeft + blockedRight;
    if (blockedCount == 2) {
      if (blockedUp == 0 && blockedDown == 0)
        return '|';
      if (blockedLeft == 0 && blockedRight == 0)
        return '-';
      if (blockedDown == 0 && blockedRight == 0)
        return 'F';
      if (blockedDown == 0 && blockedLeft == 0)
        return '7';
      if (blockedUp == 0 && blockedRight == 0)
        return 'L';
      if (blockedUp == 0 && blockedLeft == 0)
        return 'J';
    }

    return '.';
  }

  public static void update_group(int x, int y, char[][] matrix,
                                  int[][] group) {
    char c = matrix[y][x];
    if ((c == '|' || c == 'L' || c == 'J') && matrix[y - 1][x] != '.')
      merge(group, group[y][x], group[y - 1][x]);
    if ((c == '|' || c == 'F' || c == '7') && matrix[y + 1][x] != '.')
      merge(group, group[y][x], group[y + 1][x]);
    if ((c == '-' || c == '7' || c == 'J') && matrix[y][x - 1] != '.')
      merge(group, group[y][x], group[y][x - 1]);
    if ((c == '-' || c == 'F' || c == 'L') && matrix[y][x + 1] != '.')
      merge(group, group[y][x], group[y][x + 1]);
  }

  public static void update_groups(char[][] matrix, int[][] group) {
    for (int i = 1; i < matrix.length - 1; i++) {
      for (int j = 1; j < matrix[0].length - 1; j++) {
        char c = matrix[i][j];

        if ((c == '-' || c == 'F' || c == 'L') && matrix[i][j + 1] != '.') {
          if (group[i][j] != group[i][j + 1]) {
            merge(group, group[i][j], group[i][j + 1]);
          }
        }

        if ((c == '|' || c == 'F' || c == '7') && matrix[i + 1][j] != '.') {
          if (group[i][j] != group[i + 1][j]) {
            merge(group, group[i][j], group[i + 1][j]);
          }
        }
      }
    }
  }

  public static int find_group(int[][] group, int y, int x) {
    int width = group[0].length;
    int id = y * width + x;
    int root = id;
    while (group[root / width][root % width] != root)
      root = group[root / width][root % width];
    while (id != root) {
      int parent = group[id / width][id % width];
      group[id / width][id % width] = root;
      id = parent;
    }
    return root;
  }

  public static void merge(int[][] group, int id1, int id2) {
    int root1 = find_group(group, id1 / group[0].length, id1 % group[0].length);
    int root2 = find_group(group, id2 / group[0].length, id2 % group[0].length);
    int keep = Math.min(root1, root2);
    int replace = Math.max(root1, root2);
    group[replace / group[0].length][replace % group[0].length] = keep;
  }

  public static long calculate_cost(char[][] matrix) {
    Map<Character, Integer> time =
        Map.of('|', 2, '-', 3, 'F', 5, '7', 7, 'L', 11, 'J', 13);

    long cost = 0;
    for (int i = 1; i < matrix.length - 1; i++) {
      for (int j = 1; j < matrix[0].length - 1; j++) {
        if (matrix[i][j] != '.' && matrix[i][j] != '#') {
          cost += (i + 1000L * (j - 1)) * time.get(matrix[i][j]);
        }
      }
    }
    return cost;
  }

  public static char[][] copy_matrix(char[][] original) {
    char[][] copy = new char[original.length][];
    for (int i = 0; i < original.length; i++) {
      copy[i] = original[i].clone();
    }
    return copy;
  }
}
