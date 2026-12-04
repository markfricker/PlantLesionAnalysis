# Plant Lesion Analysis: user guide

<!-- BEGIN GENERATED: version (refreshUserGuide; do not edit) -->
*Version 2.0. Needs MATLAB R2026b or later.*
<!-- END GENERATED: version -->

This guide is for people who want to **measure lesions on their scans**. It
takes you from a set of scanned leaves to a spreadsheet of leaf and lesion
measurements. You do not need to read or change any code. (For how the app
is built and how to change it, see the [README](../README.md).)

**Contents**

1. [What the program does](#1-what-the-program-does)
2. [Before you start](#2-before-you-start)
3. [Preparing and scanning leaves](#3-preparing-and-scanning-leaves)
4. [The app at a glance](#4-the-app-at-a-glance)
5. [Your first scan, step by step](#5-your-first-scan-step-by-step)
6. [Saving settings and analysing many scans](#6-saving-settings-and-analysing-many-scans)
7. [Understanding the results](#7-understanding-the-results)
8. [Checking accuracy against hand scores (Ground Truth tab)](#8-checking-accuracy-against-hand-scores-ground-truth-tab)
9. [Troubleshooting](#9-troubleshooting)
10. [Files the program reads and writes](#10-files-the-program-reads-and-writes)
11. [Without the app (scripts)](#11-without-the-app-scripts)
12. [Glossary of settings](#12-glossary-of-settings)

---

## 1. What the program does

From a flatbed scan of detached leaves (developed for *Magnaporthe* blast
on rice and barley), the program:

1. **finds the leaves** on the background (leaf segmentation),
2. **measures each leaf**: area, perimeter and colour, including a
   green-to-yellow ratio that tracks chlorosis,
3. **straightens each leaf** and removes the veins, so that lesions stand out,
4. **detects lesions**: small dark, elongated spots, found at several sizes,
5. **measures each lesion**: area, length, width, colour and darkness.

All sizes are given in mm and mm² when the scan records its resolution
(dpi), and in pixels otherwise.

## 2. Before you start

**You need**

- MATLAB **R2026b** or later (the app's file format requires it), with
  - Image Processing Toolbox
  - Statistics and Machine Learning Toolbox
  - Signal Processing Toolbox (used by *Remove veins*)
  - Parallel Computing Toolbox (optional, only to run batches in parallel)
- Memory: a full 800 dpi A4 scan needs about 3–5 GB while it is analysed.
  16 GB of RAM is a comfortable minimum.

**Opening the program**

1. Start MATLAB and go to the `PlantLesionAnalysis` folder.
2. Open the project (this puts all the program's folders on the path):

   ```matlab
   openProject('PlantLesionAnalysis.prj')
   ```

3. Start the app:

   ```matlab
   LesionApp
   ```

**Trying it out without your own scans:** `demos/makeSyntheticLeafScan.m`
makes an artificial scan of leaves with lesions that you can practise on.
The 20 reference scans in `tests/reference/images` are real rice scans
(3, 5 and 7 days post-inoculation), each with a crop already saved.

## 3. Preparing and scanning leaves

How the program works shapes how leaves should be scanned:

| Do | Why |
|---|---|
| Lay leaves **flat and roughly vertical** (tip up or down), not touching each other | Each leaf is rotated upright before lesion detection. Leaves that are already near-vertical are kept whole; strongly tilted leaves can be clipped. Touching leaves are measured as one leaf. |
| Use a **plain, light, even background** (white paper) | Leaves are found by being darker than the background. |
| Scan at **800 dpi** (the setting the defaults are tuned for) | Lesion sizes are searched for in pixels; a different resolution needs different lesion scales (see §5, step 6). |
| Save as **TIFF without JPEG compression** (LZW or no compression) | JPEG compression leaves 8×8 block artefacts that show up as tiny false lesions. If your scans are already JPEG-compressed, use the `scan800dpi_jpeg` profile (see §5). |
| Make sure the scanner **records the dpi** in the file (most do) | Sizes in mm are calculated from it. |
| Keep colour cards and labels **away from the leaves** | Anything green or yellow inside the analysed area can be taken for leaf. The *Auto* crop assumes leaves on the left of the scan and a colour card on the right. |
| Use the **same scanner and settings** across an experiment | Colour and darkness measurements are only comparable between scans taken the same way. |

## 4. The app at a glance

```
+---------------------+------------------------------------------------+
|  Workflow tabs      |   View A                 View B                |
|                     |   (draw here)            (second view)         |
|  File | Leaves |    |                                                |
|  Lesions | Results  +------------------------------------------------+
|  | Ground Truth     |   Image controls: what each view shows,        |
|                     |   Outlines, Link views, Fit, Brighten          |
|                     +------------------------------------------------+
|                     |   Status line: what the app is doing, or       |
|                     |   what it is waiting for                       |
|                     +------------------------------------------------+
|                     |   Plot 1        Plot 2        Plot 3           |
+---------------------+------------------------------------------------+
```

- **The tabs on the left** follow the order of the work: **File** →
  **Leaves** → **Lesions** → **Results**. The **Ground Truth** tab is for
  hand-scoring lesions to check the analysis (§8).
- **Two image views.** Each has a dropdown to choose what it shows (the
  scan, the crop, the leaf mask, the lesion mask, the overlay, and so on).
  Only images that have been calculated are listed. A second dropdown shows
  *all* channels, a single channel (1, 2 or 3; for HSV images these are hue,
  saturation and value) or an inverted image.
- **Drawing** (crop, colour samples, calibration line, mask edits) is
  always done in **view A**, which switches to the right image itself. Press
  **Esc** to cancel a drawing.
- **Zoom and pan** with the toolbar that appears at the top right of each
  view. With **Link views** ticked, both views zoom and pan together when
  they show images of the same size. **Fit** shows the whole image again.
- **Outlines** draws the crop rectangle, the colour-sample rectangles, the
  mask edits and the leaf numbers on the views.
- **Brighten** lifts dark areas of the displayed image. It is for viewing
  dark leaves only and does **not** change the analysis.
- **The status line**, between the image controls and the plots, says what
  to do next while the app is waiting for you to draw, and reports when
  steps have finished.

**How steps are run.** Each button runs its own step *and any earlier step
that is out of date*. If you change a setting, the steps that depend on it
are marked out of date (the status line says so) and are rerun the next
time you press a run button further along. You never have to remember
which earlier step to rerun yourself.

Every setting has a tooltip: hover over a control to see what it does.

## 5. Your first scan, step by step

### Step 1: open a scan (File tab)

1. Click **Folder...** and choose the folder that holds your scans. They are
   listed under **In folder**. The tick boxes above the list choose which
   file types are listed: **\*.tif**, **\*.png**, **\*.jpg**, or **All image
   types** (every format MATLAB can read). Overlay and mask images the
   program has written itself are never listed.
2. Highlight scans (Ctrl- or Shift-click for several) and click **>** to
   put them in the **Selected** list on the right, or double-click a scan.
   **>>** adds every scan in the folder. **<** takes the highlighted scan off
   the list and **<<** empties it.
3. Click a scan in **Selected** to open it. When no scan is open yet, the
   first scan you add is opened for you. The open scan's name is shown under
   the lists.

View A shows the whole scan, and the image size appears under the file name.
Tick **Rotate 90** if your leaves lie horizontally on the scan.

### Step 2: choose a profile and check the scale (File tab)

- **Profile**: a set of starting settings for a type of scan, kept in the
  `configs` folder.
  - `scan800dpi`: 800 dpi A4 scans. This is the default.
  - `scan800dpi_jpeg`: the same, with colour smoothing for scans that went
    through JPEG compression.
  - `defaults`: the program's built-in settings.
- **Calibration**: by default sizes come from the dpi stored in the scan.
  The panel shows the resulting scale in mm per pixel.
  - If the scan has no dpi, scan a ruler with the leaves, click **Draw
    line**, draw along a known length of the ruler in view A, and type that
    length in **Length (mm)**.
  - **From image dpi** switches back to the file's dpi.
  - Untick **Use** to work in pixels.

> **Shortcut:** once a scan's settings are right, **Run current** (File
> tab) runs everything from crop to lesions on the open scan in one go, with
> the settings shown on the tabs. **Run all** does the same for every scan
> in *Selected* (see section 6).

### Step 3: crop to the leaves (Leaves tab, *Crop* panel)

Analysing only the part of the scan with leaves on it is faster and avoids
picking up labels or colour cards.

- **Draw**: drag a rectangle round the leaves in view A.
- **Auto**: finds the leaves for you. It searches only the left part of
  the scan (made for scans with a colour card on the right), so always check
  the yellow rectangle it draws.
- **Whole image**: no crop.

Then click **Crop**. Other options:

- **Colour smoothing (JPEG scans)**: tick this for JPEG-compressed scans.
  It smooths the colour but not the brightness, which removes the tiny
  false lesions caused by compression blocks. **Sigma** sets how much it
  smooths (1.5 suits most JPEG files).
- **Sub-sample** with a **Kernel**: shrinks the image to make it faster.
  Only use this for quick trials, because it changes lesion sizes in pixels
  (and the mm scale is not adjusted for it).

### Step 4: colour reference and shading (Leaves tab; optional)

**Colour reference** samples are small rectangles drawn on the crop.

- **Background**: a patch of bare paper. This one is needed by the `bk - SD`
  and `bk + SD` segmentation methods and by **Shading**.
- **Leaf**: healthy leaf tissue.
- **Lesion**: a necrotic lesion.

Leaf and lesion samples are only used as reference lines on the plots. The
table shows the mean and SD of each colour channel in each sample.
**Clear** removes them all.

**Shading** corrects uneven lighting across the scan, for example a
darker edge. Draw a **Background** sample first, then tick **Shading**.

### Step 5: find the leaves (Leaves tab, *Leaf segmentation* panel)

Leaves are the pixels that meet **every** ticked criterion. Each criterion
compares one **Channel** (red, green, blue: 0–255; hue, saturation,
intensity: 0–1) with a threshold.

| Method | Leaf pixels are those where the channel is... |
|---|---|
| `auto` | below a threshold chosen automatically (Otsu's method) |
| `bk - SD` | below the background mean minus *SD x* times the background SD |
| `bk + SD` | above the background mean plus *SD x* times the background SD |
| `>`, `<`, `>=`, `<=`, `==`, `~=` | compared with the number in **Value** |

The default (blue, `auto`) works for green leaves on white paper: leaves are
darker than paper in the blue channel. The **Used** column shows the
threshold actually applied.

After thresholding, holes are filled, edges smoothed, and pieces smaller than
**Min area** pixels removed (dust, specks, cut-off fragments).

Click **Segment**, then set a view to **Leaf mask** to check the result.

**Fixing the mask by hand (*Edit leaf mask* panel).** Edits are applied
straight away and saved with the scan's settings.

- **Erase line**: click points along a line, then double-click to finish.
  Use it to **separate two touching leaves**.
- **Add line**: joins up a leaf that was broken in two.
- **Add area / Erase area**: click round an area, then double-click to
  close it. Use these to add a missed part of a leaf or remove a label,
  tape or shadow.
- **Line width** sets the thickness of drawn lines.
- **Undo** reverses the last edit and **Clear all** removes them all.
- **Load r6 edits...** imports an edit file from the old Mgpath program.

### Step 6: leaf colour and lesion detection (Lesions tab)

**Leaf colour (hue).** Hue runs from 0 to 1. Yellow is around 0.1–0.16 and
green around 0.17–0.24. **Range** and **step** set the hue histogram, and
the **Yellow band** and **Green band** set which pixels count as yellow and
green for each leaf's green-to-yellow ratio. To set the bands from your own
leaves, click **Sample hue** and draw rectangles on yellow and on green
tissue. Each sample's histogram is drawn in plot 1 with the current bands
marked. Press Esc to stop.

**Pre-processing.**

- **Align leaves** rotates each leaf upright. Lesions are elongated along
  the leaf, and detection relies on that.
- **Remove veins** removes the stripes that veins make along the leaf.
- **Border** shrinks each leaf by this many pixels, so that the dark leaf
  edge is not taken for lesions.

**Lesion detection.** A filter shaped like an elongated spot is run over
the leaf at several sizes. Wherever the image matches it, the spot is
marked as lesion.

| Setting | What it does | Change it when |
|---|---|---|
| **Hue / Saturation / Value** and `neg` / `pos` | Which channels the filter looks at; `neg` = lesions are lower (darker, browner) than healthy leaf | Rarely; the defaults (hue and value, `neg`) suit necrotic lesions |
| **Scale** ... **to** ... | Smallest and largest lesion width searched for, in pixels (7–13 px ≈ 0.2–0.4 mm at 800 dpi) | Your lesions are much bigger or smaller, or your scans are not 800 dpi (scale in proportion to the dpi) |
| **Aspect** | How many times longer than wide the lesions are | Lesions are rounder (lower it) or longer (raise it) |
| **Min response** | How strongly a spot must stand out to count | Too many faint false lesions (raise it) or faint lesions missed (lower it) |
| **Peak fraction** | How much of each spot, from its centre outwards, counts as lesion | Lesion outlines too large (raise it) or too small (lower it) |

**Lesion profile** helps choose the scales. Click on a lesion in view A,
and the plots show the area around it and its hue, saturation and value
across and along the leaf. Click on more lesions, then press Esc.

Click **Detect lesions**. This runs leaf measurement, alignment, vein
removal and detection. Set a view to **Overlay** to see the detected lesions
outlined on the straightened leaves, and to **Leaves** to see the leaf
numbers used in the tables.

### Step 7: look at and export the results (Results tab)

- The dropdown chooses the table: **Leaves** (one row per leaf), **Lesions**
  (one row per lesion) or **Steps** (time taken by each step).
- **Plots**:
  - **Leaves**: area, mean hue and green-to-yellow ratio per leaf.
  - **Lesion sizes**: area histogram, length against width, lesions per
    leaf.
  - **Lesion darkness**: darkness histograms, and darkness against size.
  - **Hue histograms**: hue histogram of each leaf, with the bands marked.

  Tick **mm** for calibrated sizes and **log** for log scales.
- **Export**:
  - **Results to Excel...** writes one workbook with the sheets *Summary*,
    *Leaves*, *Lesions* and *Parameters*. *Parameters* lists every setting
    used, so the file records exactly how it was made.
  - **Save images...** writes the overlay, leaf mask and lesion mask as PNG.
  - **To workspace** puts `lesionResults` and `lesionParams` in the MATLAB
    workspace.

## 6. Saving settings and analysing many scans

**Settings are kept per scan.** **Save for scan** (File tab, *Parameters*
panel) writes `<scan name>_parameters.mat` beside the scan. It holds
everything you set for that scan that differs from the profile: the crop,
the colour samples, the mask edits and any changed setting. When you open
the scan again, or run a batch, these settings are loaded automatically.

Other buttons in the *Parameters* panel:

- **Save as...** saves the current settings to a file of your choice. Put
  one in `configs` to make a new profile, which then appears in the
  *Profile* list.
- **Load...** applies a saved settings file.
- **Defaults** returns to the profile's settings and forgets the scan's own.
- **Edit all...** opens a table of every setting, including fixed numbers
  that have no control on the tabs (filter sizes and so on). It shows each
  setting's value, the profile's value and the allowed range. Change values
  there and click **Apply**.

The label under the buttons says where the current settings came from.

**Suggested workflow for an experiment**

1. Open a few typical scans and find settings that work for all of them.
   Save those as a profile with **Save as...** in `configs`.
2. For every scan: open it, set its crop (and any mask edits), check the
   leaf mask, and click **Save for scan**.
3. Put all the scans in **Selected** and click **Run all** (File tab).
   If the open scan's settings have changed since you saved them, you are
   asked whether to save them first.

**Run all** analyses every scan in *Selected* with the chosen profile
plus each scan's own saved settings. Results go to a `results` folder
beside the first scan:

- `lesion_results_<date-time>.xlsx`: a *Summary* sheet with one row per
  scan (leaves, leaf area, lesions, lesion area, % of leaf area that is
  lesion, and whether the scan succeeded), and *Leaves* and *Lesions* sheets
  for all scans together, with a *Scan* column.
- `<scan>_overlay.png` for each scan (untick **Save overlay images** to
  skip them). Look through these to check that nothing went wrong.
- `lesion_batch_<date-time>.txt`: a log. A scan that fails is recorded here,
  and the batch carries on with the rest.

An 800 dpi A4 scan takes about 10–12 s.

## 7. Understanding the results

Positions (X, Y) are in pixels. Lesion positions refer to the
**straightened** leaves, the image shown as *Aligned* or *Overlay*. Columns
ending in `_mm` are in mm or mm²; the same names without `_mm` are in
pixels.

### Leaves table

| Column | Meaning |
|---|---|
| `ID` | Leaf number, as shown on the *Leaves* view |
| `Area`, `Area_mm` | Leaf area |
| `Perimeter`, `Perimeter_mm` | Leaf outline length |
| `X`, `Y` | Leaf centre |
| `IDColour` | Colour used for this leaf in plots and views (R, G, B) |
| `MeanHue`, `MeanColour` | Mean hue of the leaf (0–1; lower = yellower) |
| `ModeColour` | Most common hue |
| `MaxInt` | Brightness of the leaf's brightest tissue (mean of its 1000 brightest pixels; 0–1) |
| `GYRatio` | (green − yellow) / (green + yellow) pixel counts in the two hue bands: +1 = all green, −1 = all yellow |
| `Kurtosis`, `Skew` | Shape of the leaf's hue histogram |

### Lesions table

| Column | Meaning |
|---|---|
| `ID` | Lesion number |
| `Leaf` | Leaf the lesion is on (matches the Leaves table `ID`) |
| `Area`, `Area_mm` | Lesion area |
| `X`, `Y` | Lesion centre, weighted towards its darkest part |
| `MajorAx(_mm)`, `MinorAx(_mm)` | Lesion length and width (of the best-fitting ellipse) |
| `Max/Mean/MinRed`, `...Green`, `...Blue` | Colour inside the lesion, 0–255 |
| `Max/Mean/MinHue`, `...Sat` | Hue and saturation inside the lesion, 0–1 |
| `Max/Mean/MinInt` | **Darkness** inside the lesion, 1 − brightness: higher = darker |
| `Max/Mean/MinNormInt` | Darkness relative to the healthy tissue of the same leaf, which allows for leaves that are darker or lighter overall |

### Summary (Excel export and batch)

`Leaves`, `LeafArea_mm2`, `Lesions`, `LesionArea_mm2`, `LesionPct` (lesion
area as % of leaf area), `mmPerPixel`; batches add `Status`, `Message`
and `Seconds` per scan.

## 8. Checking accuracy against hand scores (Ground Truth tab)

Use this tab to check how well the detection works on your material, and
to compare settings. You mark lesions by hand, and the program compares its
detections with your marks.

**While the tab is open**, view A shows an overview of the crop, and view B
is where you mark. Click view A to move view B to that spot. The analysis'
own lesions are hidden while you score, so they cannot influence you.

1. Type your name in **Scorer**.
2. **Add region**: draw a rectangle in view B. **Mark every lesion inside
   it.** The program counts anything it finds in a region without a mark as
   a false detection, so a region must be scored completely. A few regions
   of about 1–3 cm per scan are enough to start. Include healthy and
   diseased leaves, and each time point.
   - Regions are listed on the tab. Click one in the list (or click
     **Show region**) to move view B back to it.
   - **Delete region** removes the highlighted region and the lesion marks
     inside it (it asks first). Healthy-leaf and background paint stays.
   - **Whole crop** zooms view A out to the whole crop again.
3. Choose what a click means with **Click**, or with keys **1–5**:
   - **lesion**: click the centre of each lesion.
   - **uncertain**: for lesions you are not sure about; these count neither
     way. A right-click also marks a lesion as uncertain.
   - **healthy leaf (paint)** and **background (paint)**: press and drag
     to paint over areas that are definitely *not* lesion, anywhere (no
     region needed). **Brush** sets the stroke width.
   - **delete**: removes the mark nearest the click.
4. Optionally click **Outline** and draw round a few lesions. The program
   then also checks how well it gets lesion **areas** right.
5. Corrections:
   - **Shift+click** removes the nearest mark or stroke.
   - **Erase area** removes everything inside a rectangle.
   - **Undo** (or **Ctrl+Z**) reverses the last change.
6. **Save** writes `<scan>_scores.mat` beside the scan. Scores are reopened
   with the scan, and they stay valid if you later change the crop.
7. **Evaluate** runs the analysis (if needed) and reports:
   - **Precision**: the fraction of detections that are real lesions.
   - **Recall**: the fraction of real lesions that were detected.
   - **F1**: a single figure combining the two.
   - Why each missed lesion was missed: not on the leaf mask, in the
     excluded border, merged with a neighbour, or not detected.
   - How much painted healthy leaf was called lesion, and how much painted
     background was called leaf.

   **Tolerance** is how far, in pixels, a detection may be from your mark
   and still count as a match.
8. Tick **Show on views** to see the comparison:
   - green circle: lesion found
   - red circle: lesion missed
   - magenta diamond: false detection

Change a setting on the Lesions tab and click **Evaluate** again to see
whether it helped.

## 9. Troubleshooting

| Problem | What to try |
|---|---|
| The background or a large patch is taken as leaf | Draw a **Background** sample and use `bk - SD` in place of `auto`, or add a second criterion. Tick **Shading** if one side of the scan is darker. Remove what is left with **Erase area**. |
| Parts of pale or yellow leaves are missing from the mask | Try another channel or method, or lower *SD x*. Use **Add area** for the rest. |
| Two leaves are measured as one | They touch. Separate them with **Erase line**, or lay them apart when scanning. |
| Specks or labels are counted as leaves | Raise **Min area**, crop more tightly, or remove them with **Erase area**. |
| Part of a leaf is cut off after alignment | The leaf was tilted on the scan. Re-scan with leaves more vertical, or untick **Align leaves**. |
| Many tiny false lesions in a regular pattern | The scan was JPEG-compressed. Tick **Colour smoothing** or use the `scan800dpi_jpeg` profile. |
| False lesions along leaf edges | Raise **Border**. |
| False lesions along veins | Make sure **Remove veins** is ticked. |
| Faint lesions missed | Lower **Min response**, and check **Scale** with **Lesion profile**. |
| Neighbouring lesions found as one | Lower the largest **Scale** or raise **Peak fraction**. |
| Sizes are in pixels, not mm | The scan has no dpi recorded. Calibrate with **Draw line** on a ruler. |
| A setting change seems to have no effect | Press the run button for that step (or **Detect lesions** / **Run current**). Changes take effect only when steps are rerun. |
| A scan failed in a batch | See the `lesion_batch_*.txt` log in the `results` folder. Open that scan in the app to find the problem. |
| The app runs out of memory | Close other programs and crop tightly. For batches, run in serial or with fewer parallel workers. |

## 10. Files the program reads and writes

| File | Where | What |
|---|---|---|
| `<scan>_parameters.mat` | beside the scan | that scan's own settings (**Save for scan**) |
| `<scan>_scores.mat` | beside the scan | hand scores (Ground Truth tab) |
| `configs/*.mat` | project | profiles: shared starting settings |
| `results/lesion_results_<time>.xlsx` | beside the scans | batch results |
| `results/lesion_batch_<time>.txt` | beside the scans | batch log |
| `results/<scan>_overlay.png` | beside the scans | batch overlay images |
| `<scan>_results.xlsx`, `<scan>_overlay.png`, `_leafmask.png`, `_lesionmask.png` | where you choose | exports from the Results tab |

Settings files only store what differs from the profile, so they are small
and easy to keep with the scans.

## 11. Without the app (scripts)

To analyse a folder of scans without opening the app:

```matlab
openProject('PlantLesionAnalysis.prj')
lesionBatchRun('D:\scans', 'Profile', 'configs\scan800dpi.mat')
```

This uses each scan's `_parameters.mat` if it has one, and writes the same
`results` folder as **Run all**. If you have the Parallel Computing
Toolbox, add `'UseParallel', true` to analyse several scans at once (allow
3–5 GB of memory per worker; choose the number with `'Workers', n`).

For one scan, keeping every intermediate image:

```matlab
p = lesionParameters('configs\scan800dpi.mat', 'D:\scans\scan1_parameters.mat');
r = lesionPipelineRun('D:\scans\scan1.tif', p);
r.leafTable, r.lesionTable
imshow(lesionOverlayImage(r.cropAligned, r.lesionMask, r.analysisMask))
```

Type `help lesionBatchRun` or `help lesionPipelineRun` in MATLAB for all
options.

## 12. Glossary of settings

Settings are grouped as `area.module.step.name`. This is the name shown in
**Edit all...** and in the *Parameters* sheet of an Excel export.

<!-- BEGIN GENERATED: settings (refreshUserGuide; do not edit) -->
| Setting | Control | Default | Allowed |
|---|---|---|---|
| `file.main.load.rotate` | Image: Rotate 90 | off | on / off |
| `file.main.calibration.use` | Calibration: Use | on | on / off |
| `file.main.calibration.source` | Calibration: Draw line / From image dpi | `dpi` | `dpi`, `line` |
| `file.main.calibration.line` | drawn in view A | none | drawn |
| `file.main.calibration.lengthMm` | Calibration: Length (mm) | 1 | ≥ 0 |
| `process.main.crop.roi` | drawn in view A | none | drawn |
| `process.main.crop.subsampleUse` | Crop: Sub-sample | off | on / off |
| `process.main.crop.subsampleKernel` | Crop: Kernel | 3 | `3`, `5`, `7`, `9`, `11`, `13`, `15` |
| `process.main.crop.colourSmoothUse` | Crop: Colour smoothing (JPEG scans) | off | on / off |
| `process.main.crop.colourSmoothSigma` | Crop: Sigma | 1.5 | 0.3–10 |
| `process.main.reference.backRoi` | drawn in view A | none | drawn |
| `process.main.reference.leafRoi` | drawn in view A | none | drawn |
| `process.main.reference.lesionRoi` | drawn in view A | none | drawn |
| `process.background.shading.use` | Colour reference: Shading | off | on / off |
| `process.background.shading.subsample` | *Edit all...* only | 5 | ≥ 1, whole |
| `process.background.shading.erodeSize` | *Edit all...* only | 5 | ≥ 1, whole |
| `process.background.shading.smoothSize` | *Edit all...* only | 15 | ≥ 1, whole |
| `leaf.segmentation.criterion1.use` | Leaf segmentation: Use | on | on / off |
| `leaf.segmentation.criterion1.channel` | Leaf segmentation: Channel | `blue` | `red`, `green`, `blue`, `hue`, `saturation`, `intensity`, `area` |
| `leaf.segmentation.criterion1.method` | Leaf segmentation: Method | `auto` | `auto`, `bk - SD`, `bk + SD`, `>`, `<`, `==`, `>=`, `<=`, `~=` |
| `leaf.segmentation.criterion1.value` | Leaf segmentation: Value | 1 | any number |
| `leaf.segmentation.criterion2.use` | Leaf segmentation: Use | off | on / off |
| `leaf.segmentation.criterion2.channel` | Leaf segmentation: Channel | `red` | `red`, `green`, `blue`, `hue`, `saturation`, `intensity`, `area` |
| `leaf.segmentation.criterion2.method` | Leaf segmentation: Method | `auto` | `auto`, `bk - SD`, `bk + SD`, `>`, `<`, `==`, `>=`, `<=`, `~=` |
| `leaf.segmentation.criterion2.value` | Leaf segmentation: Value | 1 | any number |
| `leaf.segmentation.criterion3.use` | Leaf segmentation: Use | off | on / off |
| `leaf.segmentation.criterion3.channel` | Leaf segmentation: Channel | `red` | `red`, `green`, `blue`, `hue`, `saturation`, `intensity`, `area` |
| `leaf.segmentation.criterion3.method` | Leaf segmentation: Method | `auto` | `auto`, `bk - SD`, `bk + SD`, `>`, `<`, `==`, `>=`, `<=`, `~=` |
| `leaf.segmentation.criterion3.value` | Leaf segmentation: Value | 1 | any number |
| `leaf.segmentation.criteria.sdFactor` | Leaf segmentation: SD x | 3 | `0`, `1`, `2`, `3`, `4`, `5`, `6` |
| `leaf.segmentation.cleanup.medianSize` | *Edit all...* only | 5 | ≥ 1, whole |
| `leaf.segmentation.cleanup.minAreaUse` | Leaf segmentation: Min area | on | on / off |
| `leaf.segmentation.cleanup.minArea` | Leaf segmentation: Min area | 10000 | ≥ 0, whole |
| `leaf.segmentation.edit.use` | set by editing the leaf mask | off | on / off |
| `leaf.segmentation.edit.lineThickness` | Edit leaf mask: Line width | 3 | `1`, `2`, `3`, `4`, `5`, `6` |
| `leaf.segmentation.edit.addLine` | drawn in view A | none | drawn |
| `leaf.segmentation.edit.delLine` | drawn in view A | none | drawn |
| `leaf.segmentation.edit.addArea` | drawn in view A | none | drawn |
| `leaf.segmentation.edit.delArea` | drawn in view A | none | drawn |
| `leaf.colour.hueScale.min` | Leaf colour (hue): Range | 0.08 | 0–1 |
| `leaf.colour.hueScale.max` | Leaf colour (hue): Range | 0.25 | 0–1 |
| `leaf.colour.hueScale.increment` | Leaf colour (hue): step | 0.005 | 0–1 |
| `leaf.colour.bands.yellowMin` | Leaf colour (hue): Yellow band | 0.09 | 0–1 |
| `leaf.colour.bands.yellowMax` | Leaf colour (hue): Yellow band | 0.16 | 0–1 |
| `leaf.colour.bands.greenMin` | Leaf colour (hue): Green band | 0.17 | 0–1 |
| `leaf.colour.bands.greenMax` | Leaf colour (hue): Green band | 0.24 | 0–1 |
| `leaf.colour.maxIntensity.nPixels` | *Edit all...* only | 1000 | ≥ 1, whole |
| `leaf.process.align.use` | Pre-processing: Align leaves | on | on / off |
| `leaf.process.veins.use` | Pre-processing: Remove veins | on | on / off |
| `leaf.process.veins.medianLength` | *Edit all...* only | 50 | ≥ 1, whole |
| `leaf.process.veins.smoothSize` | *Edit all...* only | 7 | ≥ 1, whole |
| `leaf.process.mask.border` | Pre-processing: Border | 5 | ≥ 0, whole |
| `lesion.detection.hue.use` | Lesion detection: Hue | on | on / off |
| `lesion.detection.hue.sign` | Lesion detection: Hue | `neg` | `neg`, `pos` |
| `lesion.detection.saturation.use` | Lesion detection: Saturation | off | on / off |
| `lesion.detection.saturation.sign` | Lesion detection: Saturation | `neg` | `neg`, `pos` |
| `lesion.detection.intensity.use` | Lesion detection: Value | on | on / off |
| `lesion.detection.intensity.sign` | Lesion detection: Value | `neg` | `neg`, `pos` |
| `lesion.detection.scale.min` | Lesion detection: Scale | 7 | `5`, `7`, `9`, `11`, `13`, `15`, `17`, `19`, `21`, `23`, `25` |
| `lesion.detection.scale.max` | Lesion detection: to | 13 | `5`, `7`, `9`, `11`, `13`, `15`, `17`, `19`, `21`, `23`, `25`, `27`, `29`, `31`, `33`, `35`, `37`, `39`, `41`, `43`, `45`, `47`, `49`, `51` |
| `lesion.detection.scale.step` | *Edit all...* only | 2 | ≥ 1, whole |
| `lesion.detection.scale.aspect` | Lesion detection: Aspect | 3 | ≥ 0 |
| `lesion.detection.threshold.correlation` | Lesion detection: Min response | 0.05 | ≥ 0 |
| `lesion.detection.threshold.intensity` | Lesion detection: Peak fraction | 0.1 | 0–1 |
<!-- END GENERATED: settings -->
