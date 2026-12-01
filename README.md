# Elevator Controller using Verilog HDL

A finite state machine (FSM) based elevator controller for a 4-floor building, designed in Verilog HDL.

The elevator moves to the requested floor, stops exactly on that floor, and stops the motor immediately on an emergency stop.

## How it works

The controller has 4 states:

```
idle  ->  move_up  ->  idle
idle  ->  move_down  ->  idle
any state  ->  emergency  ->  idle
```

| State | moving_up | moving_down | motor_stop | What it means |
|-------|-----------|-------------|------------|---------------|
| `idle` | 0 | 0 | 1 | Lift is stopped, waiting for a request |
| `move_up` | 1 | 0 | 0 | Lift is moving up, one floor per clock |
| `move_down` | 0 | 1 | 0 | Lift is moving down, one floor per clock |
| `emergency` | 0 | 0 | 1 | Emergency stop, motor stopped |

## Floor request

`floor_req` is one-hot, one bit for one floor:

| floor_req | Target floor |
|-----------|--------------|
| `4'b0001` | Floor 0 |
| `4'b0010` | Floor 1 |
| `4'b0100` | Floor 2 |
| `4'b1000` | Floor 3 |

If no floor is requested, the lift holds its current floor and stays in `idle`. The lift never goes past floor 3 or below floor 0, and it never wraps around.

## Ports

| Port | Direction | Description |
|------|-----------|-------------|
| `clk` | Input | Clock, 10 ns period in the testbench |
| `rst` | Input | Active-high reset, starts at floor 0 in `idle` |
| `floor_req` | Input `[3:0]` | One-hot floor request |
| `emergency_stop` | Input | Active-high, highest priority |
| `moving_up` | Output | 1 while moving up |
| `moving_down` | Output | 1 while moving down |
| `motor_stop` | Output | 1 when the lift is stopped |
| `current_floor` | Output `[1:0]` | Current floor, 0 to 3 |

Hold `rst = 1` for a few clocks at the start, then set it to `0`.

## Files

```
elevator-controller/
├── elevator_controller.v       # Main design, FSM
├── tb_elevator_controller.v    # Testbench with PASS / FAIL checks
├── elevator_vivado.tcl         # Vivado script: creates the project and runs the simulation
└── README.md
```

## Simulation

### Icarus Verilog

```bash
iverilog -o sim.out elevator_controller.v tb_elevator_controller.v
vvp sim.out
```

### Vivado

1. Put `elevator_controller.v`, `tb_elevator_controller.v`, and `elevator_vivado.tcl` in one folder.
2. In Vivado, go to Tools > Run Tcl Script, and select `elevator_vivado.tcl`.
3. It creates the project, adds both files, sets the design top to `elevator_controller` and the simulation top to `tb_elevator_controller`, and runs the simulation.

## Verified

Testbench result with the fixed design:

```
PASS: Reset - floor = 0
PASS: Go to floor 2 - floor = 2
PASS: Go to floor 0 - floor = 0
PASS: Go to floor 3 - floor = 3
PASS: Emergency - motor stopped
```

Extra routes 0 -> 3 -> 1 -> 2 -> 0 also pass. Verilator lint is clean.

## Tools

- Verilog HDL
- Icarus Verilog / Vivado
- FSM design, 4 floors

## Author

**Shaurya Vardhan Singh** — B.Tech ECE, KIET Group of Institutions, Ghaziabad
