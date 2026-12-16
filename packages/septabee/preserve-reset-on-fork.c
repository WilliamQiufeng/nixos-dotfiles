#define _GNU_SOURCE
#include <dlfcn.h>
#include <pthread.h>
#include <sched.h>

int pthread_getschedparam(pthread_t thread, int *policy, struct sched_param *param)
{
    __typeof__(&pthread_getschedparam) next = dlsym(RTLD_NEXT, "pthread_getschedparam");
    int result = next(thread, policy, param);

    // Septabee compares its callback's policy directly with SCHED_FIFO.
    // RESET_ON_FORK affects children only. Keep the kernel flag and the
    // actual priority intact while reporting the base policy to the callback.
    if (result == 0 && *policy == (SCHED_FIFO | SCHED_RESET_ON_FORK) &&
        pthread_equal(thread, pthread_self()))
        *policy = SCHED_FIFO;
    return result;
}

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
