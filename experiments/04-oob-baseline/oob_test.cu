
#include <stdio.h>
#include <cuda_runtime.h>

#include <stdlib.h>

#define CUDA_CHECK(call)                                      \
    do {                                                      \
        cudaError_t err = call;                               \
        if (err != cudaSuccess) {                             \
            fprintf(stderr, "CUDA error: %s\n",               \
                    cudaGetErrorString(err));                 \
            exit(EXIT_FAILURE);                               \
        }                                                     \
    } while (0)

// A kernel that deliberately reads one element
// beyond the allocated array.
__global__ void oob_read(const int *data, int *output, int n)
{
    int idx = n;  // First invalid index
    output[0] = data[idx];
}

int main()
{
    const int n = 4;

    int *d_data = nullptr;
    int *d_output = nullptr;

    int h_data[4] = {10, 20, 30, 40};

    	CUDA_CHECK(cudaMalloc(&d_data, n * sizeof(int)));
	CUDA_CHECK(cudaMalloc(&d_output, sizeof(int)));

	CUDA_CHECK(cudaMemcpy(d_data, h_data, n * sizeof(int),
                      cudaMemcpyHostToDevice));

    oob_read<<<1, 1>>>(d_data, d_output, n);

    //cudaDeviceSynchronize();
    CUDA_CHECK(cudaGetLastError());
    CUDA_CHECK(cudaDeviceSynchronize());

    cudaFree(d_data);
    cudaFree(d_output);

    printf("OOB test finished.\n");

    return 0;
}
