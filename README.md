# Digital Verification — Homework Assignments

Author: **st18 / Sara Ewaida**

---

## HW4 — RAM verification with interface, clocking block, OOP, and queues

### Overview

This homework verifies a synchronous 8-bit × 64K RAM with even-parity. The testbench uses a SystemVerilog interface, a clocking block, an immediate assertion, OOP transactions, and queues to coordinate generator/driver/monitor/checker tasks.

### Files

| File | Purpose |
|------|---------|
| `transaction_pkg.sv` | Package — `Transaction` class (constructor, copy, check, static error counter, etc.) |
| `mem_if.sv` | Interface — raw signals, clocking block `cb`, `DUT` & `TB` modports, read/write assertion |
| `my_mem.sv` | DUT — uses the `mem_if.DUT` modport |
| `test.sv` | Program block — generator, driver, monitor, checker tasks tied via queues |
| `top.sv` | Top — 10 MHz clock, instantiates interface/DUT/program, dumps waveforms |
| `filelist.f` | VCS compile order |
| `Makefile` | `make` / `make waves` / `make clean` shortcuts |
| `sim.log` | Simulation output: 6 writes + 6 reverse-order reads, **TOTAL ERRORS = 0** |

### Path on the EDA server : /home/st18/HW4

### How to run

```bash
make           # compile + simulate (produces sim.log + waves.vpd)
make waves     # open DVE on waves.vpd
make clean     # wipe build artifacts
```

### Test summary

- 6 writes to random addresses with random data
- 6 reads from the same addresses, in **reverse order**
- Self-checking compares observed `data_out` with `{parity, data_in}` expected
- Read/write same-cycle violation prevented by interface assertion `ASSERT_NO_RW`
- Final result in `sim.log`: `TOTAL ERRORS = 0` 

### Deliverables

- [x] Source code (this repo)
- [x] Path on server: `/home/st18/HW4`
- [x] Simulation log (`sim.log`) showing `TOTAL ERRORS = 0`
- [x] Waveform screenshot (see `screenshots/` folder)
---

---

## Screenshots

### Waveform (DVE)
![Waveform](HW4_Waveform.png)

### Simulation log output
![Simulation log](HW4_log.png)
