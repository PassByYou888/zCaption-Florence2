# zCaption-Florence2 demos

This folder holds the nine Pascal demos, two real test photos and the screenshots of a real run.

## Layout

- `pascal/_1800_Florence2_CLI/` - console demo (`_1800_Florence2_CLI.lpr`).
- `pascal/_NNNN_Florence2_<Role>/` - eight LCL windows, each `Cap*.lfm` + `Cap*.pas` + `.lpr`; see `LEDGER.md`.
- `pascal/common/` - shared demo core and theme unit; `pascal/zcore/` - bundled Z core units; `pascal/pmmake.pms` - build script.
- `assets/` - test photos; `screenshots/` - real captures written by the demos with `--shot`.

## Build

```powershell
.\scripts\build_pascal_demo.ps1
```

Runtime DLLs (`LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, `mimalloc-redirect.dll`) must sit in `pascal\Binary\` next to the executables; `scripts\fetch_runtime.ps1` copies them from a LingoFuse binary directory.

## Run

Set up a data root first (`docs/BUILD_AND_RUN.md`), then either start the service yourself (`scripts\start_service.ps1 -Background`) or let a demo start it (`Caption.Service.Manager` launches `caption_lf_service.py` when `ipc:caption` is not answering).

```powershell
.\demos\pascal\Binary\_1800_Florence2_CLI.exe --image=demos\assets\park_dog.jpg
.\demos\pascal\Binary\_1801_Florence2_Studio.exe --auto --image=demos\assets\park_dog.jpg --shot=demos\screenshots\1801_florence2_studio.png
.\scripts\run_caption_demos.ps1 -LabRoot <prepared data root>
```

Only one zCaption family service can own `ipc:caption` at a time.

## Test photos

- `assets/park_dog.jpg` - Pexels photo 7210524 by Blue Bird, 1280x853, Pexels License.
- `assets/small_dog.jpg` - Pexels photo, Pexels License.

Both are real photographs; no AI-generated image is presented as a real scene.

## Screenshots

- `screenshots/1801_florence2_studio.png` - Single-image caption workbench (_1801_Florence2_Studio)
- `screenshots/1802_florence2_detailladder.png` - Three-level detail ladder (_1802_Florence2_DetailLadder)
- `screenshots/1803_florence2_batch.png` - Batch describe queue (_1803_Florence2_Batch)
- `screenshots/1804_florence2_compare.png` - Same-image model comparison (_1804_Florence2_Compare)
- `screenshots/1805_florence2_gallery.png` - Gallery browser (_1805_Florence2_Gallery)
- `screenshots/1806_florence2_diag.png` - Service health check (_1806_Florence2_Diag)
- `screenshots/1807_florence2_captioncards.png` - Shareable caption card (_1807_Florence2_CaptionCards)
- `screenshots/1808_florence2_albumlab.png` - Album narrative (_1808_Florence2_AlbumLab)

Additional state captures sit next to each main screenshot: `<stem>_ready.png` is the window settled right after launch (service ready, before the run), and for image demos `<stem>_small_dog.png` is the same demo run on `demos\assets\small_dog.jpg`.
