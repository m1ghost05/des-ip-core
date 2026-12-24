# Project Roadmap

| Milestone | Target date (2026-27) | State |
|---|---|---|
| M1 Specification and repository | Nov 20 | Done |
| M2 RTL complete | Dec 14 | Done |
| M3 Simulation and waveforms | Dec 24 | Done |
| M4 FPGA implementation and board demo | Dec 27 | Planned |
| M5 ASIC flow results | Dec 29 | Planned |
| M6 IEEE report | Dec 31 | Planned |
| M7 Final demo and submission | Jan 1 | Planned |

Buffer: Jan 2 to Jan 5.

## Risks

| Risk | Fallback |
|---|---|
| Design does not fit or meet timing on the Tang Nano 1K (not yet synthesized) | Optimize S-box mapping (e.g. block RAM) |
| Few FPGA pins for 64-bit ports | Wrapper with a fixed test vector and pass/fail LED |
| ASIC tool setup takes too long | Report synthesis-only area results |
