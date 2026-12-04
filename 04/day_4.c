#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>

int main() {
  FILE *fptr = fopen("input.txt", "r");

  if (fptr == NULL) {
    perror("Error opening file");
    return 1;
  }

  size_t cost = 0;
  char buffer[256];
  char combined[100000];
  size_t offset = 0;

  while (fgets(buffer, sizeof(buffer), fptr) != NULL) {

    buffer[strcspn(buffer, "\r\n")] = '\0';
    size_t len = strlen(buffer);

    if (offset + len >= sizeof(combined)) {
      fprintf(stderr, "Buffer too small\n");
      return 1;
    }

    memcpy(combined + offset, buffer, len);
    offset += len;

    for (size_t i = 1; i <= len; i++) {

      bool correct = true;

      char pattern[i + 1];
      memset(pattern, '?', i);
      pattern[i] = '\0';

      for (size_t k = 0; k < len; k++) {

        char c = buffer[k];

        if (c == '?') {
          continue;
        }

        size_t pos = k % i;

        if (pattern[pos] == '?') {
          pattern[pos] = c;
        } else if (pattern[pos] != c) {
          correct = false;
          break;
        }
      }

      if (correct) {
        cost += i;
        break;
      }
    }
  }

  printf("%zu\n", cost);

  // part b

  size_t cost2 = 0;

  combined[offset] = '\0';

  size_t len = strlen(combined);

  for (size_t i = 1; i <= len; i++) {

    bool correct = true;

    char pattern[i + 1];
    memset(pattern, '?', i);
    pattern[i] = '\0';

    for (size_t k = 0; k < len; k++) {

      char c = combined[k];

      if (c == '?') {
        continue;
      }

      size_t pos = k % i;

      if (pattern[pos] == '?') {
        pattern[pos] = c;
      } else if (pattern[pos] != c) {
        correct = false;
        break;
      }
    }

    if (correct) {
      cost2 = i;
      break;
    }
  }

  printf("%zu", cost2);

  fclose(fptr);
  return 0;
}
