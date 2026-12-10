#include <cuda_runtime_api.h>
#include <dlfcn.h>
#include <cstdio>

// Define the type of the original CUDA function.
using cudaGetDeviceCount_fn = cudaError_t (*)(int *);

extern "C" cudaError_t cudaGetDeviceCount(int *count)
{
    // Keep a pointer to NVIDIA's original function.
    static cudaGetDeviceCount_fn original =
        reinterpret_cast<cudaGetDeviceCount_fn>(
            dlsym(RTLD_NEXT, "cudaGetDeviceCount")
        );

    // Check whether we found the original function.
    if (original == nullptr)
    {
        std::fprintf(stderr,
                     "[CUDA INTERPOSER] Could not find original function!\n");

        return cudaErrorUnknown;
    }

    // Print a message to prove that interception happened.
    std::fprintf(stderr,
                 "[CUDA INTERPOSER] cudaGetDeviceCount() intercepted!\n");

    // Forward the call to NVIDIA's original function.
    return original(count);
}
