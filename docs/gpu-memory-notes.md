# GPU Memory Hierarchy

## 1. Introduction

A GPU uses different types of memory to store data required
for computation.

These memory types differ in speed, capacity, location
and accessibility.

## 2. Registers

Registers are small, fast storage locations used by individual
GPU threads.

They hold values needed during calculations.

Register availability is limited and affects how many threads
an SM can execute simultaneously.

## 3. Shared Memory

Shared memory is an on-chip memory resource associated with an SM.

Threads belonging to the same thread block can use it to
exchange and reuse data.

It is explicitly managed by CUDA programs.

## 4. Global Memory

Global memory is the GPU's main device memory.

It is accessible to GPU threads and is commonly allocated
using CUDA functions such as cudaMalloc().

Our NVIDIA RTX PRO 5000 has approximately 48 GB of GPU memory.

## 5. L1 Cache

L1 is a cache close to the SM.

It can reduce the time required to access certain data
from global memory.

## 6. L2 Cache

L2 is a larger cache shared across the GPU.

It helps reduce repeated accesses to device memory.

## 7. Memory Hierarchy Summary

- Registers: individual thread storage.
- Shared memory: shared by threads in a block.
- L1 cache: cache close to an SM.
- L2 cache: cache shared across the GPU.
- Global memory: main device memory.

## 8. Relevance to GPU Security

GPU code and data must be stored and accessed through
the GPU memory system.

Our research focuses on protecting code memory against
unauthorized modification and preventing execution from
being redirected into data memory.

Memory hierarchy and memory permissions are different concepts.

Memory hierarchy describes where information is stored.
Memory permissions describe which operations are allowed
on a memory mapping.

## 9. Next Topics

- Virtual memory and virtual addresses.
- Memory pages and page tables.
- GPU memory mapping.
- Read, write and execution permissions.
