# physlib_MathematicalPhysics

Lean 4 extensions for mathematical structures and methods used in physics.

> **Status:** Just started. One small file shows that the build works. The shared repository, UI, documentation and build architecture of PhysicsKits and PhysLib Extensions is being reorganized, so more structure waits until the shared conventions settle.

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

## Build

Lean and Mathlib are pinned to v4.36.0 and Physlib to one commit, as in the other `physlib_*` libraries.

```sh
lake exe cache get                      # prebuilt Mathlib
lake build
lake env lean scripts/CheckAxioms.lean  # no sorry, standard axioms only
```

## Related projects

- [PhysicsKits](https://github.com/TonyXTYan/PhysicsKits)
- [PhysLib Extensions](https://github.com/TonyXTYan/physlib_Extensions)
- [PhysLib](https://github.com/leanprover-community/physlib)
- [MathKit](https://github.com/TonyXTYan/MathKit), a kit for mathematics in general, filed by mathematical subject, for
  teaching and computing. This library covers mathematical physics only
- [physlib_ClassicalMechanics](https://github.com/TonyXTYan/physlib_ClassicalMechanics), and a library of its own for
  each of several other fields of physics

Notes for contributors: [docs/contributing.md](docs/contributing.md). Still to be decided:
[open questions](.ai/memory/project_open-questions.md). Released under the [Apache 2.0 licence](LICENSE).
