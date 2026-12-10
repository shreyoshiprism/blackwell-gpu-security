#include <cuda.h>
#include <iostream>

int main()
{
    CUresult result;

    // Initialise the CUDA Driver API
    result = cuInit(0);
    if (result != CUDA_SUCCESS) {
        std::cout << "CUDA initialisation failed\n";
        return 1;
    }

    // Get GPU 0
    CUdevice device;
    result = cuDeviceGet(&device, 0);
    if (result != CUDA_SUCCESS) {
        std::cout << "Could not get GPU\n";
        return 1;
    }

    // Describe the type of memory we want to investigate
    CUmemAllocationProp prop = {};
    prop.type = CU_MEM_ALLOCATION_TYPE_PINNED;
    prop.location.type = CU_MEM_LOCATION_TYPE_DEVICE;
    prop.location.id = device;

    // Query minimum allocation granularity
    size_t minimum = 0;
    result = cuMemGetAllocationGranularity(
        &minimum,
        &prop,
        CU_MEM_ALLOC_GRANULARITY_MINIMUM
    );

    if (result != CUDA_SUCCESS) {
        std::cout << "Minimum granularity query failed\n";
        return 1;
    }

    // Query recommended allocation granularity
    size_t recommended = 0;
    result = cuMemGetAllocationGranularity(
        &recommended,
        &prop,
        CU_MEM_ALLOC_GRANULARITY_RECOMMENDED
    );

    if (result != CUDA_SUCCESS) {
        std::cout << "Recommended granularity query failed\n";
        return 1;
    }

    std::cout << "Minimum granularity: "
              << minimum << " bytes\n";

    std::cout << "Recommended granularity: "
              << recommended << " bytes\n";

    return 0;
}
