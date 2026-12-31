# Working on physlib_MathematicalPhysics

Read the [README](README.md) first, then the index of the records, `.ai/memory/MEMORY.md`, and only the records that
the task needs. Prove something new only when Tony asks for it.

The shared repository, UI, documentation and build conventions are still being settled. Until they are, add no
architecture and no dependency pins beyond this skeleton.

## Scope

General, reusable results in mathematical physics, and only those. This isn't a library for all of mathematics: ask Tony
where a proof goes when it has no use in physics. Results about one field of physics go in the library for that field,
and proofs about an algorithm of [MathKit](https://github.com/TonyXTYan/MathKit) go in that kit's `lean/` folder.

## Build and check

```sh
lake exe cache get                          # prebuilt Mathlib
lake build
lake env lean scripts/CheckAxioms.lean      # no sorry, standard axioms only
lake env lean --run scripts/AgentDocs.lean  # writes docs/ again; commit the result
```

CI runs the same steps on every pull request. Report the last line of the axiom check with each result. Import each
new file in `PhyslibMathematicalPhysics.lean` and give it a row in the README table.

`docs/` is the [plain-text reference](docs/README.md), made from the compiled library. Write it again, after
`lake build`, whenever a statement or a docstring changes or a file is added. Never edit it by hand, and keep other files
out of it, because the script deletes other pages there. CI fails if it is out of date and prints the missing change as a
patch. Pull requests share it, so merge them one at a time and make `docs/` again on the next branch first.

`.github/workflows/docs-site.yml` makes the [website](https://tonyxtyan.github.io/physlib_MathematicalPhysics/) again
when the library or the README changes on `main`.

## Proofs

- Look in Mathlib, the pinned [Physlib fork](https://github.com/TonyXTYan/physlib) and the sister libraries first, so
  that nothing is proved twice. Prefer a direct import to a copy.
- No `sorry`, no `native_decide` and no added axioms: only `propext`, `Classical.choice` and `Quot.sound`.
- Say plainly which steps are still hypotheses, in the docstring, the README and the pull request, and check that
  something satisfies them. State units and sign conventions.
- A new file starts with this header:

  ```
  /-
  Copyright (c) 2026 Tony Yan. All rights reserved.
  Released under Apache 2.0 license as described in the file LICENSE.
  -/
  ```

- The `physlib_*` libraries share one Physlib commit and one version of Lean and Mathlib, so that they can be used
  together. Don't move these pins in one library alone. Work meant for Physlib itself goes through the fork.

## Changes and records

- `main` is Tony's. Work on a topic branch (`formalise/<topic>`, `fix/<topic>` or `docs/<topic>`) and open a pull
  request. It is merged only when its checks pass and Tony has agreed, for that pull request or in advance.
- Keep changes focused and ask before hard-to-reverse choices. Write in British English.
- Open questions stay in `.ai/memory/project_<topic>.md`. When Tony asks for or accepts a decision, record it with its
  reason in `.ai/memory/results/<yyyy-mm-dd>-<topic>.md`, with `date` and `status: settled` in the front matter, and
  add its line to the index.
- Move a superseded decision to `.ai/memory/deprecated/` with a dated note that links the replacement and says why.
  Never delete one. Session notes worth keeping go in `.ai/sessions/<yyyy-mm-dd>-<topic>/`.
- Everything here is public. Keep private project names, local paths, credentials and unpublished data out of files,
  commits and pull requests.
