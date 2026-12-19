# WCDMA Scrambling Codes in MATLAB

MATLAB simulation of a **two-cell WCDMA downlink** that shows why scrambling codes are needed on top of channelization (Walsh/OVSF) codes. Built from the *Advanced Cellular Systems* practical session 4 (WCDMA, scrambling code).

| Scenario | Script | Average BER |
|---|---|---|
| Channelization codes only | [`src/wcdma_without_scrambling.m`](src/wcdma_without_scrambling.m) | **0.2495** |
| Channelization + scrambling codes | [`src/wcdma_with_scrambling.m`](src/wcdma_with_scrambling.m) | **0.0349** |

Scrambling cuts the BER by roughly a factor of 7 in this setup.

## Scenario

- Two cells, each serving **2 users** (`d11`, `d12` in cell 1; `d21`, `d22` in cell 2).
- Only **2 channelization codes** are available, and both cells reuse them: user 1 of each cell uses Walsh code `C1` (index 2), user 2 uses `C2` (index 4). Spreading factor = 8.
- Each cell receives its own signal plus the other cell's signal at equal power (interference ratio 1, i.e. SIR = 1).
- Scrambling codes are PN sequences from two 9-bit LFSRs:
  - `g1(z) = z^9 + z^7 + z^2 + 1`, initial state `[1 0 1 1 0 0 0 1 0]` (cell 1, `S1`)
  - `g2(z) = z^9 + z^6 + z^5 + z^2 + 1`, initial state `[0 1 0 1 1 0 1 0 0]` (cell 2, `S2`)
- 100,000 random bits per user, polar NRZ (0 → −1, 1 → +1), ideal channel with no noise, so the only error source is inter-cell interference.

## Why the BER drops

**Without scrambling**, both cells use the same codes, so at user 11's receiver:

```
C1 · rx = d11 + d21        (the other cell's user on the same code leaks in)
```

When `d11 = d21` the sum is ±2 and the decision is right. When they differ the sum is 0, and the decision rule `t > 0` returns 0, so every `d11 = 1, d21 = 0` case is wrong. That is 1 in 4 bits, which matches the simulated 0.2495.

**With scrambling**, each cell multiplies its signal by its own PN code. After descrambling with `S1` and despreading with `C1`:

```
C1 · S1 · rx = d11 + (S1·S2) · d21 + ...
```

The interference is now multiplied by the noise-like product `S1·S2`, so over a symbol of 8 chips it averages toward zero instead of adding coherently. Errors only occur when this residual happens to exceed the signal term, which is rare, hence 0.0349.

## Simulation plots

Signals plotted by the lab scripts (first 8 bits shown): user data, Walsh codes, spread signals, each cell's transmitted signal, then the received signal, the despread signals and the recovered bits. Figures are from the course slides.

### Without scrambling

![Transmit side, no scrambling](images/without_scrambling_tx.png)
![Receive side, no scrambling](images/without_scrambling_rx.png)

### With scrambling

![Transmit side, with scrambling](images/with_scrambling_tx.png)
![Receive side, with scrambling](images/with_scrambling_rx.png)

## Running the code

**Requirements:** MATLAB with the **Communications Toolbox** (uses `comm.WalshCode`, `comm.PNSequence`, `comm.ErrorRate`). It also works in [MATLAB Online](https://matlab.mathworks.com/).

```matlab
cd src
wcdma_without_scrambling   % prints average_BER ≈ 0.25
wcdma_with_scrambling      % prints average_BER ≈ 0.03
```

The bits are random, so the exact BER varies slightly between runs. Without scrambling it stays close to 0.25. With scrambling it varies a bit more, though the PN sequences themselves are deterministic.

## Code structure

Both scripts follow the same pipeline:

1. **Initialisation** – Walsh code generator, PN generators (scrambling script only), error-rate counter
2. **Data generation** – random bits for the 4 users
3. **Transmit** – polar conversion, spreading by `C1`/`C2`, then scrambling by `S1`/`S2` (scrambling script only), summing users per cell
4. **Receive** – each receiver sees its own cell plus the other cell
5. **Despread and integrate** – multiply by the codes, average over the 8 chips of each bit
6. **Decision and BER** – threshold at 0, count errors per user, average

## Repository layout

```
wcdma-scrambling-code-matlab/
├── README.md
├── images/          (TX/RX plots from the course slides)
└── src/
    ├── wcdma_without_scrambling.m
    └── wcdma_with_scrambling.m
```

## Credits

Practical session prepared by Eng. Mosab Ijbara and later revised and presented by Eng. Ali Donia, for the *Advanced Cellular Systems* course.
