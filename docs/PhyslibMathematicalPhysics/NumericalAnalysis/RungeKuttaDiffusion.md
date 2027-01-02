# Heun and classical RK4 on the periodic heat equation

Module `PhyslibMathematicalPhysics.NumericalAnalysis.RungeKuttaDiffusion`, source [`PhyslibMathematicalPhysics/NumericalAnalysis/RungeKuttaDiffusion.lean`](../../../PhyslibMathematicalPhysics/NumericalAnalysis/RungeKuttaDiffusion.lean).

For a mode of decay rate `r` (inverse seconds), put `x = dt * r`, with `dt` in
seconds. Each stage below includes the step length. Both methods have strictly
positive gain for real `x`. At the largest stable step a fastest mode keeps its
amplitude and sign. Stability concerns individual modes in exact arithmetic.

### `PhyslibMathematicalPhysics.PeriodicDiffusion.heun`

Gain of explicit trapezoidal integration on a decaying mode.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.heun (x : ℝ) : ℝ
```

Definition:

```lean
def heun (x : ℝ) : ℝ := 1 - x + x ^ 2 / 2
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4`

Gain of the classical four-stage method on a decaying mode.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.rk4 (x : ℝ) : ℝ
```

Definition:

```lean
def rk4 (x : ℝ) : ℝ := heun x - x ^ 3 / 6 + x ^ 4 / 24
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.heun_stages`

Derive the Heun polynomial from the predictor and corrector for amplitude `y`.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.heun_stages (x y : ℝ) :
  (have k₁ := -x * y;
    have k₂ := -x * (y + k₁);
    y + (k₁ + k₂) / 2) =
    PhyslibMathematicalPhysics.PeriodicDiffusion.heun x * y
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_stages`

Derive the RK4 polynomial from the four increments for amplitude `y`.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_stages (x y : ℝ) :
  (have k₁ := -x * y;
    have k₂ := -x * (y + k₁ / 2);
    have k₃ := -x * (y + k₂ / 2);
    have k₄ := -x * (y + k₃);
    y + (k₁ + 2 * k₂ + 2 * k₃ + k₄) / 6) =
    PhyslibMathematicalPhysics.PeriodicDiffusion.rk4 x * y
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.heun_pos`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.heun_pos (x : ℝ) :
  0 < PhyslibMathematicalPhysics.PeriodicDiffusion.heun x
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_pos`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_pos (x : ℝ) :
  0 < PhyslibMathematicalPhysics.PeriodicDiffusion.rk4 x
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic`

Removing the zero at the origin leaves a cubic with just one real root.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic (x : ℝ) : ℝ
```

Definition:

```lean
def rk4Cubic (x : ℝ) : ℝ := x ^ 3 - 4 * x ^ 2 + 12 * x - 24
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_factor`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_factor (x : ℝ) :
  PhyslibMathematicalPhysics.PeriodicDiffusion.rk4 x - 1 =
    x * PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic x / 24
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic_strictMono`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic_strictMono :
  StrictMono PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_root_exists`

A rational enclosure of the RK4 endpoint, independent of machine arithmetic.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_root_exists :
  ∃ r ∈ Set.Ioo (27852935634052816 / 10 ^ 16) (27852935634052817 / 10 ^ 16),
    PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic r = 0
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius`

The magnitude of the left endpoint of the RK4 stability interval on the real axis.

```lean
def PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius : ℝ
```

Definition:

```lean
def rk4Radius : ℝ := Classical.choose rk4_root_exists
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius_spec`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius_spec :
  PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius ∈
      Set.Ioo (27852935634052816 / 10 ^ 16) (27852935634052817 / 10 ^ 16) ∧
    PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic
        PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius =
      0
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius_pos`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius_pos :
  0 < PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius
```

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_root_unique`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_root_unique {r : ℝ}
  (h : PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic r = 0) :
  r = PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius
```

Hypotheses:

- `h : PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Cubic r = 0`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.heun_abs_le_one_iff`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.heun_abs_le_one_iff {x : ℝ} (hx : 0 ≤ x) :
  |PhyslibMathematicalPhysics.PeriodicDiffusion.heun x| ≤ 1 ↔ x ≤ 2
```

Hypotheses:

