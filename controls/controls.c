/* Tells where the controls of the game are (fields, lists, buttons), whenever that changes:
 * one line with "x,y,width,height" for each, in points of the game's picture. */
#include <windows.h>
#include <fcntl.h>
#include <io.h>
#include <stdio.h>
#include <string.h>

static char line[4096], last[4096];

static BOOL CALLBACK control(HWND window, LPARAM game) {
  RECT at, all;
  /* Many controls wait outside of the picture. What is as large as all of it is none, but what the
   * engine puts them in. */
  if (IsWindowVisible(window) && GetWindowRect(window, &at) && GetWindowRect((HWND)game, &all) &&
      IntersectRect(&at, &at, &all) && !EqualRect(&at, &all)) {
    size_t used = strlen(line);
    snprintf(line + used, sizeof line - used, "%ld,%ld,%ld,%ld ", at.left, at.top, at.right - at.left, at.bottom - at.top);
  }
  return TRUE;
}

int main(int argc, char **argv) {
  int missing = 0;
  if (argc != 2) return 2;
  _setmode(_fileno(stdout), _O_BINARY);
  while (missing < 600) { /* a minute without the game */
    HWND game = FindWindowA(NULL, argv[1]);
    line[0] = 0;
    if (game) { missing = 0; EnumChildWindows(game, control, (LPARAM)game); } else missing++;
    if (strcmp(line, last)) { strcpy(last, line); printf("%s\n", line); fflush(stdout); }
    Sleep(100);
  }
  return 0;
}
