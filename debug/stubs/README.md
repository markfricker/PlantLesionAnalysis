# Headless stubs for the legacy GUI

These let `debug/lesionLegacyRun.m` run the **unmodified**
`legacy/Mgpathv1r6.m` under `matlab -batch`, with scripted inputs instead of
the mouse.

`shadow/` holds stand-ins with the names of the MATLAB functions r6 uses to
wait for the user:

| Stub | Replaces | Returns |
|---|---|---|
| `imrect`, `imline`, `impoly` | drawing a rectangle / line / polygon | a `lesionStubRoi` whose `wait()` gives the next queued position |
| `uigetfile`, `uiputfile` | file dialogs | the next queued file name and folder |
| `inputdlg` | the calibration length prompt | the next queued text |
| `gcbo` | "object whose callback is running" | the r6 figure, so `guidata(gcbo, handles)` saves state as a real click would |
| `ginput`, `waitforbuttonpress`, `bwselect`, `errordlg` | open-ended mouse loops, error dialogs | an error, so a run never hangs |

`lesionLegacyRun` copies `legacy/` to a temporary folder and these files into
its `private/` subfolder. MATLAB uses private functions only for code in the
parent folder, so r6 gets the stand-ins while MATLAB's own code (r6's
overview panel uses the real `imrect`) and the rest of the session are
unaffected. The temporary copy is deleted when the run ends.

`lesionStubNext` (the scripted-input queue) and `lesionStubRoi` have unique
names and sit on the path while a run is in progress.

**Never add `shadow/` to the path**: `imrect`, `gcbo` and the others would
then replace the real functions everywhere.
