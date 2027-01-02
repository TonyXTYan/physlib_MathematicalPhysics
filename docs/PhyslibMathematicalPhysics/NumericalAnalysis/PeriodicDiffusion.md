# Diffusion on a rectangular periodic grid

Module `PhyslibMathematicalPhysics.NumericalAnalysis.PeriodicDiffusion`, source [`PhyslibMathematicalPhysics/NumericalAnalysis/PeriodicDiffusion.lean`](../../../PhyslibMathematicalPhysics/NumericalAnalysis/PeriodicDiffusion.lean).

Use the centred second difference on every axis, with constant scalar diffusivity
`D` (m²/s), mesh spacings `h i` (m) and a forward Euler time step `dt` (s).
On a cosine wave, a neighbour changes the phase by twice the half-angle below.
The spatial eigenvalue is minus the decay rate. Stability here means that the
absolute gain of every discrete Fourier mode is at most one. No completeness
theorem for the Fourier basis or floating-point error estimate is assumed or proved.

### `PhyslibMathematicalPhysics.PeriodicDiffusion.angle`

Half of the phase increment, in radians, for mode `k` on an axis of `n` cells.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.angle (n k : ℕ) : ℝ
```

Definition:

```lean
def angle (n k : ℕ) : ℝ := π / (n : ℝ) * (k : ℝ)
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.sin_sq_le_half`

The nearest integer below or at half the cell count gives a maximum.
Above the half-way point use reflection, so odd grids are included.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.sin_sq_le_half {n k : ℕ} (hn : 2 ≤ n) (hk : k < n) :
  Real.sin (PhyslibMathematicalPhysics.PeriodicDiffusion.angle n k) ^ 2 ≤
    Real.sin (PhyslibMathematicalPhysics.PeriodicDiffusion.angle n (n / 2)) ^ 2
```

Hypotheses:

- `hn : 2 ≤ n`
- `hk : k < n`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.fastest`

A maximising wave vector, one discrete frequency per axis.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.fastest.{u_1} {ι : Type u_1} (N : ι → ℕ)
  (cells : ∀ (i : ι), 2 ≤ N i) (i : ι) : Fin (N i)
```

Definition:

```lean
def fastest (N : ι → ℕ) (cells : ∀ i, 2 ≤ N i) : (i : ι) → Fin (N i) :=
  fun i => ⟨N i / 2, by have := cells i; omega⟩
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rate`

Decay rate in inverse seconds. The spatial operator has eigenvalue `-rate`.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.rate.{u_1} {ι : Type u_1} {N : ι → ℕ} [Fintype ι]
  (D : ℝ) (h : ι → ℝ) (k : (i : ι) → Fin (N i)) : ℝ
```

Definition:

```lean
def rate (D : ℝ) (h : ι → ℝ) (k : (i : ι) → Fin (N i)) : ℝ :=
  ∑ i, 4 * D / h i ^ 2 * sin (angle (N i) (k i).val) ^ 2
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.stencil_cos`

The effect of the centred stencil on a wave with arbitrary phase at the current cell.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.stencil_cos.{u_1} {ι : Type u_1} {N : ι → ℕ}
  [Fintype ι] (D : ℝ) (h : ι → ℝ) (k : (i : ι) → Fin (N i)) (φ : ℝ) :
  ∑ i,
      D / h i ^ 2 *
        (Real.cos (φ + 2 * PhyslibMathematicalPhysics.PeriodicDiffusion.angle (N i) ↑(k i)) +
            Real.cos (φ - 2 * PhyslibMathematicalPhysics.PeriodicDiffusion.angle (N i) ↑(k i)) -
          2 * Real.cos φ) =
    -PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h k * Real.cos φ
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.gain`

Signed amplification of one mode in a forward Euler step.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.gain.{u_1} {ι : Type u_1} {N : ι → ℕ} [Fintype ι]
  (D : ℝ) (h : ι → ℝ) (dt : ℝ) (k : (i : ι) → Fin (N i)) : ℝ
