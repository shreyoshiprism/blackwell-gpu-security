# CUDA Execution Model

## 1. Host and Device

CUDA programs involve two execution environments:

- Host: The CPU, which runs ordinary C/C++ code.
- Device: The GPU, which executes CUDA kernels.

## 2. CUDA Kernels

A CUDA kernel is a function executed on the GPU.

The __global__ qualifier identifies a function that can
be launched as a kernel from host code.

Example:

    __global__ void myKernel() {
        // GPU instructions
    }

## 3. Kernel Launch

A kernel can be launched using CUDA execution syntax.

Example:

    myKernel<<<1, 32>>>();

This requests one thread block containing 32 threads.

## 4. Asynchronous Execution

Kernel launches are generally asynchronous.

The CPU can continue executing while the GPU processes
previously submitted work.

cudaDeviceSynchronize() waits for previously submitted
work on the device to complete.

## 5. CUDA Compilation

NVCC is the CUDA compiler driver.

It coordinates compilation of host and device code.

PTX is an intermediate representation of GPU instructions.

SASS is NVIDIA GPU machine code executed by the hardware.

## 6. CUDA Runtime API

The CUDA Runtime API provides a higher-level interface
for CUDA applications.

Examples:

- cudaMalloc()
- cudaFree()
- cudaMemcpy()
- cudaDeviceSynchronize()

## 7. CUDA Driver API

The CUDA Driver API provides a lower-level interface
for managing CUDA devices, contexts, memory and execution.

Examples:

- cuMemAlloc()
- cuMemMap()
- cuMemUnmap()
- cuLaunchKernel()

## 8. Relevance to the Interposer

The research paper describes an interposer that monitors
CUDA Runtime API and Driver API operations.

It also intercepts relevant driver ioctl operations.

Monitoring both Runtime and Driver API paths is important
because applications can interact with CUDA through
different interfaces.

## 9. LD_PRELOAD

LD_PRELOAD is a Linux dynamic-linking mechanism that allows
a shared library to be loaded before ordinary libraries.

It can be used to intercept selected library functions.

The research paper uses this approach for its interposer.

## 10. Relevance to Our Project

Our implementation will investigate how to:

- Track executable GPU allocations.
- Monitor relevant memory operations.
- Change code-page mapping permissions.
- Coordinate protection with kernel launches.
- Validate selected indirect control-flow operations.

## 11. Next Topics

- CUDA Driver API Virtual Memory Management.
- GPU executable allocations.
- Memory mapping and permission changes.
- Interposer implementation.
