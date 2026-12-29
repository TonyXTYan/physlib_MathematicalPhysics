/-
Copyright (c) 2026 Tony Yan. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Physlib.Mathematics.Modules.CrossProductMatrix

/-!
# Powers of the cross product matrix

Physlib's `Matrix.crossProductMatrix ω` acts on a vector as the cross product with `ω`. Its square and
its cube are given here. The cube is a multiple of the matrix itself, which is what lets the
exponential series of a rotation be summed.
-/

namespace PhyslibMathematicalPhysics

open Matrix

/-- The square is `ω ωᵀ - (ω ⬝ ω) 1`, the matrix form of `ω × (ω × v) = (ω ⬝ v) ω - (ω ⬝ ω) v`. -/
theorem crossProductMatrix_sq (ω : Fin 3 → ℝ) :
    crossProductMatrix ω ^ 2 = vecMulVec ω ω - (ω ⬝ᵥ ω) • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [crossProductMatrix, sq, Matrix.mul_apply, vecMulVec_apply, dotProduct,
      Fin.sum_univ_three] <;> ring

/-- The cube is `-(ω ⬝ ω)` times the matrix. -/
theorem crossProductMatrix_pow_three (ω : Fin 3 → ℝ) :
    crossProductMatrix ω ^ 3 = -(ω ⬝ᵥ ω) • crossProductMatrix ω := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [crossProductMatrix, pow_succ, Matrix.mul_apply, dotProduct, Fin.sum_univ_three] <;> ring

end PhyslibMathematicalPhysics
