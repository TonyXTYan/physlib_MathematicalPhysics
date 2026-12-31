# Powers of the cross product matrix

Module `PhyslibMathematicalPhysics.LinearAlgebra.CrossProductMatrix`, source [`PhyslibMathematicalPhysics/LinearAlgebra/CrossProductMatrix.lean`](../../../PhyslibMathematicalPhysics/LinearAlgebra/CrossProductMatrix.lean).

Physlib's `Matrix.crossProductMatrix ω` acts on a vector as the cross product with `ω`. Its square and
its cube are given here. The cube is a multiple of the matrix itself, which is what lets the
exponential series of a rotation be summed.

### `PhyslibMathematicalPhysics.crossProductMatrix_sq`

The square is `ω ωᵀ - (ω ⬝ ω) 1`, the matrix form of `ω × (ω × v) = (ω ⬝ v) ω - (ω ⬝ ω) v`.

```lean
theorem PhyslibMathematicalPhysics.crossProductMatrix_sq (ω : Fin 3 → ℝ) :
  Matrix.crossProductMatrix ω ^ 2 = Matrix.vecMulVec ω ω - (ω ⬝ᵥ ω) • 1
```

### `PhyslibMathematicalPhysics.crossProductMatrix_pow_three`

The cube is `-(ω ⬝ ω)` times the matrix.

```lean
theorem PhyslibMathematicalPhysics.crossProductMatrix_pow_three (ω : Fin 3 → ℝ) :
  Matrix.crossProductMatrix ω ^ 3 = -(ω ⬝ᵥ ω) • Matrix.crossProductMatrix ω
```
