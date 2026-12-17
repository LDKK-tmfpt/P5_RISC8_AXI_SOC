# RISC-8 AXI4-Lite & APB System-on-Chip (Sky130 RTL-to-GDSII)

![Process](https://img.shields.io/badge/PDK-SkyWater%20130nm%20(Sky130A)-blue)
![Clock](https://img.shields.io/badge/Clock-100%20MHz%20Signoff%20Clean-brightgreen)
![Verification](https://img.shields.io/badge/Verification-8%2F8%20Checks%20Passed-success)
![Signoff](https://img.shields.io/badge/DRC%20%7C%20LVS%20%7C%20Antenna-0%20Errors-brightgreen)

A complete 8-bit RISC System-on-Chip (SoC) integrating a 5-stage pipelined processor, an AMBA AXI4-Lite interconnect, an AXI-to-APB bridge, and mixed-signal/digital peripherals. The design is verified end-to-end in both RTL and Post-Layout Gate-Level Simulation (GLS) and hardened through a full RTL-to-GDSII physical implementation flow on the **SkyWater 130nm (`sky130A`)** open-source PDK at **100 MHz**.

---

## 1. System Architecture & Memory Map

To optimize routing congestion, gate area, and timing closure, the SoC partitions high-speed/real-time modules onto an **AXI4-Lite** system bus and low-power serial/I/O peripherals onto an **APB** peripheral sub-bus:

* **CPU Core (`risc8_pipe`):** 5-stage Harvard pipeline (`IF`, `ID`, `EX`, `MEM`, `WB`) featuring `EX/MEM` and `MEM/WB` data forwarding, load-use hazard stalling, and branch flush logic, fetching 16-bit instructions from a `256 × 16` `prog_rom`.
* **AXI4-Lite Master & Interconnect (`axil_master`, `axil_interconnect`):** Translates CPU `LD/ST` operations into 5-channel AXI4-Lite transactions (`AW`, `W`, `B`, `AR`, `R`) with address decoding across 4 slaves and automatic `DECERR` (`2'b11`) fault reporting for unmapped addresses.
* **APB Subsystem (`axil2apb`):** Two-phase (`SETUP` / `ACCESS`) non-pipelined protocol bridge connecting `apb_gpio` and `apb_uart`.

### Address Space Allocation

| Peripheral | Bus Protocol | Address Range | Key Features |
| :--- | :--- | :--- | :--- |
| **`axil_ram`** | AXI4-Lite | `0x00 – 0x0F` | 16-byte on-chip scratchpad Data RAM |
| **`axil_adc`** | AXI4-Lite | `0x10 – 0x13` | 8-bit Successive Approximation Register (SAR) ADC + Binary-to-BCD converter |
| **`axil_timer`** | AXI4-Lite | `0x30 – 0x3A` | General-Purpose Timer, programmable PWM generator, and rising-edge Input Capture with IRQ |
| **`apb_gpio`** | APB | `0xE0` | 8-bit General-Purpose Output port (`gpio_out[7:0]`) |
| **`apb_uart`** | APB | `0xF0, 0xF4, 0xF8` | Full-duplex UART transceiver (`115,200 bps` @ `100 MHz`, `CLKS_PER_BIT = 868`) |

---

## 2. Repository Structure

```text
p5-risc8-axi-soc/
├── src/                # Synthesizable Verilog RTL (CPU, AXI4-Lite, APB, SAR ADC, Timer, UART)
├── tb/                 # Self-checking verification testbench (tb_soc.v) & AMBA protocol checkers
├── constraints/        # Synopsys Design Constraints (risc8_soc_top.sdc for 100 MHz)
├── scripts/            # Simulation, synthesis, and layout automation scripts
├── config.json         # LibreLane / OpenLane RTL-to-GDSII configuration (Sky130A)
├── p5_waves.gtkw       # Pre-configured GTKWave signal layout (AXI -> APB -> ADC -> PWM)
├── Makefile            # One-command simulation, waveform, synthesis, and GDSII targets
└── README.md           # Project documentation and signoff report
```

---

## 3. Quick Start & Makefile Commands

| Command | Description |
| :--- | :--- |
| `make sim` | Run RTL behavioral simulation (`100 MHz`), dump `tb_soc.vcd`, and print the 8-test verification scorecard & pipeline CPI telemetry. |
| `make wave` | Open **GTKWave** with `p5_waves.gtkw` organized by AXI4-Lite, APB, SAR ADC/PWM, and CPU pipeline signals. |
| `make layout` | Run the full 80-stage RTL-to-GDSII flow (Yosys Synthesis, OpenROAD Place & Route, Magic DRC, Netgen LVS). |
| `make gds` | Launch **KLayout** with Sky130 layer colors (`sky130A.lyp`) to inspect the final `risc8_soc_top.gds` layout (supports `2.5D View`). |
| `make gls` | Execute Post-Layout **Gate-Level Simulation** on the synthesized Sky130 netlist (`risc8_soc_top.nl.v`) at `100 MHz` and `115,200 bps`. |
| `make schematic` | Generate and view the post-synthesis structural schematic (`soc_schematic.svg`). |

---

## 4. Functional Verification & Pipeline Telemetry

The self-checking testbench (`tb/tb_soc.v`) validates end-to-end closed-loop SoC operation and AMBA bus compliance with **0 protocol errors**:

* **End-to-End Test Cases (8/8 Passed):**
  * **`TC-01` System Boot & UART TX:** Verifies CPU boot sequence and `"OK"` banner transmission with valid stop bit.
  * **`TC-02` SAR ADC Conversion (`0.625 V`):** Validates 8-step binary-search SAR convergence and UART readout `"625mV"`.
  * **`TC-03` APB GPIO Mirroring:** Confirms `gpio_out` outputs the converted ADC code `0xA0` (`160` decimal).
  * **`TC-04` Initial Timer PWM (`25%`):** Measures `pwm_out` high/low periods (`128` high clocks / `384` low clocks).
  * **`TC-05` Timer Input Capture & IRQ:** Verifies rising-edge detection on `cap_in` asserts `timer_irq`.
  * **`TC-06` Closed-Loop UART RX Control:** Sends byte `0x80` over `uart_rx` to dynamically reconfigure PWM duty cycle to `50%` (`256H / 256L`).
  * **`TC-07` Analog Step Response (`0.300 V`):** Verifies dynamic input tracking, updating UART readout to `"296mV"` and `gpio_out` to `0x4C` (`76`).
  * **`TC-08` Fault & Exception Watchdog:** Confirms `bus_err = 0`, `halted = 0`, and `0` UART framing errors across the entire run.
* **AMBA Bus Compliance:** `664` AXI4-Lite transfers (`56` writes, `608` reads) and `552` APB transfers completed with `0` protocol violations.
* **Pipeline Efficiency:** `1,956` instructions retired in `6,075` cycles (**`CPI = 3.10`**), broken down into `2,432` bus-wait polling cycles (`freeze`), `546` branch flushes, and `592` data-hazard stalls.

---

## 5. Physical Implementation & 100 MHz Timing Closure

In the initial baseline layout (`FP_CORE_UTIL = 50%`, default synthesis), setup timing at the worst-case slow corner (`max_ss_100C_1v60`) showed a `-1.304 ns` slack violation. Tuning synthesis to `DELAY 4`, reducing core utilization to `35%`, and limiting max wire length to `150 µm` achieved full **100 MHz timing closure** across all PVT corners:

| Metric | Baseline Run | Optimized Signoff Run | Status |
| :--- | :--- | :--- | :--- |
| **Target Clock Frequency** | `100 MHz` (`10.0 ns`) | `100 MHz` (`10.0 ns`) | Met |
| **Setup WNS (`max_ss_100C_1v60`)** | `-1.304 ns` | **`0.000 ns`** | **Signoff Clean** |
| **Hold WNS (All PVT Corners)** | `0.000 ns` | **`0.000 ns`** | **Signoff Clean** |
| **Die Area (`µm²`)** | `109,076 µm²` | `149,872 µm²` (`~387 × 387 µm`) | `35%` Core Util |
| **Magic DRC / Netgen LVS / Antenna** | Clean | **`0` / `0` / `0` Errors** | **Signoff Clean** |
| **Post-Layout GLS (`115,200 bps`)** | — | **`8/8 PASS` (`0` X-glitches)** | **Matched RTL** |

---

## 6. Visual Artifacts *(Optional)*

> Upload screenshots to a `docs/` folder in this repository to display them directly here:
> * `docs/waveform.png` — GTKWave AXI4-Lite, APB, SAR ADC & PWM waveform proof
> * `docs/scorecard.png` — 8/8 Verification Scorecard & CPI telemetry
> * `docs/schematic.png` — Post-synthesis structural schematic
> * `docs/layout_gdsii.png` — Final Sky130 GDSII layout in KLayout

---

## Author

* **Hoàng Ngọc Long** (`SE204586`) — Semiconductor IC Design, FPT University Ho Chi Minh City
