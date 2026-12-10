#include <cuda.h>
#include <iostream>

#define CHECK(call)                                      \
    do {                                                 \
        CUresult result = call;                          \
        if (result != CUDA_SUCCESS) {                    \
            std::cout << "CUDA error at line " << __LINE__ << "\n"; \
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

    size_t granularity = 0;

    CHECK(cuMemGetAllocationGranularity(
        &granularity,
        &prop,
        CU_MEM_ALLOC_GRANULARITY_MINIMUM
    ));

    size_t requested_size = 4096;

    // Round the request up to a valid multiple of granularity
    size_t allocation_size =
        ((requested_size + granularity - 1) / granularity)
        * granularity;

    std::cout << "Requested size: "
              << requested_size << " bytes\n";

    std::cout << "Allocation size: "
              << allocation_size << " bytes\n";

    std::cout << "Unused space within allocation: "
              << allocation_size - requested_size
              << " bytes\n";

    return 0;
}
