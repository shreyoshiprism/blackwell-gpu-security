# Blackwell GPU Security MVP

## Overview

This project implements a small prototype inspired by
"Mitigating Code Injection Attacks on Modern GPUs".

It demonstrates CUDA Runtime API interception, GPU binary
extraction, ELF section parsing, and SASS instruction analysis.

## Hardware and Software

- GPU: NVIDIA RTX PRO 5000 Blackwell
- GPU architecture: sm_120
- CUDA Toolkit: 13.1
- Operating system: Linux
- Compiler: NVCC and G++

## Components

### 1. CUDA Runtime Interposer

Location: interposer/

The shared library intercepts:
- cudaMalloc()
- cudaFree()

It records GPU allocation addresses and sizes using a
host-side allocation tracking table.

### 2. CUDA Integration Test

Location: integration/

The test application:
- Allocates GPU memory.
- Executes a CUDA kernel.
- Copies the result back to the CPU.
- Frees GPU memory.

The observed result was:

GPU wrote: 42

The interposer successfully logged a 40-byte allocation
and its corresponding free operation.

### 3. cuBIN Extraction and ELF Parser

Location: cubin-parser/

NVIDIA cuobjdump extracts embedded GPU ELF binaries.

The Python ELF parser reads:
- ELF header
- Section header table
- Section names
- Section types
- Section sizes and offsets

Two sm_120 cubins were extracted and inspected.

### 4. SASS Analysis

Location: sass-encoder/

NVIDIA cuobjdump generates SASS disassembly.

The Python analyzer reports:
- Total instruction count
- Memory loads
- Memory stores
- Control-flow instructions
- Arithmetic and logic instructions
- Opcode frequencies

The test kernel produced 16 parsed instruction lines.

## Reproduction

Build the interposer:

g++ -std=c++17 -shared -fPIC -pthread \
-I/usr/local/cuda-13.1/include \
mvp/interposer/cuda_interposer.cpp \
-o mvp/interposer/libmvp_interposer.so -ldl

Build the CUDA application:

nvcc -arch=sm_120 -cudart=shared \
mvp/integration/allocation_test.cu \
-o mvp/integration/allocation_test

Run the application:

LD_PRELOAD="$PWD/mvp/interposer/libmvp_interposer.so" \
./mvp/integration/allocation_test

Extract GPU binaries:

mkdir -p mvp/cubin-parser/extracted
cd mvp/cubin-parser/extracted
cuobjdump --extract-elf all ../../integration/allocation_test

Analyze ELF sections:

cd ~/blackwell-gpu-security
python3 mvp/cubin-parser/elf_sections.py \
mvp/cubin-parser/extracted/allocation_test.2.sm_120.cubin

Generate SASS:

cuobjdump --dump-sass mvp/integration/allocation_test \
> mvp/sass-encoder/allocation_test.sass

Analyze SASS:

python3 mvp/sass-encoder/sass_analyzer.py \
mvp/sass-encoder/allocation_test.sass

## Current Limitations

This is an educational MVP, not a complete reproduction of
the research paper.

It does not yet implement:
- Complete FATBIN parsing and JIT instrumentation.
- A custom SASS assembler or instruction encoder.
- SASS control-flow instrumentation.
- GPU code-page write protection.
- Runtime enforcement of code-page W^X permissions.

The interposer currently tracks CUDA Runtime allocations
only. The parser supports ELF64 little-endian files without
extended section numbering.

NVIDIA tools are used for cubin extraction and SASS
disassembly.

# GPU Code Injection Mitigation --- MVP

An exploratory MVP inspired by **"Mitigating Code Injection Attacks on
Modern GPUs"** (ACM CCS 2026).

The project demonstrates selected building blocks related to GPU runtime
observation and binary analysis on an NVIDIA Blackwell GPU. It is **not
a reproduction of the paper's complete security mechanism**.

## 1. MVP folder structure

