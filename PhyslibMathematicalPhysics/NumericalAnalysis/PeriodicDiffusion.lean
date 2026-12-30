/-
Copyright (c) 2026 Tony Yan. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Diffusion on a rectangular periodic grid

Use the centred second difference on every axis, with constant scalar diffusivity
`D` (m²/s), mesh spacings `h i` (m) and a forward Euler time step `dt` (s).
On a cosine wave, a neighbour changes the phase by twice the half-angle below.
The spatial eigenvalue is minus the decay rate. Stability here means that the
absolute gain of every discrete Fourier mode is at most one. No completeness
theorem for the Fourier basis or floating-point error estimate is assumed or proved.
-/

namespace PhyslibMathematicalPhysics.PeriodicDiffusion

open Real

noncomputable section

/-- Half of the phase increment, in radians, for mode `k` on an axis of `n` cells. -/
def angle (n k : ℕ) : ℝ := π / (n : ℝ) * (k : ℝ)

private theorem half_angle_le {n : ℕ} (hn : 2 ≤ n) : angle n (n / 2) ≤ π / 2 := by
  have hp : 0 < (n : ℝ) := by exact_mod_cast (show 0 < n by omega)
  have hc : (2 : ℝ) * ((n / 2 : ℕ) : ℝ) ≤ (n : ℝ) := by
    exact_mod_cast (show 2 * (n / 2) ≤ n by omega)
  have hm := mul_le_mul_of_nonneg_left hc (show 0 ≤ π / (n : ℝ) by positivity)
  rw [div_mul_cancel₀ _ hp.ne'] at hm
  unfold angle
  linarith

/-- The nearest integer below or at half the cell count gives a maximum.
Above the half-way point use reflection, so odd grids are included. -/
theorem sin_sq_le_half {n k : ℕ} (hn : 2 ≤ n) (hk : k < n) :
    sin (angle n k) ^ 2 ≤ sin (angle n (n / 2)) ^ 2 := by
  have hp : 0 < (n : ℝ) := by exact_mod_cast (show 0 < n by omega)
  have fold : sin (angle n k) = sin (angle n (min k (n - k))) := by
    rcases le_total k (n - k) with h | h
    · rw [min_eq_left h]
    · rw [min_eq_right h]
      have reflect : angle n (n - k) = π - angle n k := by
        unfold angle
        rw [Nat.cast_sub hk.le, mul_sub, div_mul_cancel₀ _ hp.ne']
      rw [reflect, sin_pi_sub]
  have hm : min k (n - k) ≤ n / 2 := by omega
  have hx : 0 ≤ angle n (min k (n - k)) := by unfold angle; positivity
  have hxy : angle n (min k (n - k)) ≤ angle n (n / 2) :=
    mul_le_mul_of_nonneg_left (Nat.cast_le.mpr hm) (by positivity)
  have hy := half_angle_le hn
  rw [fold]
  exact pow_le_pow_left₀
    (sin_nonneg_of_nonneg_of_le_pi hx (by linarith [Real.pi_pos]))
    (sin_le_sin_of_le_of_le_pi_div_two (by linarith [Real.pi_pos]) hy hxy) 2

variable {ι : Type*} {N : ι → ℕ}

/-- A maximising wave vector, one discrete frequency per axis. -/
def fastest (N : ι → ℕ) (cells : ∀ i, 2 ≤ N i) : (i : ι) → Fin (N i) :=
  fun i => ⟨N i / 2, by have := cells i; omega⟩

variable [Fintype ι]

/-- Decay rate in inverse seconds. The spatial operator has eigenvalue `-rate`. -/
def rate (D : ℝ) (h : ι → ℝ) (k : (i : ι) → Fin (N i)) : ℝ :=
  ∑ i, 4 * D / h i ^ 2 * sin (angle (N i) (k i).val) ^ 2

/-- The effect of the centred stencil on a wave with arbitrary phase at the current cell. -/
theorem stencil_cos (D : ℝ) (h : ι → ℝ) (k : (i : ι) → Fin (N i)) (φ : ℝ) :
    (∑ i, D / h i ^ 2 * (cos (φ + 2 * angle (N i) (k i).val) +
      cos (φ - 2 * angle (N i) (k i).val) - 2 * cos φ)) = -rate D h k * cos φ := by
  rw [rate, neg_mul, Finset.sum_mul, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Real.cos_add, Real.cos_sub, Real.cos_two_mul_eq_one_sub]
  ring

/-- Signed amplification of one mode in a forward Euler step. -/
def gain (D : ℝ) (h : ι → ℝ) (dt : ℝ) (k : (i : ι) → Fin (N i)) : ℝ :=
  1 - dt * rate D h k

/-- A constant profile is preserved, even for steps beyond the stability boundary. -/
theorem gain_constant (D : ℝ) (h : ι → ℝ) (dt : ℝ) (k : (i : ι) → Fin (N i))
    (zero : ∀ i, (k i).val = 0) : gain D h dt k = 1 := by
  simp [gain, rate, zero, angle]

variable {D dt : ℝ} {h : ι → ℝ}

/-- Diffusion cannot give a negative decay rate. -/
theorem rate_nonneg (hD : 0 ≤ D) (h : ι → ℝ) (k : (i : ι) → Fin (N i)) :
    0 ≤ rate D h k := by
  unfold rate
  exact Finset.sum_nonneg fun i _ =>
    mul_nonneg (div_nonneg (by positivity) (sq_nonneg _)) (sq_nonneg _)

/-- The upper bound is attained simultaneously on every axis of a rectangular grid. -/
theorem rate_le_fastest (cells : ∀ i, 2 ≤ N i) (hD : 0 ≤ D) (h : ι → ℝ)
    (k : (i : ι) → Fin (N i)) : rate D h k ≤ rate D h (fastest N cells) := by
  unfold rate
  exact Finset.sum_le_sum fun i _ =>
    mul_le_mul_of_nonneg_left (sin_sq_le_half (cells i) (k i).isLt)
      (div_nonneg (by positivity) (sq_nonneg _))

variable [Nonempty ι]

/-- A positive diffusivity on a nonempty grid makes the limiting time step finite. -/
theorem fastest_pos (cells : ∀ i, 2 ≤ N i) (hD : 0 < D) (hh : ∀ i, 0 < h i) :
    0 < rate D h (fastest N cells) := by
  unfold rate
  refine Finset.sum_pos (fun i _ => ?_) Finset.univ_nonempty
  have hn := cells i
  have hnpos : 0 < N i := by omega
  have hp : 0 < N i / 2 := by omega
  have hs : 0 < sin (angle (N i) (N i / 2)) :=
    sin_pos_of_pos_of_lt_pi (by unfold angle; positivity)
      (by linarith [half_angle_le hn, Real.pi_pos])
  exact mul_pos (div_pos (by positivity) (pow_pos (hh i) 2)) (pow_pos hs 2)

/-- Sharp modal stability test for positive spacings, positive scalar diffusivity,
and a non-negative time step. The grid may have both odd and even axes. -/
theorem stable_iff (cells : ∀ i, 2 ≤ N i) (hD : 0 < D) (hh : ∀ i, 0 < h i)
    (ht : 0 ≤ dt) :
    (∀ k : (i : ι) → Fin (N i), |gain D h dt k| ≤ 1) ↔
      dt ≤ 2 / rate D h (fastest N cells) := by
  rw [le_div_iff₀ (fastest_pos cells hD hh)]
  constructor
  · intro hstable
    have lower := (abs_le.mp (hstable (fastest N cells))).1
    unfold gain at lower
    linarith
  · intro hstep k
    have upper := (mul_le_mul_of_nonneg_left (rate_le_fastest cells hD.le h k) ht).trans hstep
    have lower := mul_nonneg ht (rate_nonneg hD.le h k)
    rw [gain, abs_le]
    constructor <;> linarith

/-- At the largest stable step the fastest mode flips sign without decaying. -/
theorem gain_at_limit (cells : ∀ i, 2 ≤ N i) (hD : 0 < D) (hh : ∀ i, 0 < h i) :
    gain D h (2 / rate D h (fastest N cells)) (fastest N cells) = -1 := by
  rw [gain, div_mul_cancel₀ _ (fastest_pos cells hD hh).ne']
  ring

end

end PhyslibMathematicalPhysics.PeriodicDiffusion
