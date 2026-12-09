# SIMICS_Project: two RV32I cores in Intel Simics

Course project for CI-0120 Computer Architecture (University of Costa Rica, second semester 2026).
We implemented two RISC-V RV32I processor models on Intel Simics:

- **`rv32-atomic`**: single-cycle core. Each call to `execute()` fetches, decodes, executes and writes back one full instruction.
- **`rv32-pipeline`**: four-stage pipelined core (IF, ID, EX and WB), with pipeline registers, forwarding from EX/WB to EX, and a two-cycle flush on taken branches and jumps.

Both cores support the same subset of 30 instructions: R-type and I-type arithmetic and logic, `lui`, `auipc`, the six conditional branches, `jal`, `jalr`, and `ebreak` to end the program. Given the same program, both cores leave exactly the same register state; only the cycle count changes.

## Language

The source code comments, the test programs and both reports are written in **Spanish**, because the course is taught in Spanish at the University of Costa Rica. This README is in English so the project is easier to follow for a wider audience.

## What this repository does not include

The models are built on top of Intel Simics' **`cosim-*` framework** (`cosim-core.c`, `cosim-cycle.c`, etc.) and on the course template (`rv32-core.c`, `rv32-helpers.c`, `module_load.py`, the `.simics` scripts and the build files). That material is owned by Intel and distributed under its license, so it is **not included here**. This repository only contains the code and tests we wrote, so it does not build on its own: it has to be copied into a Simics project created from the course template.

The `all-instructions.txt` test program is not included either, because it was provided by the professor.

## Contents

```
modules/
  rv32-atomic/
    rv32-atomic.c            decoding and execute() for the single-cycle core
    txt_loader.py            RV32I assembler -> machine code
  rv32-pipeline/
    rv32-pipeline.c          the four stages, forwarding, flush and execute()
    rv32-core-pipeline.h     pipeline registers (what we added to rv32-core.h)
    txt_loader.py            same assembler
targets/rv32i/programs/      test programs, with expected values in comments
run-tests.ps1                runs every test on both cores and compares the results
informes/
  etapa1-investigacion-riscv.pdf   Stage 1: research on RISC-V and RV32I
  etapa2-informe-final.pdf         Stage 2: designs, verification plan and results
```

`rv32-atomic.c` and `rv32-pipeline.c` are missing the `rv32_disassemble()` function, which comes from the template; to build, add it back at the end of each file.

## How to use it

1. Create a Simics project from the course's `rv32` template.
2. Copy `modules/` and `targets/rv32i/programs/` over the project. For the pipelined core, add the contents of `rv32-core-pipeline.h` to `rv32-core.h`.
3. Build and run the tests from the project root:

```powershell
powershell -ExecutionPolicy Bypass -File .\run-tests.ps1
```

To see a program's machine code without opening Simics:

```
python modules/rv32-atomic/txt_loader.py targets/rv32i/programs/mixed-stress.txt
```

## Results

All 8 included tests pass on both cores. On the pipeline, the cycle count follows `cycles = steps + 3 + 2 × taken branches/jumps`.

| Program | Final pc | Steps | Cycles (single-cycle) | Cycles (pipeline) |
|---|---|---|---|---|
| pipeline-nodep | 0x3c | 16 | 16 | 19 |
| single-cycle-u | 0x38 | 15 | 15 | 18 |
| single-cycle-i | 0x4c | 20 | 20 | 23 |
| single-cycle-r | 0x40 | 17 | 17 | 20 |
| single-cycle-b | 0x7c | 30 | 30 | 49 |
| single-cycle-j | 0x70 | 19 | 19 | 38 |
| mixed-stress | 0xe0 | 117 | 117 | 184 |
| illegal-end | 0x0c | 3 | 3 | 7 |

## Authors and credits

- **Isaías Alfaro** ([@IsaiasAlfa](https://github.com/IsaiasAlfa)): the full pipelined core, the Python assembler (`txt_loader.py`), the U, B and J instructions of the single-cycle core, the modular refactoring of the single-cycle core, and the stress test (`mixed-stress.txt`).
- **Gabriel Bermúdez Vásquez** ([@rabixRos25](https://github.com/rabixRos25)): in the single-cycle core, instruction fetch, `addi`, `ebreak`, and the R-type and I-type instructions, along with their tests (`single-cycle-r.txt` and `single-cycle-i.txt`).

Course professor: Leonardo Villalobos Arias.

Claude (Anthropic) was used during development for explanations, code review, test program design and report drafting; we wrote the core code ourselves. The details are in the AI-use annex of each report.
