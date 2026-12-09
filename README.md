# Light Simple

RC timer with relay switching, modelled in MATLAB/Simulink: a pulse input charges an RC network and a relay turns the light on once the sensor voltage crosses 0.4.

![Light Simple model open in Simulink](light-simple-model.jpg)

![The light_simple.m script](light-simple-script.jpg)

*`light_simple.m`, the script that rebuilds the model and runs the simulation.*

## Overview

- **Input:** pulse generator with a 15 s period at 100% duty, so the input is a constant high
- **RC network:** first-order filter, transfer function 1 / (2s + 1)
- **Switch:** relay with hysteresis, on above 0.4 and off below 0.15, output 1 or 0
- **Logging:** relay output and the raw input muxed to the scope
- **Simulation:** 30 s

The RC network is what creates the delay: the relay cannot fire at t = 0 because the filtered voltage has to charge up to the threshold first.

## Model structure

| Block | Type | Role |
| --- | --- | --- |
| `Motion` | Pulse Generator | Period 15 s, pulse width 15 s (100% duty) |
| `RC_Timer` | Transfer Fcn | RC charging dynamics, 1 / (2s + 1) |
| `Switch` | Relay | On above 0.4, off below 0.15; outputs 1 or 0 |
| `Mux` | Mux (2 inputs) | Combines the relay output and the input signal |
| `Scope` | Scope | Live trace during the simulation |

Signal path: `Motion -> RC_Timer -> Switch -> Mux -> Scope`, with the raw input also routed to `Mux` so the scope shows both the drive signal and the switched light state.

Sign convention: this is a feedforward threshold, not a feedback loop. The relay watches the RC output only, and the 0.25 dead band between the 0.4 turn-on and 0.15 turn-off stops the light chattering while the capacitor voltage sits near a threshold.

## Parameters

| Parameter | Value |
| --- | --- |
| Pulse period | 15 s |
| Pulse width | 100% (constant high) |
| RC time constant | 2 s (1 / (2s + 1)) |
| Relay on threshold | 0.4 |
| Relay off threshold | 0.15 |
| Relay output | 1 when on, 0 when off |
| Stop time | 30 s |

## Results

![RC timer and relay response](light-simple-response.png)

*Response reproduced from the model's own parameters. It is a re-plot of the simulated behaviour, not a screenshot taken inside MATLAB; running `light_simple.m` produces the real MATLAB figure from the model.*

The RC output rises as 1 - exp(-t/2) and crosses 0.4 at about t = 1.02 s, which is when the relay switches the light on. It stays on for the rest of the 30 s run because the input never goes low.

## Files

| File | Description |
| --- | --- |
| `light_simple.slx` | Simulink model |
| `light_simple.m` | Script that rebuilds the model and runs the simulation |
| `light-simple-model.jpg` | Model open in Simulink |
| `light-simple-script.jpg` | The light_simple.m script |
| `light-simple-response.png` | Response figure |

GitHub cannot preview Simulink files, which is why a screenshot of the model is included above.

## How to run

Requires MATLAB with Simulink (base Simulink only, no extra toolboxes).

**Option 1, open the model:** open `light_simple.slx` in Simulink and press Run. The scope shows the drive signal and the switched light state.

**Option 2, rebuild from script:** put the folder on the MATLAB path and run `light_simple.m`. The script creates the model from scratch, saves it, simulates for 30 s and opens the scope. Note that it deletes and recreates `light_simple.slx` as part of the build.

