# SECDED ECC Memory

## Overview
This project implements a SECDED(Single Error Correction Double Error Detection) scheme based on **Hamming Code**(SEC) along with one overall parity bit, constituting (DED). For a given 32-bit of data to get stored, it requires 7bits of additional parity bits for SECDED, therefore totalling to 39bit of **codeword** (data+parity bits). 

On reading data back from memory, the error location **syndrome** is computed if present. Using this syndrome bit along with overall parity of codeword(39-bits), we can decide if it is single-bit-error or double-bit-error. Single bit errors are corrected and flagged as data moves out of ecc-memory subsystem while double bit errors are only flagged. This SECDED scheme fails for 3 or more number of bit flips. A fault-injection block is built into the datapath so that corruption can be deliberately introduced to simulate the correction and detection logic.

### Features
- **SECDED protection**: Hamming-based SEC with one overall parity bit for DED
- **Integrated memory**: Memory stores 7bit of additional parity bits for every 32bits of data
- **Fault injection**: Configurable single or double bit corruption at chosen codeword positions for verification
- **Status flags**: `single_bit_flag` (detected and corrected) and `double_bit_flag` (detected, uncorrectable), plus `syndrome` giving location of faulty bit

---

## Repository Structure
```text
ECC/
│
├── ECC.tcl
├── readme.md
│
├── ECC.srcs/
│   │
│   ├── sim_1/
│   │   └── new/
│   │       └── top_tb.v
│   │
│   └── sources_1/
│       └── new/
│           ├── top_module.v
│           ├── encoder.v
│           ├── memory.v
│           ├── fault_injector.v
│           └── decoder.v
│
└── files/
    ├── -------
    └── -------
```

---

## Recreating the Vivado Project

The project can be regenerated from a Tcl script instead of committing the full Vivado project tree.

To generate the script (run once, from the Vivado Tcl console with the project open):
```tcl
write_project_tcl -force ECC.tcl
```

**To recreate the project** from the script:
```tcl
cd <path_to_repository>
source ECC.tcl
```

This rebuilds the project, re-adds all design and simulation sources, and restores project settings. After sourcing, set `top_tb` as the simulation top.

---

## ECC in Memory

Memory cells are vulnerable to bit flips - due to radiation, charge leakage, etc. So memory with stored bits is silent and does not tell whether data was changed or not
to catch and repair such flips, redundancy(extra parity bits) must be added at write time and checked at read time.

A single **parity bit** can only *detect* an odd number of bit errors — it cannot say *which* bit flipped. To locate the error, more check bits are needed. This is what a **Hamming code** does: it introduces the parity bits within the data at positions of power of 2. These bits act like simple binary search check and pinpoint the exact location of faulty bit- **syndrome** - either the data bit or faulty bit itself. A **zero syndrome** means zero error or even number of errors(which may go undetected using only Hamming code); a **non-zero syndrome** therefore means odd number of errors.

**Overall parity bit** is added for detecting double bit errors:

- Non-zero syndrome **and** overall parity fails → an odd number of errors → **single-bit error**(our case)
- Non-zero syndrome **but** overall parity passes → an even number of errors → **double-bit error**(uncorrectable)

This is why we have both the Hamming parity bits (to locate) and the overall parity bit (to distinguish single from double)

---

## Codeword Construction

A 32-bit data word along with 7 check bits, giving a 39-bit codeword:

- **6 Hamming parity bits** (P1–P6) occupy the power-of-two positions 1, 2, 4, 8, 16, 32.
- **1 overall parity bit** (P0) covers the whole word at position 0
- **32 data bits** (D1–D32) at remaining positions


39-bit codeword stored in memory: `[39:8]` = data, `[7:1]` = parity, with bit `[1]` = overall parity bit

<div style="text-align:center; padding:10px auto;">
  <img src="files/codeword.png" alt="ECC codeword layout" width="500"/>
</div>


## Implementation Details

### Modules

| Module | Description |
| :--- | :--- |
| `top_module` | Top-level. Instantiates and wires encoder → memory → fault_injector → decoder. |
| `encoder` | Combinational. Generates the 6 Hamming parity bits and the overall parity bit from 32-bit data, outputs the 39-bit codeword. |
| `memory` | Sequential. 256 × 39-bit array with synchronous write and read; read data appears one clock after the address is presented. |
| `fault_injector` | Combinational. XORs the codeword with a bit mask to flip one or two bits at chosen positions. |
| `decoder` | Combinational. Recomputes the syndrome, corrects a single-bit error, detects a double-bit error, outputs corrected 32-bit data and raises status flags. |

<div style="text-align: center; background-color: white; padding: 20px; border-radius: 8px;">
  <img src="files/ecc_top_module_vertical_color.svg" alt="datapath" width="600"/>
</div>

### Syndrome and Correction

| Syndrome | Overall parity | Interpretation | Action |
| :--- | :--- | :--- | :--- |
| zero | pass | no error | data passed through unchanged |
| non-zero | fail | single-bit error | correct bit at syndrome position |
| non-zero | pass | double-bit error | flag uncorrectable, leave data as it is |
| zero | fail | error in overall parity bit itself | data is already correct |


## Verification

### Testbench Structure

The testbench writes a known word, then reads it back under three conditions: no fault, an injected single-bit fault, and an injected double-bit fault. Because the injected positions are known, the expected correction/detection behavior is predictable and can be checked directly against the decoder outputs and flags, on simulation.

### Simulation Results

Simulated with the a sample word `0xA5A5A5A5`:


![Simulation waveform](files/simulation_results.png)
- **No fault** — data reads back as `0xA5A5A5A5`, both flags low, syndrome 0.
- **Single-bit fault** — the injected flip is corrected, so data reads back as the original `0xA5A5A5A5` with `single_bit_flag` high and the syndrome pointing at the corrupted position. Observation- after correction the data matches what was written, so no change after reading back at decoder end.
- **Double-bit fault** — the two errors are detected but not correctable, so `double_bit_flag` goes high and the data is corrupted(first two bits changed) and left unchanged by design.

---

## References

1. https://medium.com/swlh/hamming-code-generation-correction-with-explanations-using-c-codes-38e700493280
2. https://www.techtarget.com/whatis/definition/Hamming-code