# DES IP Core

Verilog implementation of the Data Encryption Standard (FIPS 46-3): 64-bit block, encryption and decryption, one Feistel round per clock cycle.

Mini-project for EDA for Circuit. Supervisor: Dr. Bakiri Mohammed.

## Status

| Stage | State |
|---|---|
| RTL | Complete |
| Simulation (Icarus Verilog) | All testbenches pass |
| FPGA (XC7S50) | openXC7 PnR complete (160.69 MHz, PASS at 100 MHz), self-test passed on the board (LED0 blinking) |
| ASIC (IHP SG13G2) | Complete, DRC, LVS and antenna pass |
| Report | [docs/DES_IEEE_report.pdf](docs/DES_IEEE_report.pdf) |

## Layout

- `rtl/`: core (`des_core.v`), key schedule, S-boxes, IP, FP, E, P
- `tb/`: unit testbenches, full-core test, waveform testbench
- `docs/`: specification, roadmap, task schedule, resources, figures
- `fpga/`: self-test wrapper and pins for the Boolean board
- `asic/`: LibreLane configuration and metrics
- `py/`: reference vector generator (needs `pip install pycryptodome`)
- `vectors/`: 100 reference test vectors

## Run

Run from the repository root.

```sh
for t in simple sbox key_schedule core; do
  iverilog -o t_$t.vvp tb/tb_des_$t.v rtl/*.v && vvp t_$t.vvp
done
```

Reference vectors:

```sh
python3 py/gen_vectors.py
iverilog -o vec.vvp tb/tb_des_vectors.v rtl/*.v && vvp vec.vvp
```

Waveforms:

```sh
iverilog -o wave.vvp tb/tb_des_wave.v rtl/*.v && vvp wave.vvp
gtkwave des_wave.vcd            # interactive view
python3 docs/plot_wave.py       # figures (needs matplotlib)
```

## Interface

Set `key`, `data_in` and `mode` (0 encrypt, 1 decrypt), then pulse `start` for one cycle. `done` rises after 16 round cycles and stays high until the next `start`. Read `data_out` while `done` is high. Keep `data_in`, `key` and `mode` stable during the `start` pulse.

## Results

20 vectors, each encrypted and decrypted, all correct. Classic vector: key `133457799BBCDFF1`, plaintext `0123456789ABCDEF`, ciphertext `85E813540F0AB405`.

![Encryption waveform](docs/img/wave_encrypt.png)

![Decryption waveform](docs/img/wave_decrypt.png)

## FPGA synthesis and implementation

openXC7 flow (Yosys 0.33 `synth_xilinx -flatten -family xc7` + `nextpnr-xilinx` `0eae9fb` on `xc7s50csga324-1`, `fpga/boolean.xdc`). The self-test passed on the board (LED0 blinking).

- Yosys synthesis: 501 LUTs (LUT2–LUT6), 166 flip-flops, 9 CARRY4, 50 MUXF7, 4 MUXF8, 3 I/O pins (2 IBUF, 1 OBUF), 1 BUFG.
- `nextpnr-xilinx` place-and-route: 581/65200 `SLICE_LUTX` (0%, incl. 80 LUT1), 166/65200 `SLICE_FFX` (0%), 9/8150 `CARRY4` (0%), 54/25450 `SELMUX2_1` (0%), 1/32 `BUFGCTRL` (3%), 3/490 `PAD` (0%), 0 BRAM, 0 DSP.
- Post-route timing: `u_des.clk` max frequency **160.69 MHz (PASS at 100.00 MHz)**; critical path 6.2 ns (0.9 ns logic, 5.3 ns routing).

Reports and logs are in [fpga/results/](fpga/results/) (see [fpga/results/summary.md](fpga/results/summary.md)).

## ASIC

```sh
librelane --pdk ihp-sg13g2 asic/config.json
```

| Metric (20 ns clock, default constraints) | Value |
|---|---|
| Die area | 51,714 µm² |
| Standard-cell area without fill | 29,330 µm² |
| Utilization | 69.6 % |
| Worst setup / hold slack | +10.78 / +0.11 ns |
| Estimated total power | 3.41 mW |

![ASIC layout](docs/img/asic_layout.png)
