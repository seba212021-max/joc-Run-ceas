// Numără cererile de memorie ale unui proces (LD_PRELOAD, numai Linux). Folosit de alocari.sh.
#include <stddef.h>
extern void *__libc_malloc(size_t), *__libc_calloc(size_t, size_t), *__libc_realloc(void *, size_t), *__libc_memalign(size_t, size_t);
static volatile long n;
long alocari_pana_acum(void) { return n; }
static int urma; extern int backtrace(void **, int); extern void backtrace_symbols_fd(void *const *, int, int);
void alocari_urmareste(int cate) { urma = cate; }
static void una(void) { __sync_fetch_and_add(&n, 1); if (urma > 0) { int k = urma - 1; urma = 0; void *b[24]; backtrace_symbols_fd(b, backtrace(b, 24), 2); urma = k; } }
void *malloc(size_t s) { una(); return __libc_malloc(s); }
void *calloc(size_t a, size_t b) { una(); return __libc_calloc(a, b); }
void *realloc(void *p, size_t s) { una(); return __libc_realloc(p, s); }
void *aligned_alloc(size_t a, size_t s) { una(); return __libc_memalign(a, s); }
int posix_memalign(void **p, size_t a, size_t s) { una(); *p = __libc_memalign(a, s); return *p ? 0 : 12; }
