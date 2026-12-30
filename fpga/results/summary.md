# FPGA Implementation Summary

Target device: **Spartan-7 `xc7s50csga324-1`** (Real Digital Boolean board pinout in `fpga/boolean.xdc`).
Top module: `des_top_boolean` (`fpga/des_top_boolean.v` + `rtl/*.v`).

> **Note:** No physical FPGA board is available. Nothing in this directory was programmed onto or tested on hardware.

## Toolchain

Vivado is not installed on this host, so the open-source openXC7 flow was used:

- **Icarus Verilog**: `12.0 (stable)` (apt `12.0-2build2`)
- **Yosys**: `0.33 (git sha1 2584903a060)` (apt `0.33-5build2`)
- **nextpnr-xilinx**: `Version 0eae9fb` (from `FPGAwars/tools-openxc7` release `2026-09-24`, chipdb `xc7s50csga324.bin`)

## Exact Commands Used

### 1. Simulation (Icarus Verilog)

```sh
mkdir -p fpga/results/sim && for tb in tb/*.v; do
  name=$(basename "$tb" .v)
  {
    echo "$ iverilog -o /tmp/${name}.vvp $tb rtl/*.v && vvp /tmp/${name}.vvp"
    iverilog -o "/tmp/${name}.vvp" "$tb" rtl/*.v 2>&1 && vvp "/tmp/${name}.vvp" 2>&1
    echo "EXIT=$?"
  } | tee "fpga/results/sim/${name}.log"
done
```

Logs saved under `fpga/results/sim/`:
- `tb_des_core.log` — PASS (20 encrypt + 20 decrypt tests correct)
- `tb_des_key_schedule.log` — PASS (all 16 encrypt + 16 decrypt subkeys correct)
- `tb_des_sbox.log` — PASS
- `tb_des_simple.log` — PASS
- `tb_des_wave.log` — PASS (encrypt/decrypt output matches classic vector)

### 2. Synthesis (Yosys)

```sh
yosys -l fpga/results/yosys_synth.log -p "read_verilog fpga/des_top_boolean.v rtl/*.v; synth_xilinx -flatten -family xc7 -top des_top_boolean; stat; write_json fpga/results/des_top_boolean.json"
```

### 3. Place and Route (nextpnr-xilinx)

```sh
/home/antigravity/tools-openxc7/bin/nextpnr-xilinx \
  --chipdb /home/antigravity/tools-openxc7/xc7s50csga324.bin \
  --xdc fpga/boolean.xdc \
  --json fpga/results/des_top_boolean.json \
  --fasm fpga/results/des_top_boolean.fasm \
  --report fpga/results/nextpnr_report.json \
  --log fpga/results/nextpnr_xilinx.log
```

## Results

### Yosys Synthesis (`fpga/results/yosys_synth.log`)

- **LUTs (LUT2–LUT6)**: 501 (165 LUT2, 85 LUT3, 23 LUT4, 12 LUT5, 216 LUT6)
- **Flip-flops**: 166 (137 FDCE, 1 FDPE, 28 FDRE)
- **CARRY4**: 9
- **MUXF7 / MUXF8**: 50 / 4
- **BUFG / IBUF / OBUF**: 1 / 2 / 1
- **INV**: 3

### nextpnr-xilinx Place & Route (`fpga/results/nextpnr_xilinx.log`, `fpga/results/nextpnr_report.json`)

- **SLICE_LUTX**: 581 / 65200 (0%) — packed from 80 LUT1, 165 LUT2, 85 LUT3, 23 LUT4, 12 LUT5, 216 LUT6
- **SLICE_FFX**: 166 / 65200 (0%) — packed from 137 FDCE, 1 FDPE, 28 FDRE
- **CARRY4**: 9 / 8150 (0%)
- **SELMUX2_1**: 54 / 25450 (0%) — packed from 50 MUXF7, 4 MUXF8
- **BUFGCTRL**: 1 / 32 (3%)
- **PAD**: 3 / 490 (0%) (`IOB33_INBUF_EN`: 2, `IOB33_OUTBUF`: 1)
- **DSP48E1 / RAMB18E1 / RAMB36E1**: 0 / 0 / 0
- **Pin constraints applied**: `clk` → `IOB_X0Y74` (`F14`), `btn_rst` → `IOB_X1Y54` (`J2`), `led` → `IOB_X1Y57` (`G1`)
- **Clock constraint**: `100.00 MHz` (10.000 ns period) propagated to `u_des.clk`
- **Post-route max frequency**: **160.69 MHz (PASS at 100.00 MHz)**
- **Critical path delay**: 6.2 ns (0.9 ns logic, 5.3 ns routing)

## Files in `fpga/results/`

- `summary.md` — this summary
- `yosys_synth.log` — Yosys synthesis log
- `des_top_boolean.json` — Yosys synthesized netlist
- `nextpnr_xilinx.log` — nextpnr-xilinx place-and-route and timing log
- `nextpnr_report.json` — nextpnr-xilinx JSON utilization and fmax report
- `des_top_boolean.fasm` — generated FASM configuration file
- `sim/*.log` — Icarus Verilog testbench logs
