# Hardware Binary Search & Bit-Counting Accelerators (SystemVerilog / FPGA)

Two algorithmic hardware accelerators—a 32-element **Binary Search** engine and an 8-bit **Bit-Counting** circuit—implemented in SystemVerilog for the **Intel DE1-SoC (Cyclone V)** FPGA. Both algorithms are partitioned into dedicated FSM controllers and datapaths derived from ASMD charts, sharing a single-clock-domain top-level architecture with `SW[9]` mode selection and 2-flip-flop metastability synchronizers on asynchronous button inputs.

## Key Features
* **Binary Search Accelerator (`bs`, `bs_control`, `bs_datapath`):** Searches a sorted 32x8 single-port Quartus IP RAM (`my_array.mif`) using `min`, `max`, and `mid` pointers. Includes an `S_load` wait state to account for 1-cycle RAM read latency, latches the target value at start to prevent mid-search input corruption, and uses status-signal edge detection (`low_gt_high`, `A_eq_add`, `A_lt_add`) to terminate cleanly on misses.
* **Bit-Counting Accelerator (`bit_counting`, `bit_counting_controller`, `bit_counting_datapath`):** Counts the number of `1` bits in an 8-bit input via a 3-state FSM (`S1` Idle, `S2` Counting, `S3` Done) and right-shifting datapath, latching the input in `S1` so mid-computation switch changes do not alter the result.
* **Metastability Protection (`meta_stability`):** Dual 2-FF synchronizers on the asynchronous `start` (`KEY[3]`) and `reset` (`KEY[0]`) push buttons.
* **Hardware UI:** Outputs results to `HEX1`–`HEX0` and asserts `LEDR[9]` (`done`) and `LEDR[0]` (`found` in binary search mode).

## System Architecture

![Top-Level Block Diagram](docs/block_diagram.png)

### Binary Search ASMD Chart
![Binary Search ASMD Chart](docs/asmd_binary_serach.png)

### Hardware I/O Mapping (`DE1-SoC`)
| Signal | Pin / Resource | Direction | Description |
| :--- | :--- | :--- | :--- |
| `clk` | `CLOCK_50` | Input | 50 MHz system clock |
| `toggle` | `SW[9]` | Input | Algorithm select (`1` = Binary Search, `0` = Bit Counting) |
| `num` | `SW[7:0]` | Input | 8-bit target value (Binary Search) or input byte (Bit Counting) |
| `start` | `KEY[3]` | Input | Synchronized start signal (must be released to exit `Done` state) |
| `reset` | `KEY[0]` | Input | Synchronized reset signal |
| `done` | `LEDR[9]` | Output | Asserted when computation/search completes |
| `found` | `LEDR[0]` | Output | Asserted when target is found in RAM (Binary Search mode) |
| `HEX1`–`HEX0` | On-board 7-Seg | Output | Displays RAM address (`HEX1`–`HEX0`) or bit count (`HEX0`) |

## Verification (ModelSim)

Both accelerators were verified in ModelSim using waveform analysis and automated console-display testbenches:

* **Bit-Counting (`bit_counting_tb`):** Verified bit counts from `0` to `8`, immunity to mid-computation input changes (`11110000` changed to `00000000` mid-run still outputs `4`), holding `done` while `start` remains pressed, and mid-computation reset.
  ![Bit-Counting Waveform and Testbench Output](docs/bit_counting_verification.png)

* **Binary Search (`bs_tb`):** Exhaustively verified all 32 RAM addresses (`0`–`31`), out-of-bounds miss handling (`50` → `found: 0`), immunity to mid-search input changes, `start`-hold behavior in `S_done`, and reset behavior.
  ![Binary Search Testbench Output](docs/binary_serach_verification.png)

## Synthesis Results (Quartus Prime)
| Resource | Usage |
| :--- | :--- |
| **Target Device** | Cyclone V (`5CGXFC7C7F23C8`) |
| **Logic Utilization (ALMs)** | 52 / 56,480 (< 1 %) |
| **Total Registers** | 54 |
| **Total Block Memory Bits** | 256 / 7,024,640 (< 1 %) |
| **Total Pins** | 67 / 268 (25 %) |

## Repository Structure
```text
├── rtl/    # Synthesizable SystemVerilog modules (DE1_SoC, bs*, bit_counting*, meta_stability, seg7, RAM)
├── tb/     # ModelSim testbenches (bit_counting_tb.sv, bs_tb.sv) and .do scripts
└── docs/   # Top-level block diagram, ASMD chart, and ModelSim verification results
