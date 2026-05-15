# DSP48A1 — Parameterized Structural Verilog Implementation

A cycle-accurate, fully parameterized structural Verilog model of the Xilinx Spartan-6
**DSP48A1** slice, translated directly from the
[UG389 databook](https://docs.xilinx.com/v/u/en-US/ug389).
All 12 pipeline registers are implemented as instances of a shared `enabled_FF` macro
with configurable width, clock-enable, and synchronous/asynchronous reset.
Functional equivalence is verified across reset behaviour and four OPMODE paths using
a self-checking QuestaSim testbench.

---

## Architecture

The DSP48A1 slice chains five functional stages:

```
A, B, D ──► Pre-Adder/Subtracter ──► 18×18 Multiplier ──► X/Z Mux ──► Post-Adder/Subtracter ──► P
                  (OPMODE[6:4])              (M REG)       (OPMODE[3:0])      (OPMODE[7])
```

Pipeline registers are inserted at every stage boundary. All registers share the same
`enabled_FF` primitive, which resolves to either a synchronous or asynchronous
flip-flop bank depending on the `RSTTYPE` parameter.

### Pipeline register map

| Instance  | Width | Parameter    | Reset signal  | Enable signal |
|-----------|-------|--------------|---------------|---------------|
| OPMODE_REG | 8   | `OPMODEREG`  | `RSTOPMODE`   | `CEOPMODE`    |
| A0_REG    | 18    | `A0REG`      | `RSTA`        | `CEA`         |
| A1_REG    | 18    | `A1REG`      | `RSTA`        | `CEA`         |
| B0_REG    | 18    | `B0REG`      | `RSTB`        | `CEB`         |
| B1_REG    | 18    | `B1REG`      | `RSTB`        | `CEB`         |
| C_REG     | 48    | `CREG`       | `RSTC`        | `CEC`         |
| D_REG     | 18    | `DREG`       | `RSTD`        | `CED`         |
| M_REG     | 36    | `MREG`       | `RSTM`        | `CEM`         |
| P_REG     | 48    | `PREG`       | `RSTP`        | `CEP`         |
| CYI       | 1     | `CARRYINREG` | `RSTCARRYIN`  | `CECARRYIN`   |
| CYO       | 1     | `CARRYOUTREG`| `RSTCARRYIN`  | `CECARRYIN`   |

Setting any register parameter to `0` bypasses that stage (wire-through), matching
the databook behaviour exactly.

---

## Repository Structure

```
.
├── DSP48A1.v          # Top-level DSP48A1 slice + enabled_FF primitive
├── DSP48A1_tb.v       # Self-checking SystemVerilog testbench
├── wave.do            # QuestaSim automation: compile, simulate, waveform setup
└── README.md
```

> **Note:** `enabled_FF` is defined at the bottom of `DSP48A1.v` and is compiled
> in the same `vlog` step as the top module.

---

## Parameters

| Parameter     | Default      | Options                  | Description                                      |
|---------------|--------------|--------------------------|--------------------------------------------------|
| `A0REG`       | `0`          | `0`, `1`                 | First A pipeline register                        |
| `A1REG`       | `1`          | `0`, `1`                 | Second A pipeline register (post pre-adder)      |
| `B0REG`       | `0`          | `0`, `1`                 | First B pipeline register                        |
| `B1REG`       | `1`          | `0`, `1`                 | Second B pipeline register (post pre-adder)      |
| `CREG`        | `1`          | `0`, `1`                 | C input pipeline register                        |
| `DREG`        | `1`          | `0`, `1`                 | D input pipeline register                        |
| `MREG`        | `1`          | `0`, `1`                 | Multiplier output register                       |
| `PREG`        | `1`          | `0`, `1`                 | Post-adder output register (controls PCOUT too)  |
| `CARRYINREG`  | `1`          | `0`, `1`                 | Carry-in pipeline register                       |
| `CARRYOUTREG` | `1`          | `0`, `1`                 | Carry-out pipeline register (controls CARRYOUT and CARRYOUTF) |
| `OPMODEREG`   | `1`          | `0`, `1`                 | OPMODE input pipeline register                   |
| `CARRYINSEL`  | `"OPMODE5"`  | `"OPMODE5"`, `"CARRYIN"` | Carry-in source selection                        |
| `B_INPUT`     | `"DIRECT"`   | `"DIRECT"`, `"CASCADE"`  | B port source: parallel input or BCIN cascade    |
| `RSTTYPE`     | `"SYNC"`     | `"SYNC"`, `"ASYNC"`      | Reset type for all registers                     |

---

## OPMODE Quick Reference

| Bits       | Function                                                    |
|------------|-------------------------------------------------------------|
| `[1:0]`    | X mux: `00`=0, `01`=Multiplier, `10`=P, `11`=D:A:B concat |
| `[3:2]`    | Z mux: `00`=0, `01`=PCIN, `10`=P, `11`=C                  |
| `[4]`      | Pre-adder enable: `1`=use pre-adder, `0`=bypass            |
| `[5]`      | User carry-in bit (when `CARRYINSEL = "OPMODE5"`)           |
| `[6]`      | Pre-adder mode: `0`=D+B, `1`=D−B                           |
| `[7]`      | Post-adder mode: `0`=Z+(X+CIN), `1`=Z−(X+CIN)             |

---

## Simulation — QuestaSim

The included `wave.do` script compiles all sources, launches simulation, and
configures the waveform window with labelled dividers for clock, resets, clock
enables, OPMODE, inputs, and output comparisons.

```tcl
# From the QuestaSim transcript, or run via:
do wave.do
```

What the script does, step by step:

1. `quit -sim` — closes any active simulation
2. `vlib work` — creates the work library
3. `vlog enabled_FF.v top_module.v DSP48A1_tb.v` — compiles RTL and testbench
4. `vsim work.DSP48A1_tb` — elaborates the testbench
5. Adds all signals to the wave window with dividers and appropriate radixes
6. `run -all` — runs until `$stop`

---

## Verification

The testbench instantiates the DUT with default parameters
(`A0REG=0, A1REG=1, B0REG=0, B1REG=1`, all others `=1`,
`CARRYINSEL="OPMODE5"`, `B_INPUT="DIRECT"`, `RSTTYPE="SYNC"`)
and steps through five directed test cases. Each case drives known inputs,
waits the correct number of clock edges for the pipeline to drain, then compares
all outputs against hand-calculated expected values using `!==`. A mismatch
triggers `$display("Error!")` followed by `$stop`.

| Test | OPMODE       | Operation verified                                      |
|------|--------------|---------------------------------------------------------|
| 2.1  | (all RSTs)   | Synchronous reset clears P, M, BCOUT, CARRYOUT, PCOUT  |
| 2.2  | `8'b11011101`| Post-subtract with pre-subtract: Z−(X+CIN), D−B path   |
| 2.3  | `8'b00010000`| Pre-adder enabled, X=0 → P stays zero, M reflects D+B  |
| 2.4  | `8'b00001010`| P-feedback accumulator (X=P, Z=0)                      |
| 2.5  | `8'b10100111`| PCIN cascade input with post-subtract and carry-out     |

A `$monitor` statement prints OPMODE, all data inputs, and all outputs on every
change throughout the run, providing a continuous log alongside the waveform.

---

## Reference

Xilinx UG389 (v1.2) — *Spartan-6 FPGA DSP48A1 Slice User Guide*, May 2014.
