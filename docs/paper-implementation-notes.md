# Research Paper — Implementation Architecture

## 1. Objective

The paper proposes cuDEP, a mechanism for mitigating
code-injection attacks on NVIDIA GPUs.

It combines memory write protection with SASS-level
control-flow instrumentation.

## 2. Main Components

The prototype contains three main components.

### 2.1 Interposer

The interposer is a runtime plugin that:

- Uses LD_PRELOAD.
- Intercepts selected CUDA Runtime API functions.
- Intercepts selected CUDA Driver API functions.
- Observes relevant driver ioctl operations.
- Tracks executable GPU allocations and addresses.
- Implements non-writable permissions for code pages.

### 2.2 cuBIN Parser and Instrumenter

This component:

- Parses cuBIN ELF objects.
- Handles compressed FATBINs.
- JIT-compiles PTX when required.
- Examines SASS instructions.
- Identifies potentially unsafe indirect control transfers.
- Inserts cuDEP security checks.

### 2.3 Custom Assembler

This component generates binary encodings for the
SASS instructions required by the instrumentation.

Architecture-specific instruction encodings must be considered.

## 3. Runtime Information Collection

The paper describes interception of CUDA Runtime and
Driver API operations.

It also intercepts relevant driver ioctl operations
to obtain memory allocation information and addresses.

Both API layers are important because Runtime API
operations are layered over Driver API operations.

## 4. Code Page Protection

The paper identifies GPU memory pages containing executable code.

Immediately before kernel launch, it removes write permission
from the corresponding mappings.

The described process uses:

1. cuMemUnmap()
2. cuMemMap() without write permission

This is intended to prevent modification of protected
GPU code pages.

## 5. SASS Instrumentation

The paper also instruments potentially unsafe indirect
control-flow operations.

This includes selected return instructions whose targets
may be attacker-controlled.

The instrumentation performs checks before allowing
execution to continue.

## 6. Important Experimental Limitation

The paper reports executable allocation indices that
depend on GPU architecture and CUDA Runtime version.

The allocation indices reported for the paper's Blackwell
GB10 system must not be assumed to apply to our
RTX PRO 5000 workstation.

Our system requires independent investigation.

## 7. Our Experimental Platform

GPU: NVIDIA RTX PRO 5000 Blackwell
Compute Capability: 12.0
CUDA Toolkit: 13.1
NVIDIA Driver: 580.196.07
Operating System: Ubuntu 26.04.1 LTS

## 8. Planned Implementation Order

1. Understand LD_PRELOAD.
2. Build a basic shared library.
3. Test harmless function interception.
4. Study CUDA Driver API memory management.
5. Investigate executable GPU allocations.
6. Implement and validate code-page write protection.
7. Study and investigate SASS instrumentation.
