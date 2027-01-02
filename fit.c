/* Loaded into Xwayland with LD_PRELOAD, when the game plays in full screen in an X server that is
 * only as large as its picture (Xwayland's option -fullscreen).
 *
 * Xwayland would stretch that to the shape of the monitor. FRAME_PICTURE says how large it is
 * (640x480), and this makes Xwayland believe that the monitor has the same shape. The desktop
 * shows that in the middle, with black bars. Like frame.c, this also gives the window the name of
 * the game (FRAME_TITLE) and of its menu entry (FRAME_APP), for the icon.
 *
 * All of that is about what Xwayland and the desktop tell each other through libwayland. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* What something is, for example "wl_output" */
static int is(void *proxy, const char *class) {
  const char *(*get)(void *) = dlsym(RTLD_NEXT, "wl_proxy_get_class");
  return get && !strcmp(get(proxy), class);
}

/* The largest size with the shape of the picture that fits */
static void fit(int32_t *width, int32_t *height) {
  int w, h;
  const char *picture = getenv("FRAME_PICTURE");
  if (!picture || sscanf(picture, "%dx%d", &w, &h) != 2 || w < 1 || h < 1) return;
  if ((int64_t)*width * h > (int64_t)*height * w) *width = (int32_t)((int64_t)*height * w / h);
  else *height = (int32_t)((int64_t)*width * h / w);
}

/* What the desktop says about a monitor: the second event of wl_output is its mode, and that of
 * zxdg_output_v1 its size */
typedef void (*mode_event)(void *, void *, uint32_t, int32_t, int32_t, int32_t);
typedef void (*size_event)(void *, void *, int32_t, int32_t);
typedef void (*event)(void);
static mode_event on_mode;
static size_event on_size;

static void mode(void *data, void *output, uint32_t flags, int32_t width, int32_t height, int32_t refresh) {
  fit(&width, &height);
  on_mode(data, output, flags, width, height, refresh);
}

static void size(void *data, void *output, int32_t width, int32_t height) {
  fit(&width, &height);
  on_size(data, output, width, height);
}

int wl_proxy_add_listener(void *proxy, event *events, void *data) {
  int (*real)(void *, event *, void *) = dlsym(RTLD_NEXT, "wl_proxy_add_listener");
  static event monitor[6], details[5]; /* as many as these two have */
  if (is(proxy, "wl_output")) {
    memcpy(monitor, events, sizeof monitor);
    on_mode = (mode_event)events[1];
    monitor[1] = (event)mode;
    events = monitor;
  } else if (is(proxy, "zxdg_output_v1")) {
    memcpy(details, events, sizeof details);
    on_size = (size_event)events[1];
    details[1] = (event)size;
    events = details;
  }
  return real(proxy, events, data);
}

/* What Xwayland asks the desktop for: the third request of xdg_toplevel is the title of the window,
 * the fourth one its app. Everything else goes on as it came, whatever comes behind flags. */
void *wl_proxy_marshal_flags(void *proxy, uint32_t opcode, const void *interface, uint32_t version, uint32_t flags, ...) {
  typedef void *(*request)(void *, uint32_t, const void *, uint32_t, uint32_t, ...);
  static request real;
  if (!real) real = (request)dlsym(RTLD_NEXT, "wl_proxy_marshal_flags");
  if ((opcode == 2 || opcode == 3) && is(proxy, "xdg_toplevel")) {
    const char *text = getenv(opcode == 2 ? "FRAME_TITLE" : "FRAME_APP");
    if (text) return real(proxy, opcode, interface, version, flags, text);
  }
  __builtin_return(__builtin_apply((void (*)())real, __builtin_apply_args(), 256));
}
