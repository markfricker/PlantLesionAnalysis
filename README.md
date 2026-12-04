# PlantLesionAnalysis

MATLAB tools to quantify *Magnaporthe* lesions on rice and barley leaves from
scanned images: leaf segmentation, leaf colour (green-to-yellow) analysis,
multi-scale lesion detection and per-lesion measurements.

The original GUIDE program (`legacy/Mgpathv1r6.m`, 2013–2017) is being
rebuilt with the same layout as AnalyzER: processing in `core/` separate from
an App Designer front end, with a schema-based parameter system.

**New users:** start with the [user guide](docs/UserGuide.md) (scanning,
a first analysis step by step, batch runs, the results columns,
troubleshooting).

## Layout

| Folder | Contents |
|---|---|
| `LesionGUI` | the app: `LesionApp.m` + `LesionApp.xml` (R2026b plain-text App Designer format) and its logic in `LesionGUI/private` |
| `core/parameters` | `lesionParameterSchema` (factory defaults), `lesionParameterSchemaMeta` (option lists, bounds, tooltips), loading / saving / validation |
| `core/run` | one function per processing step (`lesionCropRun`, `lesionSegmentRun`, ..., `lesionMeasureRun`); `lesionPipelineStep` (one step, used by the app), `lesionPipelineRun` (all steps), `lesionBatchRun` (a folder of scans) |
| `core/dispatchers` | `lesionCriterionDispatcher` (leaf threshold criteria) |
| `core/display`, `core/utils` | `lesionOverlayImage`, `lesionAxesFill` (a zoomed image view fills its axes); `lesionHistCounts`, `lesionSuggestCrop`, hand-score mapping and evaluation |
| `utils` | `generateLesionApp.py` (one-off: created the first app files), `checkAppDesignerFormat.py` (from AnalyzER) |
| `configs` | experiment parameter profiles (`.mat`, see `configs/README.md`) |
| `legacy` | the GUIDE versions r3–r6 and their `ellipse.m` helper, unchanged; not on the project path |
| `debug` | `lesionLegacyRun` (runs r6 headless with scripted inputs), `lesion_reference_harness`, stubs, logs |
| `tests` | unit tests and the r6 reference outputs (`tests/reference`) |
| `demos` | `makeSyntheticLeafScan` and other examples |

## Running an analysis

In the app: `openProject('PlantLesionAnalysis.prj'); LesionApp`. Work through
the tabs: **1 File** (scans: Folder... lists a folder's scans of the ticked
file types, > / >>
put them in the Selected list, a click there opens one, Run current runs every
step on it and Run all runs the whole list, as in AnalyzER; profile, calibration), **2 Leaves**
(crop, colour reference, shading, leaf segmentation, mask edits), **3 Lesions**
(leaf colour bands, alignment and vein removal, lesion detection), **4 Results**
(tables, plots, export), **Ground Truth** (hand scores and comparison with the
analysis, see below). Sizes are in mm from the dpi recorded in the scan
(`file.main.calibration.source = 'dpi'`, the default); draw a line of known
length instead for an image without one. "Save for scan"
stores the scan's settings (crop, rectangles, edits, anything changed) as
`<scan>_parameters.mat` beside it; reopening the scan or a batch run uses them.

Without the app, or for a folder of scans:

```matlab
lesionBatchRun('D:\scans', 'Profile', 'configs\scan800dpi.mat')   % results\lesion_results_<time>.xlsx
```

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
  crop in `<name>_parameters.mat` (from `core/utils/lesionSuggestCrop`) on top of
  the `configs/scan800dpi.mat` profile (the scale, 25.4 mm per 800 pixels,
  comes from the dpi in each file).
  Everything else is r6's defaults.
- **Phase 1 (done):** the processing is in `core/` (`lesionPipelineRun`) and
  reproduces r6 exactly: all 81 r6 outputs on all 20 reference scans
  (`testLesionReferenceScans`) and on synthetic scans covering every step and
  option (`testLesionAgainstLegacy`). 7–12 s per scan, against r6's 19–27 s.
  Two r6 crashes are fixed (local criteria names, k-means with lesion /
  criteria features); r6's other quirks are kept and documented in each
  function so results stay identical. r6's local criteria and k-means
  clustering steps were later dropped (2026-12): their output fed nothing
  else and added no information on the test scans.
- **Phase 2 (done; opens cleanly in App Designer, 2026-11-30):** `LesionGUI/LesionApp`. It
  runs the same `lesionPipelineStep` as the headless pipeline (and
  `testLesionApp` checks its results are identical), adds batch runs, a
  parameter editor for every parameter, hue sampling and the lesion profile
  tool from r6, and keeps every drawn input in the parameters.
- **Phase 3 (done):** speed and memory, with results still identical to r6 on
  all 20 reference scans. Lesion detection runs the watershed on each group
  of responding pixels instead of the whole image (5-15x faster for that
  step); r6's 'enhanced' image is made on demand (`lesionEnhancedImage`);
  the aligned leaf stats no longer carry pixel lists; TIFF scans with a crop
  are read for the crop region only; `lesionPipelineRun(..., 'Keep',
  'results')` frees intermediates as soon as no later step needs them (batch
  runs use it); `lesionBatchRun(..., 'UseParallel', true)` runs one scan per
  worker. Measured on the same machine and scans (largest scan, 23 Mpx crop):

  | | Phase 2 | Phase 3 | Phase 3, `Keep 'results'` |
  |---|---|---|---|
  | time per scan | 16.5 s | 12.1 s | 11.2 s |
  | peak memory above start | 4.5 GB | 3.4 GB | 2.9 GB |
  | results kept | 2.8 GB | 2.1 GB | 0.2 GB |
  | 20 scans, batch | | 223 s serial | 71 s with 6 workers |

  Parallel runs can differ from serial ones in the last digit (~1e-16) of
  the leaf MeanHue / MeanColour only (thread count changes summation order).
