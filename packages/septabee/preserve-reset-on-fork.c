#define _GNU_SOURCE
#include <dlfcn.h>
#include <pthread.h>
#include <sched.h>

int pthread_setschedparam(pthread_t thread, int policy, const struct sched_param *param)
{
    // PipeWire sets RESET_ON_FORK on the audio callback. Dropping it
    // requires CAP_SYS_NICE, even when the requested priority is allowed.
    if (policy == SCHED_FIFO && pthread_equal(thread, pthread_self())) {
        int current = sched_getscheduler(0);
        if (current >= 0 && (current & SCHED_RESET_ON_FORK))
            policy |= SCHED_RESET_ON_FORK;
    }

    __typeof__(&pthread_setschedparam) next = dlsym(RTLD_NEXT, "pthread_setschedparam");
    return next(thread, policy, param);
}
