#include <cuda_runtime.h>
#include <cstdio>

__global__ void set_value(int *data)
{
    data[0] = 42;
}

int main()
{
    int *device_data = nullptr;

    cudaError_t err = cudaMalloc(&device_data, 10 * sizeof(int));

    if (err != cudaSuccess) {
        printf("cudaMalloc failed: %s\n", cudaGetErrorString(err));
        return 1;
    }

    set_value<<<1, 1>>>(device_data);

    err = cudaDeviceSynchronize();
    if (err != cudaSuccess) {
        printf("Kernel failed: %s\n", cudaGetErrorString(err));
        cudaFree(device_data);
        return 1;
    }

    int host_data[10] = {};

    err = cudaMemcpy(host_data, device_data,
                     sizeof(host_data), cudaMemcpyDeviceToHost);

    if (err != cudaSuccess) {
        printf("cudaMemcpy failed: %s\n", cudaGetErrorString(err));
        cudaFree(device_data);
        return 1;
    }

    printf("GPU wrote: %d\n", host_data[0]);

    cudaFree(device_data);

    return 0;
}
