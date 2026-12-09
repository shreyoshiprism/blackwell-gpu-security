# Mitigating Code Injection Attacks on Modern GPUs

## Project Objective

This project investigates a defensive approach to mitigating code injection
attacks on modern NVIDIA GPUs.

The implementation is based on the research paper:

"Mitigating Code Injection Attacks on Modern GPUs"

The main objective is to understand and implement a GPU security interposer
that helps prevent unauthorized modification and execution of GPU code.

## Experimental Platform

- GPU: NVIDIA RTX PRO 5000 Blackwell
- GPU Architecture: Blackwell
- Compute Capability: 12.0
- CUDA Toolkit: 13.1
- NVIDIA Driver: 580.196.07
- Operating System: Ubuntu 26.04.1 LTS

Detailed configuration is documented in:
environment/system-info.txt

## Project Approach

1. Understand the GPU architecture and CUDA execution model.
2. Study GPU memory management and virtual memory permissions.
3. Understand the research paper's proposed protection mechanisms.
4. Examine CUDA Runtime and Driver API behaviour.
5. Develop the defensive interposer.
6. Test and evaluate the implementation using controlled experiments.

## Repository Structure

- docs/: Research notes, architecture explanations and project documentation.
- environment/: Workstation and software configuration.
- experiments/: CUDA tests and implementation experiments.

## Current Progress

- [x] Remote Linux workstation configured.
- [x] CUDA compiler verified.
- [x] Blackwell GPU detected.
- [x] Initial CUDA kernel compiled and executed.
- [x] System configuration documented.
- [ ] GPU architecture study.
- [ ] Research paper implementation analysis.
- [ ] Interposer implementation.
- [ ] Security testing and evaluation.
