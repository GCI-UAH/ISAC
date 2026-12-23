# Zadoff–Chu Pilot Generation and Artificial Phase Precoding

This repository provides a MATLAB implementation of Zadoff–Chu (ZC) pilot
generation and three artificial precoding variants for reference signals.
It is intended to support reproducibility and independent evaluation of
the pilot-generation and precoding procedures.

## Related publication

The algorithms in this repository are associated with the following
peer-reviewed publication:

K. Chen-Hu, P. Popovski, and A. García Armada, “Privacy-Protection of
Reference Signals via Transparent Artificial Multipath for ISAC,”
*IEEE Transactions on Wireless Communications*, vol. 25, pp. 23408–23422,
2026. DOI: [10.1109/TWC.2026.3733285](https://doi.org/10.1109/TWC.2026.3733285).

If you use this code in academic work, please cite the publication above.
The `CITATION.cff` file uses this article as the preferred citation, so
GitHub's **Cite this repository** feature can display the journal reference.

## Features

- Zadoff–Chu pilot generation for multiple users.
- User-specific cyclic shifts using the fixed shift rule in the implementation.
- Optional normalized carrier-frequency offset (CFO).
- Classical artificial multipath precoding.
- Random phase-only precoding with unit-modulus coefficients.
- Tap-based phase-only precoding obtained from a weighted sum of
  frequency-domain delay ramps.

## Precoding methods

Let \(X_{\mathrm{ZC}}[k]\) denote the frequency-domain ZC pilot and
\(P[k]\) the artificial precoding coefficient. The precoded pilot is

\[
X_{\mathrm{p}}[k] = X_{\mathrm{ZC}}[k] P[k].
\]

### Classical artificial multipath

A random complex channel impulse response is generated, normalized, and
transformed to the frequency domain. The resulting frequency response is
used as the classical precoder.

### Random phase-only precoding

Random phase values are generated within the interval
\([-\phi_{\max},\phi_{\max}]\), and the precoding coefficients are

\[
P_{\mathrm{rand}}[k] = \exp(j\phi[k]).
\]

Consequently, \(|P_{\mathrm{rand}}[k]|=1\).

### Tap-based phase-only precoding

A weighted sum of frequency-domain delay ramps is first constructed,

\[
H[k] = \sum_{\ell=1}^{L} a_\ell
\exp\left(-j\frac{2\pi k d_\ell}{N_{\mathrm{FFT}}}\right),
\]

where \(a_\ell\) and \(d_\ell\) are the tap weights and delay indices,
respectively. The phase-only precoder is then obtained by extracting the
phase of this response,

\[
P_{\mathrm{CE}}[k] = \exp\left(j\arg(H[k])\right).
\]

This operation enforces \(|P_{\mathrm{CE}}[k]|=1\). The supported tap
profiles (tap counts 1, 2, 4, and 8) and their weights/delays are defined
in `src/SecRefSig.m`.

## Repository structure

```text
.
├── src/
│   ├── GetZcSeq.m
│   ├── GetMeanPower.m
│   └── SecRefSig.m
├── examples/
│   └── example_pilot_generation_and_precoding.m
├── figures/
├── CITATION.cff
├── LICENSE
└── README.md
```

## Requirements

- MATLAB.
- MATLAB `zadoffChuSeq` function (5G Toolbox).
- No external third-party MATLAB packages are required by the supplied
  implementation beyond the toolbox dependency above.

## Getting started

1. Clone or download this repository.
2. In MATLAB, open the repository folder.
3. Run the example script

```matlab
run('examples/example_pilot_generation_and_precoding.m')
```

The example generates a ZC pilot and applies the three precoding variants.
It also plots the frequency-domain pilot magnitude and precoding phase,
and reports the reconstruction error after inverse precoding.

## Basic usage

Generate the ZC pilots for two users

```matlab
N_FFT = 2048;
N_UE = 2;
CFO = zeros(N_UE, 1);

sPilots = GetZcSeq(N_UE, N_FFT, CFO);
```

Generate the tap-based constant-envelope precoder

```matlab
precoder = SecRefSig(N_FFT, 1);
precoder = precoder.GenArtMultCeTaps(8, 2);

pilotPrecoded = precoder.AmEnc(sPilots.Seq(:,1), 1, 'Constant');
pilotRecovered = precoder.AmDec(pilotPrecoded, 1, 'Constant');
```

## Implementation notes and reproducibility

- The ZC sequence is generated with root index 1 and length
  `N_FFT-1`. The final sample is initialized to one. This construction
  reproduces the supplied implementation and should not be interpreted
  as a generic full-length ZC sequence generator.
- The cyclic shift for user `iue` is `-iue*293` samples. This fixed
  shift rule is retained from the original code.
- CFO is applied only for values satisfying `0 < CFO(iue) <= 0.5`.
  Zero, negative, and greater-than-0.5 values do not activate the CFO
  multiplication in the current implementation.
- The random multipath and random phase-only variants depend on MATLAB's
  random number generator. Set `rng(seed)` to make an experiment
  repeatable.
- The tap-based phase-only method uses the delay profiles and weights
  hard-coded in `GenArtMultCeTaps`. The `Offset` parameter shifts the
  selected delay indices by `Offset-1`.
- The implementation preserves the algorithmic choices in the source
  code. Parameter selection, performance claims, and system-level
  validation are outside the scope of this repository.

## Citation

If you use this code in academic work, please cite the associated
publication and the software release. Complete `CITATION.cff` with the
final publication metadata and add a version-specific DOI (for example,
through Zenodo) when one is available.

## License

This software is licensed under the **European Union Public Licence (EUPL),
version 1.2**. The complete official Spanish-language licence text is
provided in the `LICENSE` file.

SPDX identifier: `EUPL-1.2`.

The EUPL applies to the source code in this repository. It does not grant
rights to MATLAB, MathWorks products, the 5G Toolbox, or the separately
published article. The article has its own publication licence.

