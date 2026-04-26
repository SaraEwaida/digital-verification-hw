# HW4 — RAM verification with interface, clocking block, OOP and queues

Author: **st18**

---

## 1. Files in this directory

| File | What it is |
|------|-----------|
| `transaction_pkg.sv` | Package — `Transaction` class (constructor, copy, check, static error, etc.) |
| `mem_if.sv`          | Interface — raw signals, clocking block `cb`, `DUT` & `TB` modports, read/write assertion |
| `my_mem.sv`          | DUT — uses the `mem_if.DUT` modport |
| `test.sv`            | `program` block — generator, driver, monitor, checker tasks tied together with queues |
| `top.sv`             | Top — 10 MHz clock, instantiates interface/DUT/program, dumps waveforms |
| `filelist.f`         | VCS compile order |
| `Makefile`           | `make`, `make waves`, `make clean`, etc. |

---

## 2. How to run