``` text
mvp/
├── README.md
├── interposer/
│   ├── cuda_interposer.cpp
│   └── libmvp_interposer.so
├── cubin-parser/
│   ├── elf_sections.py
│   └── extracted/
│       ├── allocation_test.1.sm_120.cubin
│       └── allocation_test.2.sm_120.cubin
├── sass-encoder/
│   ├── sass_analyzer.py
│   └── allocation_test.sass
└── integration/
    ├── allocation_test.cu
    └── allocation_test
```

*The `.so`, executable, extracted cubins, and `.sass` file are generated
outputs. The corresponding source files are the files to edit.*

## 2. What each file does

### `interposer/`

-   **`cuda_interposer.cpp`** --- C++ source for a host-side shared
    library. It intercepts successful CUDA Runtime calls to
    `cudaMalloc()` and `cudaFree()`, calls the original functions using
    `dlsym(RTLD_NEXT, ...)`, and records allocation pointers and
    requested sizes.
-   **`libmvp_interposer.so`** --- Compiled shared library. It is loaded
    into the test application with `LD_PRELOAD`.

### `cubin-parser/`

-   **`elf_sections.py`** --- Small Python ELF64 little-endian parser.
    It reads a cubin's ELF header and section table and prints section
    names, types, sizes, and offsets.
-   **`extracted/`** --- Output directory for cubins extracted from the
    CUDA executable by NVIDIA's `cuobjdump`. In this test, the second
    cubin contains the `set_value` kernel's `.text` section.

### `sass-encoder/`

-   **`sass_analyzer.py`** --- Reads textual SASS disassembly, extracts
    opcodes, counts their frequencies, and groups them into broad
    instruction categories.
-   **`allocation_test.sass`** --- Textual SASS disassembly generated
    from the compiled CUDA executable.

**Note:** The directory is currently named `sass-encoder`, but the
current code is an analyzer, not an assembler or binary instruction
encoder. It does not modify SASS or produce a modified cubin.

### `integration/`

-   **`allocation_test.cu`** --- CUDA test program. It allocates space
    for ten integers, launches `set_value`, writes `42` to the first
    device-array element, copies the result to the host, prints it, and
    frees the allocation.
-   **`allocation_test`** --- Compiled test executable. It is also the
    input used for cubin extraction and SASS disassembly.

## 3. How this MVP differs from the paper

The paper proposes a GPU code-injection defense that combines **write
protection for GPU code pages** with **SASS-level control-flow
instrumentation**. The current MVP has a much narrower scope: it
observes selected runtime calls and inspects compiled GPU binaries. It
does not yet enforce the paper's security protections.

  -----------------------------------------------------------------------
  Area                    Paper                   Current MVP
  ----------------------- ----------------------- -----------------------
  Runtime interposition   Covers CUDA runtime and Intercepts
                          lower-level driver      `cudaMalloc()` and
                          interactions, including `cudaFree()`
                          relevant `ioctl`        
                          operations              

  Allocation information  Uses runtime/driver     Records allocation
                          information to identify pointers and requested
                          GPU code pages          sizes

  Binary processing       More complete cuBIN/ELF Uses `cuobjdump` to
                          processing, including   extract cubins; parses
                          FATBIN and JIT-related  basic ELF64 section
                          paths                   information

  SASS processing         Custom assembler and    Analyzes textual SASS
                          binary instrumentation  output only

  Control-flow protection Instruments unsafe      Not implemented
                          control transfers with  
                          checks                  

  Code-page protection    Removes write           Not implemented
                          permission from GPU     
                          code pages              

  W⊕X enforcement         Enforces the paper's    Not implemented
                          code-page protection    
                          mechanism               
  -----------------------------------------------------------------------

### Implemented in this MVP

-   CUDA Runtime API interposition for `cudaMalloc()` and `cudaFree()`.
-   Tracking of successful allocations and their requested sizes.
-   Execution of a simple CUDA kernel on the Blackwell GPU.
-   Extraction of embedded cubin files using `cuobjdump`.
-   Basic ELF64 section inspection.
-   SASS disassembly and textual instruction counting/categorization.

