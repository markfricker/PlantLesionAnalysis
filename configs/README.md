# Parameter profiles

Each `.mat` file in this folder is an **experiment parameter profile**: a
sparse set of parameter values that becomes the baseline for an experiment
(for example rice vs barley, or a particular scanner set-up). Same format and
layering as AnalyzER.

## Profiles

| Profile | Use |
|---|---|
| `scan800dpi.mat` | 800 dpi A4 scans: the factory defaults (the scale comes from the dpi in each file) |
| `scan800dpi_jpeg.mat` | the same, plus colour smoothing (`process.main.crop.colourSmoothUse`) for scans that went through JPEG compression, such as the 2026 reference set |

## Format

A `.mat` file containing a `parameterOverride` struct: a sparse nested struct
mirroring the parameter tree (`strand.module.step.field`, see
`core/parameters/lesionParameterSchema.m`), as written by
`lesionParameterSave`. A `parameterProfile` struct is also accepted.

## Layering

```
factory defaults  ⊕  selected profile      ← this folder
        → per-dataset saved values
                → ad-hoc override
                        = live parameters
```

`lesionParameters(profile, dataset, override)` builds the live set; a later
source wins. Every source is validated against the schema, so a misspelt or
out-of-range value is reported rather than ignored.
