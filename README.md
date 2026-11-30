# PlantLesionAnalysis

MATLAB tools to quantify *Magnaporthe* lesions on rice and barley leaves from
scanned images: leaf segmentation, leaf colour (green-to-yellow) analysis,
multi-scale lesion detection and per-lesion measurements.

The original GUIDE program (`legacy/Mgpathv1r6.m`, 2013–2017) is being
rebuilt with the same layout as AnalyzER: processing in `core/` separate from
an App Designer front end, with a schema-based parameter system.

## Layout

| Folder | Contents |
|---|---|
| `core/parameters` | `lesionParameterSchema` (factory defaults), `lesionParameterSchemaMeta` (option lists, bounds, tooltips), loading / saving / validation |
| `core/run` | one function per processing step (`lesionCropRun`, `lesionSegmentRun`, ..., `lesionMeasureRun`) and `lesionPipelineRun`, which runs them all |
| `core/dispatchers` | `lesionCriterionDispatcher` (leaf threshold criteria) |
| `core/display`, `core/utils` | `lesionOverlayImage`; `lesionHistCounts` |
| `configs` | experiment parameter profiles (`.mat`, see `configs/README.md`) |
| `legacy` | the GUIDE versions r3–r6 and their `ellipse.m` helper, unchanged; not on the project path |
| `debug` | `lesionLegacyRun` (runs r6 headless with scripted inputs), `lesion_reference_harness`, stubs, logs |
| `tests` | unit tests and the r6 reference outputs (`tests/reference`) |
| `demos` | `makeSyntheticLeafScan` and other examples |

## Running an analysis

```matlab
p = lesionParameters('configs\scan800dpi.mat', 'scan1_parameters.mat');
r = lesionPipelineRun('scan1.tiff', p);   % results struct: leafTable, lesionTable, masks, ...
r.steps                                   % time and memory per step
imshow(lesionOverlayImage(r.cropAligned, r.lesionMask, r.analysisMask))
```

## Parameters

Nested `strand.module.step.field` struct, as in AnalyzER:

```matlab
p = lesionParameters();                                   % factory defaults
p = lesionParameters('configs\rice.mat', 'leaf1_parameters.mat');  % defaults + profile + dataset
lesionParameterSave('leaf1_parameters.mat', p);           % saves only what differs from defaults
```

## Status

- **Phase 0 (done):** the r6 reference harness. `debug/lesion_reference_harness`
  runs the unmodified r6 on every reference image and saves its outputs,
  timings and memory use. Reference set: 20 rice scans (Guy11; 3, 5 and 7 DPI;
  reps 1–3; 800 dpi, A4) in `tests/reference/images/Rep 1..3`, each with its
  crop in `<name>_parameters.mat` (from `debug/lesionSuggestCrop`) on top of
  the `configs/scan800dpi.mat` profile (calibration 25.4 mm per 800 pixels).
  Everything else is r6's defaults.
- **Phase 1 (done):** the processing is in `core/` (`lesionPipelineRun`) and
  reproduces r6 exactly: all 81 r6 outputs on all 20 reference scans
  (`testLesionReferenceScans`) and on synthetic scans covering every step and
  option (`testLesionAgainstLegacy`). 7–12 s per scan, against r6's 19–27 s.
  Two r6 crashes are fixed (local criteria names, k-means with lesion /
  criteria features); r6's other quirks are kept and documented in each
  function so results stay identical.
- **Phase 2:** App Designer front end.
- **Phase 3:** speed and memory.
- **Phase 4:** algorithm improvements, validated against hand-scored lesions.

Open with `openProject('PlantLesionAnalysis.prj')`. Developed on MATLAB R2026b
with the Image Processing and Statistics and Machine Learning toolboxes.

## Licence

See [`LICENSE`](LICENSE). `legacy/ellipse.m` is third-party code
(© 2006 David Long, BSD licence, `legacy/license.txt`).
