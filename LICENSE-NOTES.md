# Licenses and sources

This repository holds UVM testbenches. Each IP folder has a `dut/` folder with the design under test (DUT) and a `tb/` folder with the testbench.

## Design under test

| IP | DUT source | License | Notes |
|---|---|---|---|
| `async_fifo` | `async_fifo.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `async_fifo/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `cdc_handshake` | `cdc_handshake.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `cdc_handshake/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |

Files written for this repository (RTL of the later IPs) are marked in their own README.

## Testbench

The testbench code was written by the repository owner, with the folder layout (`tlm`, `cfg`, `agt`, `chk`, `env`, `tst`), the `Makefile` and `env.sh` style taken from a university course skeleton (CE435). The contact details of the course instructor were removed from the headers.

The testbench code, the RTL written for this repository and the documentation are under the MIT license in the `LICENSE` file at the root. The MIT license of the root does not replace the licenses of the third-party DUTs above: `uart_rx/dut` and `uart_tx/dut` stay MIT (Chandra prakash), `spi_master/dut` stays LGPL v2.1 or later and `i2c_master/dut` keeps the OpenCores notice of Richard Herveille. The `Makefile`, `env.sh` and `*_pkg.svh` files follow a course skeleton, so the repository owner should confirm with the course that publishing them under MIT is allowed.

## Before publishing

- Check that the course allows publishing lab work.
- Keep the DUT license files and header notices.