- `hx : 0 ≤ x`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_abs_le_one_iff`

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_abs_le_one_iff {x : ℝ} (hx : 0 ≤ x) :
  |PhyslibMathematicalPhysics.PeriodicDiffusion.rk4 x| ≤ 1 ↔
    x ≤ PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius
```

Hypotheses:

- `hx : 0 ≤ x`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.modal_stable_iff`

A modal stability interval transfers to the entire grid via the fastest rate.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.modal_stable_iff.{u_1} {ι : Type u_1} [Fintype ι]
  [Nonempty ι] {N : ι → ℕ} {D dt : ℝ} {h : ι → ℝ} {R : ℝ → ℝ} {radius : ℝ}
  (interval : ∀ {x : ℝ}, 0 ≤ x → (|R x| ≤ 1 ↔ x ≤ radius)) (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 < D)
  (hh : ∀ (i : ι), 0 < h i) (ht : 0 ≤ dt) :
  (∀ (k : (i : ι) → Fin (N i)),
      |R (dt * PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h k)| ≤ 1) ↔
    dt ≤
      radius /
        PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h
          (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells)
```

Hypotheses:

- `[Nonempty ι]`
- `interval : ∀ {x : ℝ}, 0 ≤ x → (|R x| ≤ 1 ↔ x ≤ radius)`
- `cells : ∀ (i : ι), 2 ≤ N i`
- `hD : 0 < D`
- `hh : ∀ (i : ι), 0 < h i`
- `ht : 0 ≤ dt`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.heun_stable_iff`

Heun has the same sharp step limit as forward Euler.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.heun_stable_iff.{u_1} {ι : Type u_1} [Fintype ι]
  [Nonempty ι] {N : ι → ℕ} {D dt : ℝ} {h : ι → ℝ} (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 < D)
  (hh : ∀ (i : ι), 0 < h i) (ht : 0 ≤ dt) :
  (∀ (k : (i : ι) → Fin (N i)),
      |PhyslibMathematicalPhysics.PeriodicDiffusion.heun
            (dt * PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h k)| ≤
        1) ↔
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

### `PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_stable_iff`

The sharp classical RK4 step limit on grids with odd or even axes.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.rk4_stable_iff.{u_1} {ι : Type u_1} [Fintype ι]
  [Nonempty ι] {N : ι → ℕ} {D dt : ℝ} {h : ι → ℝ} (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 < D)
  (hh : ∀ (i : ι), 0 < h i) (ht : 0 ≤ dt) :
  (∀ (k : (i : ι) → Fin (N i)),
      |PhyslibMathematicalPhysics.PeriodicDiffusion.rk4
            (dt * PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h k)| ≤
        1) ↔
    dt ≤
      PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius /
        PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h
          (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells)
```

Hypotheses:

- `[Nonempty ι]`
- `cells : ∀ (i : ι), 2 ≤ N i`
- `hD : 0 < D`
- `hh : ∀ (i : ι), 0 < h i`
- `ht : 0 ≤ dt`

### `PhyslibMathematicalPhysics.PeriodicDiffusion.gains_at_limits`

A fastest mode is unchanged at each method's own sharp step limit.

```lean
theorem PhyslibMathematicalPhysics.PeriodicDiffusion.gains_at_limits.{u_1} {ι : Type u_1} [Fintype ι]
  [Nonempty ι] {N : ι → ℕ} {D : ℝ} {h : ι → ℝ} (cells : ∀ (i : ι), 2 ≤ N i) (hD : 0 < D)
  (hh : ∀ (i : ι), 0 < h i) :
  have r :=
    PhyslibMathematicalPhysics.PeriodicDiffusion.rate D h
      (PhyslibMathematicalPhysics.PeriodicDiffusion.fastest N cells);
  PhyslibMathematicalPhysics.PeriodicDiffusion.heun (2 / r * r) = 1 ∧
    PhyslibMathematicalPhysics.PeriodicDiffusion.rk4
        (PhyslibMathematicalPhysics.PeriodicDiffusion.rk4Radius / r * r) =
      1
```

Hypotheses:

- `[Nonempty ι]`
- `cells : ∀ (i : ι), 2 ≤ N i`
- `hD : 0 < D`
- `hh : ∀ (i : ι), 0 < h i`
