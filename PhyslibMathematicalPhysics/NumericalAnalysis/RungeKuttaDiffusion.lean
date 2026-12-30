/-
Copyright (c) 2026 Tony Yan. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhyslibMathematicalPhysics.NumericalAnalysis.PeriodicDiffusion
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.NormNum

/-!
# Heun and classical RK4 on the periodic heat equation

For a mode of decay rate `r` (inverse seconds), put `x = dt * r`, with `dt` in
seconds. Each stage below includes the step length. Both methods have strictly
positive gain for real `x`. At the largest stable step a fastest mode keeps its
amplitude and sign. Stability concerns individual modes in exact arithmetic.
-/

namespace PhyslibMathematicalPhysics.PeriodicDiffusion

noncomputable section

/-- Gain of explicit trapezoidal integration on a decaying mode. -/
def heun (x : ℝ) : ℝ := 1 - x + x ^ 2 / 2

/-- Gain of the classical four-stage method on a decaying mode. -/
def rk4 (x : ℝ) : ℝ := heun x - x ^ 3 / 6 + x ^ 4 / 24

/-- Derive the Heun polynomial from the predictor and corrector for amplitude `y`. -/
theorem heun_stages (x y : ℝ) :
    (let k₁ := -x * y
     let k₂ := -x * (y + k₁)
     y + (k₁ + k₂) / 2) = heun x * y := by
  dsimp [heun]
  ring

/-- Derive the RK4 polynomial from the four increments for amplitude `y`. -/
theorem rk4_stages (x y : ℝ) :
    (let k₁ := -x * y
     let k₂ := -x * (y + k₁ / 2)
     let k₃ := -x * (y + k₂ / 2)
     let k₄ := -x * (y + k₃)
     y + (k₁ + 2 * k₂ + 2 * k₃ + k₄) / 6) = rk4 x * y := by
  dsimp [rk4, heun]
  ring

theorem heun_pos (x : ℝ) : 0 < heun x := by
  unfold heun
  nlinarith only [sq_nonneg (x - 1)]

theorem rk4_pos (x : ℝ) : 0 < rk4 x := by
  unfold rk4 heun
  nlinarith only [sq_nonneg (x ^ 2 - 2 * x), sq_nonneg (x - 3 / 2)]

/-- Removing the zero at the origin leaves a cubic with just one real root. -/
def rk4Cubic (x : ℝ) : ℝ := x ^ 3 - 4 * x ^ 2 + 12 * x - 24

theorem rk4_factor (x : ℝ) : rk4 x - 1 = x * rk4Cubic x / 24 := by
  unfold rk4 heun rk4Cubic
  ring

theorem rk4Cubic_strictMono : StrictMono rk4Cubic := by
  intro x y h
  have hp : 0 < x ^ 2 + x*y + y ^ 2 - 4*(x+y) + 12 := by
    nlinarith only [sq_nonneg (x - y), sq_nonneg (3*(x+y) - 8)]
  unfold rk4Cubic
  nlinarith only [mul_pos (sub_pos.mpr h) hp]

/-- A rational enclosure of the RK4 endpoint, independent of machine arithmetic. -/
theorem rk4_root_exists :
    ∃ r : ℝ, r ∈ Set.Ioo (27852935634052816 / 10^16) (27852935634052817 / 10^16) ∧
      rk4Cubic r = 0 := by
  have hc : Continuous rk4Cubic := by unfold rk4Cubic; fun_prop
  let a : ℝ := 27852935634052816 / 10^16
  let b : ℝ := 27852935634052817 / 10^16
  have hab : a ≤ b := by norm_num [a, b]
  have h0 : (0 : ℝ) ∈ Set.Ioo (rk4Cubic a) (rk4Cubic b) := by
    constructor <;> norm_num [a, b, rk4Cubic]
  exact intermediate_value_Ioo hab hc.continuousOn h0

/-- The magnitude of the left endpoint of the RK4 stability interval on the real axis. -/
def rk4Radius : ℝ := Classical.choose rk4_root_exists

theorem rk4Radius_spec :
    rk4Radius ∈ Set.Ioo (27852935634052816 / 10^16) (27852935634052817 / 10^16) ∧
      rk4Cubic rk4Radius = 0 :=
  Classical.choose_spec rk4_root_exists

theorem rk4Radius_pos : 0 < rk4Radius :=
  lt_trans (by norm_num) rk4Radius_spec.1.1

theorem rk4_root_unique {r : ℝ} (h : rk4Cubic r = 0) : r = rk4Radius :=
  rk4Cubic_strictMono.injective (h.trans rk4Radius_spec.2.symm)

