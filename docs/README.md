# PhyslibMathematicalPhysics: reference in plain text

Start here to look up what this library proves without running Lean or opening a browser. It covers
26 theorems and 8 definitions (with structures and instances) in
3 files.

**How to find something**

- By name or keyword: search `docs/declarations.tsv`, one line per declaration with the columns `name`,
  `kind`, `page`, `source` and `summary`. For example `grep -i diffusion docs/declarations.tsv`.
- By topic: use the list of files below. Each page follows its Lean file from top to bottom.
- By formula: search all pages, for example `grep -rn "crossProductMatrix" docs/`.

**How to read an entry**

- The statement in the first code block is printed by Lean from the compiled library, with every variable
  and every hypothesis, also those that the source file declares once with `variable`. It is what is proved.
- `⋯` in a statement stands for a proof that Lean leaves out when it prints, never for a missing hypothesis.
- *Hypotheses* repeats the arguments that are propositions. A structure among the other arguments can carry
  more assumptions: they are the fields shown in its own entry.
- The text above the statement is the docstring from the source, a summary for readers. Where the two
  seem to differ, the statement counts.
- Definitions, structures and instances also show the text that defines them.
- A hypothesis is assumed, not proved. What the library as a whole assumes is in the
  [README](../README.md).

`lake env lean scripts/CheckAxioms.lean` checks that no declaration uses `sorry` or an axiom beyond
`propext`, `Classical.choice` and `Quot.sound`.

These files are generated: do not edit them. After a change to a statement or a docstring run
`lake build` and then `lake env lean --run scripts/AgentDocs.lean`, and commit the result. CI fails if
they are out of date.

**Files**

`LinearAlgebra/`

- [Powers of the cross product matrix](PhyslibMathematicalPhysics/LinearAlgebra/CrossProductMatrix.md): `PhyslibMathematicalPhysics.LinearAlgebra.CrossProductMatrix`, 2 theorems, 0 definitions

`NumericalAnalysis/`

- [Diffusion on a rectangular periodic grid](PhyslibMathematicalPhysics/NumericalAnalysis/PeriodicDiffusion.md): `PhyslibMathematicalPhysics.NumericalAnalysis.PeriodicDiffusion`, 8 theorems, 4 definitions
- [Heun and classical RK4 on the periodic heat equation](PhyslibMathematicalPhysics/NumericalAnalysis/RungeKuttaDiffusion.md): `PhyslibMathematicalPhysics.NumericalAnalysis.RungeKuttaDiffusion`, 16 theorems, 4 definitions
