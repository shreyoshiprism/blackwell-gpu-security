#include <iostream>
#include <cuda_runtime.h>

int main()
{
    int deviceCount = 0;

    cudaError_t error = cudaGetDeviceCount(&deviceCount);

    if (error != cudaSuccess)
    {
        std::cout << "CUDA error: "
                  << cudaGetErrorString(error) << std::endl;
        return 1;
    }

    std::cout << "CUDA devices detected: "
              << deviceCount << std::endl;

    return 0;
}

