# physlib_MathematicalPhysics

Lean 4 extensions for mathematical structures and methods used in physics.

> **Status:** The first results cover rotations and periodic diffusion. The shared repository, UI, documentation and build architecture of PhysicsKits and PhysLib Extensions is being reorganized, so more structure waits until the shared conventions settle.

**Look a result up** in the [plain-text reference](docs/README.md), which gives every statement with all of its
hypotheses, or search the [list of declarations](docs/declarations.tsv).

The [documentation website](https://tonyxtyan.github.io/physlib_MathematicalPhysics/) is made from the same
compiled library when `main` changes.

## Planned scope

- Inventory existing Mathlib and Physlib mathematics coverage
- Add physics-specific reusable lemmas and mathematical methods not covered upstream
- Upstream general mathematics where appropriate; avoid duplicate definitions

This is not a replacement for Mathlib or a general mathematics proof library.

## What Mathlib and Physlib already have

Mathlib is the place for general mathematics. At the revision used here, Physlib covers
[vector calculus, distributions, the calculus of variations, tensors, special functions and matrix groups](https://github.com/TonyXTYan/physlib/tree/9e41c325e7102c87ca15c8f293f622672c34a3e3/Physlib/Mathematics),
and PhyslibAlpha, its area for newer work, [adds more](https://github.com/TonyXTYan/physlib/tree/9e41c325e7102c87ca15c8f293f622672c34a3e3/PhyslibAlpha/Mathematics).
This library uses those definitions and results, and is for what they don't cover yet.

## What is proved

| Result | Lean | Conditions |
| --- | --- | --- |
| With `K v = ω × v`, `K² = ω ωᵀ − (ω·ω) 1` and `K³ = −(ω·ω) K`. The second is what lets the exponential series of a rotation be summed. | `crossProductMatrix_sq`, `crossProductMatrix_pow_three` (`LinearAlgebra/CrossProductMatrix`) | Any real `ω` with three components, for Physlib's `Matrix.crossProductMatrix`. |
| The centred diffusion stencil on a rectangular periodic grid gives decay rate `r(k) = ∑ᵢ (4D/hᵢ²) sin²(πkᵢ/Nᵢ)`. A maximum is attained at `kᵢ = ⌊Nᵢ/2⌋`, including odd sizes. | `stencil_cos`, `rate_le_fastest` ([`NumericalAnalysis/PeriodicDiffusion`](PhyslibMathematicalPhysics/NumericalAnalysis/PeriodicDiffusion.lean)) | Constant scalar diffusivity `D ≥ 0`, spacing `hᵢ > 0`, at least two cells on each of finitely many axes. |
| Every Fourier mode has forward Euler gain of magnitude at most one iff `Δt ≤ 2/max r`. At equality a fastest mode reverses sign. | `stable_iff`, `gain_at_limit`, `gain_constant` (same file) | At least one axis, `D > 0`, positive spacings and `Δt ≥ 0`. |
| Heun and classical RK4 have sharp modal limits `2/max r` and `ρ/max r`. Here ρ is the unique real root of `x³ − 4x² + 12x − 24 = 0`, between 2.7852935634052816 and 2.7852935634052817. Both give gain +1 on a fastest mode at their respective limits. | `heun_stages`, `rk4_stages`, `rk4Radius_spec`, `rk4_root_unique`, `heun_stable_iff`, `rk4_stable_iff`, `gains_at_limits` ([`NumericalAnalysis/RungeKuttaDiffusion`](PhyslibMathematicalPhysics/NumericalAnalysis/RungeKuttaDiffusion.lean)) | Same grid and hypotheses as the Euler limit, with the explicit trapezoidal rule or the classical four-stage scheme. |

For example, an axis with four cells, spacing 1 m and diffusivity 1 m²/s has
maximum decay rate 4 s⁻¹ at index 2. A 0.5 s step flips this mode and preserves
the constant mode under Euler. Heun leaves both modes unchanged. RK4 reaches
its own limit at about 0.6963 s. The statements concern exact real gains. They do not address
rounding, accuracy, or the completeness of the discrete Fourier basis.

## Build

Lean and Mathlib are pinned to v4.36.0 and Physlib to one commit, as in the other `physlib_*` libraries.

```sh
lake exe cache get                      # prebuilt Mathlib
lake build
lake env lean scripts/CheckAxioms.lean  # no sorry, standard axioms only
```

After a change to a statement or a docstring, run `lake env lean --run scripts/AgentDocs.lean` and commit `docs/`.

## Related projects

- [PhysicsKits](https://github.com/TonyXTYan/PhysicsKits)
- [PhysLib Extensions](https://github.com/TonyXTYan/physlib_Extensions)
- [PhysLib](https://github.com/leanprover-community/physlib)
- [MathKit](https://github.com/TonyXTYan/MathKit), a kit for mathematics in general, filed by mathematical subject, for
  teaching and computing. This library covers mathematical physics only
- [physlib_ClassicalMechanics](https://github.com/TonyXTYan/physlib_ClassicalMechanics), and a library of its own for
  each of several other fields of physics

Notes for contributors: [CONTRIBUTING.md](CONTRIBUTING.md). Still to be decided:
[open questions](.ai/memory/project_open-questions.md). Released under the [Apache 2.0 licence](LICENSE).
