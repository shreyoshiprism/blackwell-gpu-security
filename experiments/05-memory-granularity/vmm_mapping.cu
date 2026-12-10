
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
    CHECK(cuInit(0));

    CUdevice device;
    CHECK(cuDeviceGet(&device, 0));

    CUmemAllocationProp prop = {};
    prop.type = CU_MEM_ALLOCATION_TYPE_PINNED;
    prop.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    prop.location.id = device;

    // Find the required allocation granularity.
    size_t granularity = 0;
    CHECK(cuMemGetAllocationGranularity(
        &granularity, &prop,
        CU_MEM_ALLOC_GRANULARITY_MINIMUM));

    // Create physical GPU memory.
    CUmemGenericAllocationHandle allocation;
    CHECK(cuMemCreate(&allocation, granularity, &prop, 0));

    std::cout << "Physical allocation: "
              << granularity << " bytes\n";

    // Reserve a GPU virtual address range.
    CUdeviceptr address;
    CHECK(cuMemAddressReserve(
        &address, granularity, granularity, 0, 0));

    std::cout << "Virtual address reserved: 0x"
              << std::hex << address << std::dec << "\n";

    // Map the physical allocation into the virtual address.
    CHECK(cuMemMap(
        address, granularity, 0, allocation, 0));

    std::cout << "Physical memory mapped successfully.\n";

    // Grant read/write access to GPU 0.
    CUmemAccessDesc access = {};
    access.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    access.location.id = device;
    access.flags = CU_MEM_ACCESS_FLAGS_PROT_READWRITE;

    CHECK(cuMemSetAccess(address, granularity, &access, 1));

    std::cout << "Read/write access configured.\n";

    // Clean up in reverse order.
    CHECK(cuMemUnmap(address, granularity));
    CHECK(cuMemAddressFree(address, granularity));
    CHECK(cuMemRelease(allocation));

    std::cout << "Mapping and allocation released successfully.\n";

    return 0;
}