- **Phase 4:** algorithm improvements, validated against hand-scored lesions
  (see "Scoring lesions by hand" below).
  - The reference scans went through JPEG compression before being saved as
    TIFF (8x8 blocks, colour at half resolution), which leaves tiny false
    lesions. `process.main.crop.colourSmoothUse` (off by default; on in
    `configs/scan800dpi_jpeg.mat`) smooths the colour, not the brightness,
    of the crop. On the first scored scan it lifts F1 from 0.79 to 0.83
    (precision 0.79 to 0.85, recall 0.79 to 0.82). New scans should be
    saved without JPEG compression.

## Scoring lesions by hand

Ground truth for Phase 4, in the app's **Ground Truth** tab (it replaces the
standalone `lesionScoringTool`). While the tab is open, view A is an overview
of the crop (click it to move the detail view, or onto a region) and view B
the detail view where all marking is done. Draw **regions**
and mark **every** lesion inside each one (left-click; right-click =
uncertain, counted neither way); optionally outline some lesions to check
areas. **Healthy leaf** and **background** are painted, Ilastik-style
(click types 3 and 4, keys 1-5 switch type): press and drag to paint a stroke
'Brush' scan pixels wide (a click paints a dot). Strokes can go anywhere and
label many pixels quickly: every healthy leaf pixel inside a detected lesion
or off the leaf mask, and every background pixel on the leaf mask, is
counted, and they are labelled training data for Phase 4
(`lesionScoreStrokePixels`). Shift+click removes the mark or stroke nearest
the click, **Erase area** removes everything inside a rectangle (both undo
with Ctrl+Z), and clicks in the corner where the axes toolbar appears are
ignored. For dark leaves, the **Brighten** slider (under the views, every
tab) lifts dark areas of the displayed image; it changes the display only,
not the analysis. Drawing a region or outline switches the toolbar zoom / pan off.
The tab does not show the analysis' lesions while you score. **Evaluate**
then runs the analysis if needed and compares it with the scores (precision,
recall, F1, why each miss was missed); **Show on views** marks found (green
circle), missed (red circle) and false-positive (magenta diamond) lesions, so
parameter changes can be judged on the spot. Anything the analysis finds inside a region without a mark is a
false positive, so a region must be scored completely. A few regions of
roughly 1-3 cm per scan, on healthy and diseased leaves and at each DPI, are
enough to start; at 7 DPI a 2 x 3 cm region can hold 50 or more lesions.
Scores are saved as `<scan>_scores.mat` beside the scan (scan pixel
coordinates, so they stay valid if the crop or alignment changes) and are
small enough to keep in git.

`debug/lesion_score_evaluation` runs the analysis on every scored scan and
reports precision, recall and F1, why each missed lesion was missed (not on a
leaf, outside the analysed area, merged with a neighbour, not detected),
for outlined lesions, area ratio and Dice overlap, and how many healthy leaf
points fall in a detected lesion or off the leaf mask and how many
background points fall on it. It is the yardstick for
every Phase 4 change; `override` in the script tries parameter changes.

Open with `openProject('PlantLesionAnalysis.prj')`. Developed on MATLAB R2026b
(required for the app's plain-text format) with the Image Processing and
Statistics and Machine Learning toolboxes.

## Editing the app

The same rules as AnalyzER:

- **Code** (what a button does, new behaviour): edit the functions in
  `LesionGUI/private`; each callback in `LesionApp.m` is one line that calls
  `appAction`, `appParameterChanged`, `appStartup` or `appClose`. These files can
  be edited at any time.
- **New components, callbacks or layout:** App Designer only (Design View), with
  `LesionApp.m` not open elsewhere. Give a new control that shows a parameter
  the shared `ParameterValueChanged` callback and add it to
  `LesionGUI/private/appBindings.m`; give a new button its own callback that
  calls `appAction(app, '<callback name>', event)` and add a case there.
- **Never rerun `utils/generateLesionApp.py`** once the app has been saved by
  App Designer: it would overwrite both files.
- After a scripted change to `LesionApp.m/.xml`, and after any App Designer
  save that adds components, run `python utils/checkAppDesignerFormat.py` and
  `runtests('testLesionAppFileFormat')`. Beyond AnalyzER's rules the checker
  knows that UIAxes are declared last and that a shared callback's header
  lists its components alphabetically. If App Designer still warns, its
  "View code differences" report shows the exact lines.
- `runtests('testLesionApp')` drives the app hidden through its whole workflow.
  Actions that wait for drawing or a file dialog accept the answer in place of
  the event (e.g. `app.CropDrawButtonPushed([x y w h])`), for scripting.

## Licence

See [`LICENSE`](LICENSE). `legacy/ellipse.m` is third-party code
(© 2006 David Long, BSD licence, `legacy/license.txt`).
