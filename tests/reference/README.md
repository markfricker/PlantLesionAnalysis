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

- `r6_summary.csv` — per scan: leaves, leaf area, lesions, lesion area and %,
  run time, and the first characters of r6's SHA-256.

The scans and the `_r6.mat` references are not in git (`.gitignore`): each
scan is ~100 MB, the references ~0.5 GB each (10.4 GB for the 20 rice scans),
and unpublished scans should not go to a public repository. Keep them on
shared storage and regenerate the references with the harness (about 25 s
per scan). The `_parameters.mat` files are in git, so the crops used are kept.

Current set: 20 rice scans (Guy11, 3/5/7 DPI, reps 1–3, 800 dpi A4). Crops
from `core/utils/lesionSuggestCrop`, checked by eye; in Rep 1 7DPI-004 a diagonal
leaf below the colour card is deliberately outside the crop (r6 assumes
near-vertical leaves).
