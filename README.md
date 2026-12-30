# DES IP Core

Verilog implementation of the Data Encryption Standard (FIPS 46-3): 64-bit block, encryption and decryption, one Feistel round per clock cycle.

Mini-project for EDA for Circuit. Supervisor: Dr. Bakiri Mohammed.

## Status

| Stage | State |
|---|---|
| RTL | Complete |
| Simulation (Icarus Verilog) | All testbenches pass |
| FPGA (XC7S50) | Synthesis only, not tested on hardware |
| ASIC (IHP SG13G2) | Complete, DRC, LVS and antenna pass |
| Report | [docs/DES_IEEE_report.pdf](docs/DES_IEEE_report.pdf) |

## Layout

- `rtl/`: core (`des_core.v`), key schedule, S-boxes, IP, FP, E, P
- `tb/`: unit testbenches, full-core test, waveform testbench
- `docs/`: specification, roadmap, task schedule, resources, figures
- `fpga/`: self-test wrapper and pins for the Boolean board
- `asic/`: LibreLane configuration and metrics

## Run

Run from the repository root.

```sh
for t in simple sbox key_schedule core; do
  iverilog -o t_$t.vvp tb/tb_des_$t.v rtl/*.v && vvp t_$t.vvp
done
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

## FPGA synthesis

Yosys 0.33, `synth_xilinx`, core and wrapper: 501 LUTs, 166 flip-flops, 9 CARRY4, 3 I/O pins. No place-and-route, timing analysis or board test.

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