### Not implemented

-   Complete cuBIN/FATBIN parsing or JIT compilation-path handling.
-   A custom SASS assembler or binary instruction encoder.
-   Rewriting or reassembling GPU binaries.
-   Detection of unsafe indirect control transfers.
-   Injection of control-flow validation instructions.
-   CUDA Driver API or kernel-driver `ioctl` interposition.
-   Identification and write-protection of executable GPU code pages.
-   End-to-end W⊕X enforcement.

**In short:** the paper implements a security defense; this MVP is an
initial runtime-interception and binary-analysis prototype. It should
not be described as preventing GPU code injection.

## 4. Build and run

Run the commands below from the **repository root**. The commands assume
CUDA Toolkit 13.1 is installed at `/usr/local/cuda-13.1`.

### Step 1 --- Build the interposer

``` bash
g++ -std=c++17 -shared -fPIC -pthread \
    -I/usr/local/cuda-13.1/include \
    mvp/interposer/cuda_interposer.cpp \
    -o mvp/interposer/libmvp_interposer.so \
    -ldl
```

### Step 2 --- Compile the CUDA test application

``` bash
nvcc -arch=sm_120 -cudart=shared \
    mvp/integration/allocation_test.cu \
    -o mvp/integration/allocation_test
```

`-arch=sm_120` targets compute capability 12.0. `-cudart=shared` links
the application against the shared CUDA Runtime, which is needed for
this `LD_PRELOAD` interposer setup.

### Step 3 --- Run with the interposer

``` bash
LD_PRELOAD="$PWD/mvp/interposer/libmvp_interposer.so" \
    ./mvp/integration/allocation_test
```

Expected output (the device pointer will vary):

``` text
[MVP] Allocated 40 bytes at 0x...
GPU wrote: 42
[MVP] Freed 40 bytes at 0x...
```

This shows the allocation and free calls being logged while the CUDA
kernel runs and returns the expected value.

### Step 4 --- List embedded cubins

``` bash
cuobjdump --list-elf mvp/integration/allocation_test
```

### Step 5 --- Extract cubins

``` bash
mkdir -p mvp/cubin-parser/extracted
cd mvp/cubin-parser/extracted
cuobjdump --extract-elf all ../../integration/allocation_test
cd ../../..
```

### Step 6 --- Inspect the kernel cubin's ELF sections

``` bash
python3 mvp/cubin-parser/elf_sections.py \
    mvp/cubin-parser/extracted/allocation_test.2.sm_120.cubin
```

The second extracted cubin in the current test contains the `set_value`
kernel's `.text` section.

### Step 7 --- Generate SASS disassembly

``` bash
cuobjdump --dump-sass mvp/integration/allocation_test \
    > mvp/sass-encoder/allocation_test.sass
```

### Step 8 --- Analyze SASS instructions

``` bash
python3 mvp/sass-encoder/sass_analyzer.py \
    mvp/sass-encoder/allocation_test.sass
```

## 5. Tested environment

  Component            Tested configuration
  -------------------- -------------------------------
  GPU                  NVIDIA RTX PRO 5000 Blackwell
  Compute capability   12.0 (`sm_120`)
  Operating system     Ubuntu 26.04.1 LTS
  CPU architecture     x86_64
  Linux kernel         7.0.0-44-generic
  NVIDIA driver        580.196.07
  CUDA Toolkit         13.1
  Nsight Compute       2025.4.1
  Nsight Systems       2025.5.2
  Compute Sanitizer    2025.4.1.0

## 6. Reference

Ramponi et al. (2026). **"Mitigating Code Injection Attacks on Modern
GPUs."** Proceedings of the 2026 ACM SIGSAC Conference on Computer and
Communications Security (CCS '26).

DOI: <https://doi.org/10.1145/3830454.3832680>
