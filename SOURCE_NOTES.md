# Source and scope notes

The MATLAB implementation in `src/` is a focused extraction and cleanup of
the pilot-generation and artificial-precoding routines supplied for this
repository preparation.

The implementation retains the core algorithmic choices of:
- `GetZcSeq.m` from the original `PilotsDesign` folder.
- `SecRefSig.m` from the original `PilotsDesign` folder.
- `GetMeanPower.m` from the original `Tools` folder.

The standalone example uses the three precoding variants already present in
the supplied source code. Simulation orchestration, channel models, channel
estimation, localization, and result-processing code have intentionally been
excluded.

## Licensing and provenance

This repository is marked as licensed under the European Union Public
Licence (EUPL), version 1.2. The full official Spanish-language licence text
is included in `LICENSE`. MATLAB source files carry the SPDX identifier
`EUPL-1.2`.

**Before making the repository public, confirm that the person or institution
granting the licence is entitled to license all included code under EUPL-1.2.**
In particular, verify employment-related intellectual-property terms,
project or funding agreements, and the rights of any co-authors or
contributors. The EUPL must not be applied to third-party material unless
the relevant rights permit it.

The associated journal article is a separate work and remains subject to its
own publication licence. The EUPL licence of this code does not change the
article's licence.