```

Definition:

```lean
def gain (D : ℝ) (h : ι → ℝ) (dt : ℝ) (k : (i : ι) → Fin (N i)) : ℝ :=
  1 - dt * rate D h k
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.gain_constant`

A constant profile is preserved, even for steps beyond the stability boundary.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.gain_constant.{u_1} {ι : Type u_1} {N : ι → ℕ}
  [Fintype ι] (D : ℝ) (h : ι → ℝ) (dt : ℝ) (k : (i : ι) → Fin (N i))
  (zero : ∀ (i : ι), ↑(k i) = 0) : PhyslibMathematicalPhysics.PeriodicDiffusion.gain D h dt k = 1
```

Hypotheses:

- `zero : ∀ (i : ι), ↑(k i) = 0`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rate_nonneg`

Diffusion cannot give a negative decay rate.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rate_nonneg.{u_1} {ι : Type u_1} {N : ι → ℕ}
  [Fintype ι] {D : ℝ} (hD : 0 ≤ D) (h : ι → ℝ) (k : (i : ι) → Fin (N i)) :
  0 ≤ PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h k
```

Hypotheses:

- `hD : 0 ≤ D`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rate_le_fastest`

The upper bound is attained simultaneously on every axis of a rectangular grid.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rate_le_fastest.{u_1} {ι : Type u_1} {N : ι → ℕ}
  [Fintype ι] {D : ℝ} (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 ≤ D) (h : ι → ℝ)
  (k : (i : ι) → Fin (N i)) :
  PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h k ≤
    PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h
      (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells)
```

Hypotheses:

- `cells : ∀ (i : ι), 2 ≤ N i`
- `hD : 0 ≤ D`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.fastest_pos`

A positive diffusivity on a nonempty grid makes the limiting time step finite.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.fastest_pos.{u_1} {ι : Type u_1} {N : ι → ℕ}
  [Fintype ι] {D : ℝ} {h : ι → ℝ} [Nonempty ι] (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 < D)
  (hh : ∀ (i : ι), 0 < h i) :
  0 <
    PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h
      (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells)
```

Hypotheses:

- `[Nonempty ι]`
- `cells : ∀ (i : ι), 2 ≤ N i`
- `hD : 0 < D`
- `hh : ∀ (i : ι), 0 < h i`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.stable_iff`

Sharp modal stability test for positive spacings, positive scalar diffusivity,
and a non-negative time step. The grid may have both odd and even axes.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.stable_iff.{u_1} {ι : Type u_1} {N : ι → ℕ} [Fintype ι]
  {D dt : ℝ} {h : ι → ℝ} [Nonempty ι] (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 < D)
  (hh : ∀ (i : ι), 0 < h i) (ht : 0 ≤ dt) :
  (∀ (k : (i : ι) → Fin (N i)), |PhyslibMathematicalPhysics.PeriodicDiffusion.gain D h dt k| ≤ 1) ↔
    dt ≤
      2 /
        PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h
          (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells)
```

Hypotheses:

- `[Nonempty ι]`
- `cells : ∀ (i : ι), 2 ≤ N i`
- `hD : 0 < D`
- `hh : ∀ (i : ι), 0 < h i`
- `ht : 0 ≤ dt`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.gain_at_limit`

At the largest stable step the fastest mode flips sign without decaying.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.gain_at_limit.{u_1} {ι : Type u_1} {N : ι → ℕ}
  [Fintype ι] {D : ℝ} {h : ι → ℝ} [Nonempty ι] (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 < D)
  (hh : ∀ (i : ι), 0 < h i) :
  PhyslibMathematicalPhysics.PeriodicDiffusion.gain D h
      (2 /
        PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h
          (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells))
      (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells) =
    -1
```

Hypotheses:

- `[Nonempty ι]`
- `cells : ∀ (i : ι), 2 ≤ N i`
- `hD : 0 < D`
- `hh : ∀ (i : ι), 0 < h i`
