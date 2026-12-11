#include <cuda_runtime_api.h>
#include <dlfcn.h>
#include <cstdio>
#include <cstddef>
#include <unordered_map>
#include <mutex>

using cudaMalloc_fn = cudaError_t (*)(void **, size_t);
using cudaFree_fn = cudaError_t (*)(void *);

static std::unordered_map<void *, size_t> allocations;
static std::mutex allocation_mutex;

extern "C" cudaError_t cudaMalloc(void **devPtr, size_t size)
{
    static cudaMalloc_fn original =
        reinterpret_cast<cudaMalloc_fn>(
            dlsym(RTLD_NEXT, "cudaMalloc"));

    if (!original) {
        std::fprintf(stderr, "[MVP] Original cudaMalloc not found\n");
        return cudaErrorUnknown;
    }

    cudaError_t result = original(devPtr, size);

    if (result == cudaSuccess && devPtr && *devPtr) {
        {
            std::lock_guard<std::mutex> lock(allocation_mutex);
            allocations[*devPtr] = size;
        }

        std::fprintf(stderr,
                     "[MVP] Allocated %zu bytes at %p\n",
                     size, *devPtr);
    }

    return result;
}

extern "C" cudaError_t cudaFree(void *devPtr)
{
    static cudaFree_fn original =
        reinterpret_cast<cudaFree_fn>(
            dlsym(RTLD_NEXT, "cudaFree"));

    if (!original) {
        std::fprintf(stderr, "[MVP] Original cudaFree not found\n");
        return cudaErrorUnknown;
    }

    cudaError_t result = original(devPtr);

    if (result == cudaSuccess) {
        size_t size = 0;
        bool found = false;

        {
            std::lock_guard<std::mutex> lock(allocation_mutex);
            auto it = allocations.find(devPtr);

            if (it != allocations.end()) {
                size = it->second;
                allocations.erase(it);
                found = true;
            }
        }

        if (found) {
            std::fprintf(stderr,
                         "[MVP] Freed %zu bytes at %p\n",
                         size, devPtr);
        }
    }

    return result;
}
