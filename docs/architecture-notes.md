# GPU Architecture — Basic Concepts

## 1. GPU

A Graphics Processing Unit (GPU) is a processor designed to perform
many computations in parallel.

Unlike a CPU, which generally has a smaller number of powerful
processing cores, a GPU contains many processing units designed
to handle large numbers of parallel threads.

## 2. Streaming Multiprocessor (SM)

An SM, or Streaming Multiprocessor, is a major processing unit
inside an NVIDIA GPU.

Our NVIDIA RTX PRO 5000 Blackwell has 110 SMs.

SMs execute groups of GPU threads and contain resources used
for computation, scheduling and memory access.

## 3. CUDA Cores

CUDA cores are arithmetic processing units within an SM.

They execute arithmetic and logical operations for GPU threads.

They are not equivalent to complete CPU cores.

## 4. Threads

A CUDA thread executes the instructions of a GPU kernel.

A kernel can be launched with many threads, allowing work
to be distributed across the GPU.

## 5. Warps

NVIDIA GPUs organize threads into groups called warps.

A standard CUDA warp contains 32 threads.

The GPU schedules and executes these threads using its
SIMT (Single Instruction, Multiple Threads) execution model.

## 6. Kernels

A CUDA kernel is a function executed on the GPU.

A kernel is normally written with the __global__ qualifier
and launched from CPU-side code.

Example:

    __global__ void exampleKernel() {
        // GPU code
    }

## 7. Relevance to GPU Security

Our project investigates how GPU code and memory can be protected
against code injection attacks.

The interposer will focus on memory management, memory permissions
and kernel execution rather than changing the arithmetic performed
by CUDA cores.

## 8. Experimental Hardware

GPU: NVIDIA RTX PRO 5000 Blackwell
Architecture: Blackwell
Compute Capability: 12.0
Streaming Multiprocessors: 110

These hardware values were obtained from our workstation.

## Further Study

The next topics are:

- GPU memory hierarchy
- Registers and shared memory
- Global memory and caches
- GPU virtual addresses
- Memory page mappings and permissions
