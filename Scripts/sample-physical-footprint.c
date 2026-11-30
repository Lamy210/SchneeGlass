/* Local read-only macOS diagnostic; no app integration or privileged task port. */
#define _DARWIN_C_SOURCE
#include <errno.h>
#include <inttypes.h>
#include <libproc.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <time.h>

static int positive(const char *text, int max, int *value) {
    if (!*text) return 0;
    for (const char *p = text; *p; ++p) {
        if (*p < '0' || *p > '9') return 0;
    }
    errno = 0;
    long n = strtol(text, NULL, 10);
    if (errno || n < 1 || n > max) return 0;
    *value = (int)n;
    return 1;
}

static int observe(int pid, uint64_t *identity, char *path, uint64_t *bytes) {
    struct rusage_info_v0 before = {0}, after = {0};
    char current[PROC_PIDPATHINFO_MAXSIZE] = {0};
    char confirmed[PROC_PIDPATHINFO_MAXSIZE] = {0};
    if (proc_pid_rusage(pid, RUSAGE_INFO_V0, (rusage_info_t *)&before) != 0 ||
        proc_pidpath(pid, current, sizeof(current)) <= 0 ||
        proc_pid_rusage(pid, RUSAGE_INFO_V0, (rusage_info_t *)&after) != 0 ||
        proc_pidpath(pid, confirmed, sizeof(confirmed)) <= 0) return 0;
    if (!memchr(current, '\0', sizeof(current)) ||
        !memchr(confirmed, '\0', sizeof(confirmed))) return 0;
    const char *name = strrchr(current, '/');
    if (!name || strcmp(name + 1, "SchneeGlass") || strcmp(current, confirmed) ||
        !before.ri_proc_start_abstime || before.ri_proc_exit_abstime ||
        after.ri_proc_exit_abstime || before.ri_proc_start_abstime != after.ri_proc_start_abstime ||
        (*identity && (*identity != after.ri_proc_start_abstime || strcmp(path, current)))) return 0;
    *identity = after.ri_proc_start_abstime;
    memcpy(path, current, sizeof(current));
    *bytes = after.ri_phys_footprint;
    return 1;
}

static int elapsed(const struct timespec *start, double *seconds) {
    struct timespec now;
    if (clock_gettime(CLOCK_MONOTONIC, &now) != 0) return 0;
    *seconds = (double)(now.tv_sec - start->tv_sec) +
               (double)(now.tv_nsec - start->tv_nsec) / 1e9;
    return *seconds >= 0;
}

static int fail(void) {
    fputs("Physical footprint sampling failed: invalid or unavailable observation\n", stderr);
    return 1;
}

int main(int argc, char **argv) {
    int pid, interval, samples;
    if (argc != 7 || strcmp(argv[1], "--pid") || strcmp(argv[3], "--interval") ||
        strcmp(argv[5], "--samples") || !positive(argv[2], INT_MAX, &pid) ||
        !positive(argv[4], 3600, &interval) || interval < 5 ||
        !positive(argv[6], 10000, &samples)) return fail();

    struct timespec start;
    uint64_t identity = 0;
    char path[PROC_PIDPATHINFO_MAXSIZE] = {0};
    if (clock_gettime(CLOCK_MONOTONIC, &start) != 0) return fail();
    if (puts("sample,elapsed_seconds,physical_footprint_bytes") == EOF || fflush(stdout)) return fail();
    for (int i = 1; i <= samples; ++i) {
        uint64_t bytes;
        double seconds;
        if (!observe(pid, &identity, path, &bytes) || !elapsed(&start, &seconds)) return fail();
        if (printf("%d,%.3f,%" PRIu64 "\n", i, seconds, bytes) < 0 || fflush(stdout)) return fail();
        if (i < samples) {
            /* Sleep after observation: no catch-up bursts after slow calls or sleep/wake. */
            struct timespec delay = {.tv_sec = interval, .tv_nsec = 0};
            while (nanosleep(&delay, &delay) != 0) {
                if (errno != EINTR) return fail();
            }
        }
    }
    return 0;
}
