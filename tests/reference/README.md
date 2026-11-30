# Reference outputs (Phase 0)

Outputs of the unmodified legacy program (`legacy/Mgpathv1r6.m`), produced by
`debug/lesion_reference_harness.m`. The refactored pipeline in `core/` must
reproduce them.

- `images/` — the reference scans, each with its parameters saved by
  `lesionParameterSave` as `<image name>_parameters.mat` (crop and colour
  rectangles, thresholds, edits). With no images present the harness makes a
  synthetic scan (`demos/makeSyntheticLeafScan.m`).
- `<image name>_r6.mat` — the reference for each image: a `ref` struct with
  the parameters, the legacy file's SHA-256, each step's time and memory,
  and the outputs of each step (see `debug/lesionLegacyRun.m`).

The images and `.mat` files are not in git (`.gitignore`): scans and
references can be hundreds of MB, and unpublished scans should not go to a
public repository. Keep them on shared storage and regenerate the references
with the harness.
