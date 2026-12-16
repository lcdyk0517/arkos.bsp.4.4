#ifndef _LINUX_FBCON_H
#define _LINUX_FBCON_H

#include <linux/fb.h>

#ifdef CONFIG_FRAMEBUFFER_CONSOLE
void fbcon_handover_logo(struct fb_info *info);
#else
static inline void fbcon_handover_logo(struct fb_info *info) {}
#endif

#endif /* _LINUX_FBCON_H */
