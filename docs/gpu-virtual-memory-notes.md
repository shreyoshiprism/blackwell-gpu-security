# GPU Virtual Memory and Memory Permissions

## 1. Memory Addresses

A memory address identifies a location in memory.

Programs use virtual addresses to access allocated memory.
The virtual address does not necessarily reveal the physical
location where the data is stored.

## 2. Virtual Memory

Virtual memory provides an abstraction between the addresses
used by programs and the physical memory locations.

A memory-management system translates virtual addresses
into physical addresses.

## 3. Memory Pages

Memory is managed in blocks called pages.

Pages allow the memory-management system to:
- Organize memory.
- Map virtual addresses to physical memory.
- Apply permissions to memory regions.

Actual page sizes depend on the hardware and mapping configuration.

## 4. Page Tables

Page tables store information about mappings between
virtual memory pages and physical memory pages.

A page-table entry (PTE) contains information about a mapping
and its associated permissions.

## 5. GMMU

GMMU stands for GPU Memory Management Unit.

It handles address translation for GPU memory requests.

It uses page tables to locate the physical memory corresponding
to a virtual address.

## 6. TLB

TLB stands for Translation Lookaside Buffer.

It caches address translation information to reduce the need
for repeated page-table walks.

## 7. Memory Permissions

Common memory permissions include:

- Read (R): permits reading memory.
- Write (W): permits modifying memory.
- Execute (X): permits instruction execution from memory.

The permissions determine which operations are allowed
through a memory mapping.

## 8. W XOR X

W XOR X, commonly written W^X or W⊕X, is a security principle.

It aims to prevent a memory region from being writable
and executable at the same time.

For GPU code pages, the project's protection goal is to
prevent writes after code has been loaded and before
or during kernel execution.

## 9. Relevance to the Research Paper

The paper describes NVIDIA GPU memory translation through
the GMMU and multi-level page tables.

It discusses page-table entries and TLB caching.

The proposed protection uses the GMMU non-writable permission
to protect GPU code pages.

The paper also discusses the absence of an exposed hardware
NX permission for distinguishing non-executable data pages.

## 10. Next Topics

- CUDA Runtime API.
- CUDA Driver API.
- Kernel loading and execution.
- GPU code allocation and mapping.
- Interposer implementation.
