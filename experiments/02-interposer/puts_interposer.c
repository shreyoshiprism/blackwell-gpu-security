#define _GNU_SOURCE

#include <stdio.h>
#include <dlfcn.h>

/* Our replacement for the original puts() function. */
int puts(const char *text)
{
    /* Pointer to the original puts() function. */
    static int (*original_puts)(const char *) = NULL;

    /* Find the original function. */
    if (original_puts == NULL) {
        original_puts = dlsym(RTLD_NEXT, "puts");
    }

    /* Show that our interposer intercepted the call. */
    fprintf(stderr, "[INTERPOSER] puts() was intercepted!\n");

    /* Forward the call to the original function. */
    return original_puts(text);
}
