
// **Experiment 06B: Read-only GPU Memory Access**

// **Objective:** To verify whether a GPU kernel can modify memory configured with read-only access.

// **Method:** A VMM allocation was initialized with the value 42 while read/write access was enabled. Its permission was then changed to `CU_MEM_ACCESS_FLAGS_PROT_READ`. A GPU kernel subsequently attempted to write the value 100 into the mapped memory.

// **Observation:** CUDA reported `an illegal memory access was encountered` during kernel execution.

// **Conclusion:** The tested read-only mapping allowed the earlier read operation but rejected the attempted GPU write. This demonstrates enforcement of the configured read-only access restriction on the tested GPU and driver.



#include <cuda.h>
#include <cuda_runtime.h>
#include <iostream>

// Check CUDA Driver API calls
#define CHECK_DRIVER(call)                                      \
    do {                                                        \
        CUresult r = call;                                      \
        if (r != CUDA_SUCCESS) {                                \
            const char *msg;                                    \
            cuGetErrorString(r, &msg);                          \
            std::cerr << "Driver error: " << msg << "\n";       \
            return 1;                                           \
        }                                                       \
    } while (0)

// Check CUDA Runtime API calls
#define CHECK_RUNTIME(call)                                     \
    do {                                                        \
        cudaError_t r = call;                                   \
        if (r != cudaSuccess) {                                 \
            std::cerr << "Runtime error: "                      \
                      << cudaGetErrorString(r) << "\n";         \
            return 1;                                           \
        }                                                       \
    } while (0)
__global__ void testKernel(int *mappedMemory, int *result)
{
    mappedMemory[0] = 100;  // Attempt to write to read-only memory
    result[0] = mappedMemory[0];
}
int main()
{
    // Initialise CUDA Driver API
    CHECK_DRIVER(cuInit(0));

    CUdevice device;
    CHECK_DRIVER(cuDeviceGet(&device, 0));

    // Use the primary CUDA context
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

    // Create physical allocation
    CUmemGenericAllocationHandle allocation;
    CHECK_DRIVER(cuMemCreate(&allocation, size, &prop, 0));

    // Reserve virtual address
    CUdeviceptr address;
    CHECK_DRIVER(cuMemAddressReserve(
        &address, size, size, 0, 0));

    // Map physical memory
    CHECK_DRIVER(cuMemMap(address, size, 0, allocation, 0));

    // Initially configure read/write access for initialization
    CUmemAccessDesc access = {};
    access.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    access.location.id = device;
    access.flags = CU_MEM_ACCESS_FLAGS_PROT_READWRITE;

    CHECK_DRIVER(cuMemSetAccess(address, size, &access, 1));

    // Initialize mapped memory with the value 42
    int initialValue = 42;
    CHECK_DRIVER(cuMemcpyHtoD(
        address, &initialValue, sizeof(int)));

    std::cout << "Mapped memory initialized.\n";

    // Change the mapping to read-only
    access.flags = CU_MEM_ACCESS_FLAGS_PROT_READ;
    CHECK_DRIVER(cuMemSetAccess(address, size, &access, 1));

    std::cout << "Read-only permission configured.\n";

    // Allocate a separate buffer for the kernel result
    int *deviceResult;
    CHECK_RUNTIME(cudaMalloc(&deviceResult, sizeof(int)));

    // Run the GPU kernel
    testKernel<<<1, 1>>>(
        reinterpret_cast<int *>(address), deviceResult);

    CHECK_RUNTIME(cudaGetLastError());
    CHECK_RUNTIME(cudaDeviceSynchronize());

    // Copy the result from GPU to CPU
    int hostResult = 0;
    CHECK_RUNTIME(cudaMemcpy(
        &hostResult, deviceResult, sizeof(int),
        cudaMemcpyDeviceToHost));

    std::cout << "Value read from mapped memory: "
              << hostResult << "\n";

    // Clean up
    CHECK_RUNTIME(cudaFree(deviceResult));

    CHECK_DRIVER(cuMemUnmap(address, size));
    CHECK_DRIVER(cuMemAddressFree(address, size));
    CHECK_DRIVER(cuMemRelease(allocation));

    CHECK_DRIVER(cuCtxSetCurrent(nullptr));
    CHECK_DRIVER(cuDevicePrimaryCtxRelease(device));

    std::cout << "Resources released successfully.\n";

    return 0;
}

