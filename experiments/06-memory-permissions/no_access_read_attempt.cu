
#include <cuda.h>
#include <cuda_runtime.h>
#include <iostream>

// Check CUDA Driver API calls and identify failures
#define CHECK_DRIVER(call)                                      \
    do {                                                        \
        CUresult r = call;                                      \
        if (r != CUDA_SUCCESS) {                                \
            const char *msg = nullptr;                          \
            cuGetErrorString(r, &msg);                          \
            std::cerr << "Driver error at line " << __LINE__    \
                      << ": " << #call                          \
                      << " failed: "                            \
                      << (msg ? msg : "Unknown error") << "\n"; \
            return 1;                                           \
        }                                                       \
    } while (0)

// Check CUDA Runtime API calls
#define CHECK_RUNTIME(call)                                     \
    do {                                                        \
        cudaError_t r = call;                                   \
        if (r != cudaSuccess) {                                 \
            std::cerr << "Runtime error at line " << __LINE__   \
                      << ": " << #call                          \
                      << " failed: "                            \
                      << cudaGetErrorString(r) << "\n";         \
            return 1;                                           \
        }                                                       \
    } while (0)

// GPU kernel: attempts to read mapped memory
__global__ void testKernel(int *mappedMemory, int *result)
{
    result[0] = mappedMemory[0];
}

int main()
{
    // Initialise CUDA Driver API
    CHECK_DRIVER(cuInit(0));

    CUdevice device;
    CHECK_DRIVER(cuDeviceGet(&device, 0));

    // Retain and activate the primary CUDA context
    CUcontext context;
    CHECK_DRIVER(cuDevicePrimaryCtxRetain(&context, device));
    CHECK_DRIVER(cuCtxSetCurrent(context));

    // Describe GPU memory
    CUmemAllocationProp prop = {};
    prop.type = CU_MEM_ALLOCATION_TYPE_PINNED;
    prop.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    prop.location.id = device;

    // Get VMM allocation granularity
    size_t size = 0;
    CHECK_DRIVER(cuMemGetAllocationGranularity(
        &size, &prop, CU_MEM_ALLOC_GRANULARITY_MINIMUM));

    // Create physical GPU allocation
    CUmemGenericAllocationHandle allocation;
    CHECK_DRIVER(cuMemCreate(&allocation, size, &prop, 0));

    // Reserve virtual address
    CUdeviceptr address;
    CHECK_DRIVER(cuMemAddressReserve(
        &address, size, size, 0, 0));

    // Map physical memory
    CHECK_DRIVER(cuMemMap(address, size, 0, allocation, 0));

    std::cout << "GPU memory mapped successfully.\n";

    // Step 1: Temporarily allow read/write access
    CUmemAccessDesc access = {};
    access.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    access.location.id = device;
    access.flags = CU_MEM_ACCESS_FLAGS_PROT_READWRITE;

    CHECK_DRIVER(cuMemSetAccess(address, size, &access, 1));

    // Step 2: Initialize mapped memory with 42
    int initialValue = 42;

    CHECK_DRIVER(cuMemcpyHtoD(
        address, &initialValue, sizeof(int)));

    std::cout << "Mapped memory initialized.\n";

    // Step 3: Remove read and write access
    access.flags = CU_MEM_ACCESS_FLAGS_PROT_NONE;

    CHECK_DRIVER(cuMemSetAccess(address, size, &access, 1));

    std::cout << "No-access permission configured.\n";

    // Allocate a separate result buffer
    int *deviceResult;
    CHECK_RUNTIME(cudaMalloc(&deviceResult, sizeof(int)));

    // Step 4: Attempt to read the inaccessible memory
    std::cout << "Attempting GPU read...\n";

    testKernel<<<1, 1>>>(
        reinterpret_cast<int *>(address), deviceResult);

    CHECK_RUNTIME(cudaGetLastError());
    CHECK_RUNTIME(cudaDeviceSynchronize());

    // This should not be reached if the access is denied
    int hostResult = 0;

    CHECK_RUNTIME(cudaMemcpy(
        &hostResult,
        deviceResult,
        sizeof(int),
        cudaMemcpyDeviceToHost));

    std::cout << "Unexpectedly read value: "
              << hostResult << "\n";

    // Cleanup after successful execution
    CHECK_RUNTIME(cudaFree(deviceResult));

    CHECK_DRIVER(cuMemUnmap(address, size));
    CHECK_DRIVER(cuMemAddressFree(address, size));
    CHECK_DRIVER(cuMemRelease(allocation));

    CHECK_DRIVER(cuCtxSetCurrent(nullptr));
    CHECK_DRIVER(cuDevicePrimaryCtxRelease(device));

    std::cout << "Resources released successfully.\n";

    return 0;
}
