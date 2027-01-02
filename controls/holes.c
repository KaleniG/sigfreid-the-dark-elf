/* Cuts holes into the game's picture where its controls are, see controls.c.
 *   holes CLASS < lines with the places */
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/extensions/shape.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <unistd.h>

static int ignore(Display *display, XErrorEvent *error) { (void)display; (void)error; return 0; }

/* The picture is a window of its own inside the game's window */
static Window picture(Display *display, Window in, const char *class, int inside) {
  Window root, parent, *children = NULL, found = 0;
  unsigned count = 0;
  if (!XQueryTree(display, in, &root, &parent, &children, &count)) return 0;
  for (unsigned i = count; i-- > 0 && !found;) {
    XClassHint hint = {0};
    XWindowAttributes a;
    if (!XGetWindowAttributes(display, children[i], &a) || a.map_state != IsViewable || a.width < 100) continue;
    if (inside) { found = children[i]; continue; }
    if (!XGetClassHint(display, children[i], &hint)) continue;
    if (hint.res_class && !strcasecmp(hint.res_class, class)) found = picture(display, children[i], class, 1);
    if (hint.res_name) XFree(hint.res_name);
    if (hint.res_class) XFree(hint.res_class);
  }
  if (children) XFree(children);
  return found;
}

int main(int argc, char **argv) {
  static char line[4096], got[4096];
  Display *display = XOpenDisplay(NULL);
  Window done = 0;
  size_t length = 0;
  int changed = 1;
  if (argc != 4 || !display) return 1;
  XSetErrorHandler(ignore);
  for (;;) {
    struct pollfd in = {.fd = 0, .events = POLLIN};
    if (poll(&in, 1, 200) > 0) {
      char c;
      if (read(0, &c, 1) != 1) return 0;
      if (c != '\n') { if (length < sizeof got - 1) got[length++] = c; continue; }
      got[length] = 0; length = 0; strcpy(line, got); changed = 1;
    }
    Window window = picture(display, DefaultRootWindow(display), argv[1], 0);
    if (!window || (window == done && !changed)) continue;
    XWindowAttributes a;
    if (!XGetWindowAttributes(display, window, &a)) continue;
    XRectangle all = {0, 0, (unsigned short)a.width, (unsigned short)a.height}, holes[64];
    int count = 0, used, x, y, w, h, gw = atoi(argv[2]), gh = atoi(argv[3]);
    for (char *at = line; count < 64 && sscanf(at, "%d,%d,%d,%d %n", &x, &y, &w, &h, &used) == 4; at += used)
      holes[count++] = (XRectangle){(short)(x * a.width / gw), (short)(y * a.height / gh), (unsigned short)(w * a.width / gw), (unsigned short)(h * a.height / gh)};
    XShapeCombineRectangles(display, window, ShapeBounding, 0, 0, &all, 1, ShapeSet, Unsorted);
    if (count) XShapeCombineRectangles(display, window, ShapeBounding, 0, 0, holes, count, ShapeSubtract, Unsorted);
    XSync(display, False);
    done = window; changed = 0;
  }
}
