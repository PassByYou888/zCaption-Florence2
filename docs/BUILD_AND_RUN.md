# zCaption-Florence2 - Build and Run

All commands are PowerShell (Windows x64). Run them from the repository root unless stated otherwise.

## 1. Data root and models

```powershell
$env:CAPTION_LAB_ROOT = (Join-Path (Get-Location) 'data')
python download_models.py
python scripts\download_models.py --check --hash
```

## 2. Worker environment

Create the Python 3.11 environment at `${CAPTION_LAB_ROOT}\envs/florence` and install the pinned packages:

```powershell
$env:HF_HUB_OFFLINE = "1"; $env:TRANSFORMERS_OFFLINE = "1"
& "$env:CAPTION_LAB_ROOT\envs/florence\Scripts\python.exe" -m pip install torch==2.16.0 torchvision==0.29.2 --index-url https://download.pytorch.org/whl/cpu
& "$env:CAPTION_LAB_ROOT\envs/florence\Scripts\python.exe" -m pip install -r requirements\worker-florence2-py311.txt
```

## 3. Self-test and service

```powershell
& "$env:CAPTION_LAB_ROOT\envs/florence\Scripts\python.exe" -X utf8 caption_lf_service.py --selftest --image demos\assets\park_dog.jpg --model florence-2-base --task caption
.\scripts\start_service.ps1 -Background -LogFile logs\caption_service_stdout.log
python tests\lf_client_smoke.py ipc:caption demos\assets\park_dog.jpg
```

The service log is `logs\caption_service_stdout.log` (worker logs `logs\worker_<model>.log`). It listens on `ipc:caption` and preloads `florence-2-base`; other models start on demand. Stop it with `caption.shutdown`, Ctrl+C in the console, or by terminating the `caption_lf_service.py` process.

Only one zCaption family service can own `ipc:caption` at a time: stop any other family service before testing this repository.

## 4. Fetch the LingoFuse runtime DLLs and build the demos

```powershell
.\scripts\fetch_runtime.ps1 -Source "<LingoFuse binary directory>"
.\scripts\build_pascal_demo.ps1
```

`build_pascal_demo.ps1` runs `pmmake demos\pascal\pmmake.pms --build --mode=Release` (Pascal Make discovers every `.lpi`, generates/corrects it and builds). Outputs land in `demos\pascal\Binary\`:

- `_1800_Florence2_CLI.exe`
- `_1801_Florence2_Studio.exe`
- `_1802_Florence2_DetailLadder.exe`
- `_1803_Florence2_Batch.exe`
- `_1804_Florence2_Compare.exe`
- `_1805_Florence2_Gallery.exe`
- `_1806_Florence2_Diag.exe`
- `_1807_Florence2_CaptionCards.exe`
- `_1808_Florence2_AlbumLab.exe`

## 5. Run the demos

Console demo:

```powershell
.\demos\pascal\Binary\_1800_Florence2_CLI.exe --image=demos\assets\park_dog.jpg
.\demos\pascal\Binary\_1800_Florence2_CLI.exe --info
```

GUI demos accept `--auto`, `--image=<path>`, `--shot=<png path>`, `--endpoint=ipc:caption`:

```powershell
.\demos\pascal\Binary\_1801_Florence2_Studio.exe --auto --image=demos\assets\park_dog.jpg --shot=demos\screenshots\shot.png
```

Whole suite (starts the service, runs the CLI and all eight windows with a per-demo timeout, stops the service and writes `logs\demo_suite_summary.json`):

```powershell
.\scripts\run_caption_demos.ps1
```

The runner needs `CAPTION_LAB_ROOT` (or `-LabRoot <path>`) to point at a prepared data root. See `docs/DEMOS.md` and `demos/README.md` for every demo.
