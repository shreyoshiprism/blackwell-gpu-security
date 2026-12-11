
#include <cuda.h>
#include <iostream>

#define CHECK(call)                                      \
    do {                                                 \
        CUresult r = call;                               \
        if (r != CUDA_SUCCESS) {                          \
            const char *msg;                             \
            cuGetErrorString(r, &msg);                   \
            std::cerr << "CUDA error: " << msg << "\n";  \
            return 1;                                    \
        }                                                \
    } while (0)

int main()
{
    // Initialise CUDA Driver API
    CHECK(cuInit(0));

    CUdevice device;
    CHECK(cuDeviceGet(&device, 0));

    // Describe GPU memory
    CUmemAllocationProp prop = {};
    prop.type = CU_MEM_ALLOCATION_TYPE_PINNED;
    prop.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    prop.location.id = device;

    // Get allocation granularity
    size_t size = 0;
    CHECK(cuMemGetAllocationGranularity(
        &size, &prop, CU_MEM_ALLOC_GRANULARITY_MINIMUM));

    // Create physical allocation
    CUmemGenericAllocationHandle allocation;
    CHECK(cuMemCreate(&allocation, size, &prop, 0));

    // Reserve virtual address
    CUdeviceptr address;
    CHECK(cuMemAddressReserve(
        &address, size, size, 0, 0));

    // Map physical memory
    CHECK(cuMemMap(address, size, 0, allocation, 0));

    std::cout << "GPU memory mapped successfully.\n";

    // Configure read/write access
    CUmemAccessDesc access = {};
    access.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    access.location.id = device;
    access.flags = CU_MEM_ACCESS_FLAGS_PROT_READWRITE;

    CHECK(cuMemSetAccess(address, size, &access, 1));

    std::cout << "Read/write permission configured.\n";

    // Clean up
    CHECK(cuMemUnmap(address, size));
    CHECK(cuMemAddressFree(address, size));
    CHECK(cuMemRelease(allocation));

    std::cout << "Resources released successfully.\n";

    return 0;
}