theorem heun_abs_le_one_iff {x : ℝ} (hx : 0 ≤ x) : |heun x| ≤ 1 ↔ x ≤ 2 := by
  rw [abs_of_pos (heun_pos x)]
  unfold heun
  constructor
  · intro h
    apply le_of_not_gt
    intro hgt
    nlinarith only [h, mul_pos (lt_trans (by norm_num : (0 : ℝ) < 2) hgt) (sub_pos.mpr hgt)]
  · intro h
    nlinarith only [mul_nonneg hx (sub_nonneg.mpr h)]

theorem rk4_abs_le_one_iff {x : ℝ} (hx : 0 ≤ x) : |rk4 x| ≤ 1 ↔ x ≤ rk4Radius := by
  rw [abs_of_pos (rk4_pos x)]
  constructor
  · intro h
    apply le_of_not_gt
    intro hgt
    have hp := rk4Cubic_strictMono hgt
    rw [rk4Radius_spec.2] at hp
    nlinarith only [h, rk4_factor x, mul_pos (lt_trans rk4Radius_pos hgt) hp]
  · intro h
    have hp := rk4Cubic_strictMono.monotone h
    rw [rk4Radius_spec.2] at hp
    nlinarith only [rk4_factor x, mul_nonpos_of_nonneg_of_nonpos hx hp]

variable {ι : Type*} [Fintype ι] [Nonempty ι] {N : ι → ℕ} {D dt : ℝ} {h : ι → ℝ}

/-- A modal stability interval transfers to the entire grid via the fastest rate. -/
theorem modal_stable_iff {R : ℝ → ℝ} {radius : ℝ}
    (interval : ∀ {x : ℝ}, 0 ≤ x → (|R x| ≤ 1 ↔ x ≤ radius))
    (cells : ∀ i, 2 ≤ N i) (hD : 0 < D) (hh : ∀ i, 0 < h i) (ht : 0 ≤ dt) :
    (∀ k : (i : ι) → Fin (N i), |R (dt * rate D h k)| ≤ 1) ↔
      dt ≤ radius / rate D h (fastest N cells) := by
  rw [le_div_iff₀ (fastest_pos cells hD hh)]
  constructor
  · intro hs
    exact (interval (mul_nonneg ht (fastest_pos cells hD hh).le)).mp (hs _)
  · intro hs k
    apply (interval (mul_nonneg ht (rate_nonneg hD.le h k))).mpr
    exact (mul_le_mul_of_nonneg_left (rate_le_fastest cells hD.le h k) ht).trans hs

/-- Heun has the same sharp step limit as forward Euler. -/
theorem heun_stable_iff (cells : ∀ i, 2 ≤ N i) (hD : 0 < D) (hh : ∀ i, 0 < h i)
    (ht : 0 ≤ dt) :
    (∀ k : (i : ι) → Fin (N i), |heun (dt * rate D h k)| ≤ 1) ↔
      dt ≤ 2 / rate D h (fastest N cells) :=
  modal_stable_iff (R := heun) (radius := 2) (fun {_} hx => heun_abs_le_one_iff hx) cells hD hh ht

/-- The sharp classical RK4 step limit on grids with odd or even axes. -/
theorem rk4_stable_iff (cells : ∀ i, 2 ≤ N i) (hD : 0 < D) (hh : ∀ i, 0 < h i)
    (ht : 0 ≤ dt) :
    (∀ k : (i : ι) → Fin (N i), |rk4 (dt * rate D h k)| ≤ 1) ↔
      dt ≤ rk4Radius / rate D h (fastest N cells) :=
  modal_stable_iff (R := rk4) (radius := rk4Radius) (fun {_} hx => rk4_abs_le_one_iff hx) cells hD hh ht

/-- A fastest mode is unchanged at each method's own sharp step limit. -/
theorem gains_at_limits (cells : ∀ i, 2 ≤ N i) (hD : 0 < D) (hh : ∀ i, 0 < h i) :
    let r := rate D h (fastest N cells)
    heun (2 / r * r) = 1 ∧ rk4 (rk4Radius / r * r) = 1 := by
  dsimp only
  rw [div_mul_cancel₀ _ (fastest_pos cells hD hh).ne',
      div_mul_cancel₀ _ (fastest_pos cells hD hh).ne']
  constructor
  · norm_num [heun]
  · have hroot := rk4_factor rk4Radius
    rw [rk4Radius_spec.2, mul_zero, zero_div] at hroot
    exact sub_eq_zero.mp hroot

end

end PhyslibMathematicalPhysics.PeriodicDiffusion
