# zCaption-Florence2

**Local image-to-sentence captioning for Pascal: photo in, one plain sentence out — no OCR, no chat LLM, no cloud call. Single-backend Florence-2, English, three granularities.**

zCaption-Florence2 turns an ordinary photograph into a short, natural-language description of what is happening in it. Give it a picture of a person walking a dog in a park and it answers with a sentence such as `A woman walking her dogs through the woods.` — the kind of semantic output you would write in a photo album, not OCR and not an open-ended chatbot reply.

This repository was split out of the multi-engine zCaption-LF repository following the "one upstream engine, one standalone project" rule: it contains only Microsoft Florence-2 (florence-2-base-ft / florence-2-large-ft) behind the same LingoFuse protocol (App `Caption`, endpoint `ipc:caption`) and the same six Pascal client units, plus nine real, screenshot-verified Lazarus/FPC demos (one console tool and eight LCL windows, every window defined by a paired `.lfm` design file). The original zCaption-LF repository is untouched.

## Technical positioning

- **Task**: single-image captioning (image → one sentence of semantic text); this repository ships only the Florence2 backend (multi-task: `caption` / `detailed` / `more_detailed` (unique to this repository)).
- **Models**: Microsoft Florence-2-base-ft (0.23B) and Florence-2-large-ft (0.77B), MIT licence; tasks `caption` (one sentence), `detailed` (a richer sentence) and `more_detailed` (a short paragraph); English output.
- **Not OCR, not an LLM chat endpoint**: the sentence is produced directly by a pure caption model, typically a few seconds per image on CPU.
- **Runtime**: The shared Florence/BLIP worker environment `envs/florence` (Python 3.11 + PyTorch CPU), pinned in `requirements/worker-florence2-py311.txt`, adapter `src/captionlf/workers/florence2.py`.
- **Pascal side**: FPC 3.2.2-compatible client units plus nine Lazarus/FPC demos (one console CLI and eight LCL windows, each window defined by a paired `.lfm` design file and `.pas` code).
- **Weights stay out of Git**: `download_models.py` fetches and SHA-256-verifies every file from the dedicated ModelScope repositories.
- **Relation to zCaption-LF**: same protocol (App `Caption`, `ipc:caption`, `caption.*`) and identical client units; one upstream engine per repository. Only one family service can run at a time on `ipc:caption`.

## What this release was verified to do

All numbers come from real runs on a single Windows x64 CPU machine (Python 3.11 worker, PyTorch CPU wheels); logs and JSON results are archived under `source-data/demo/`.

- `pmmake demos\pascal\pmmake.pms --build --mode=Release`: all 9 Lazarus/FPC projects built and linked (`builds=9 buildfailed=0`).
- Full Pascal demo suite (`scripts\run_caption_demos.ps1`, `--auto`): 9/9 demo programs passed, 26/26 assertions passed (`all_pass=true`); result JSON, run logs and screenshots are stored in the repository.
- Console CLI (1800_Florence2_CLI): model `florence-2-base`, task `caption`, caption `A woman walking her dogs through the woods.`, inference 2.66 s.
- Window Studio: passed (florence-2-base / caption, 1/1 assertions passed, first caption `A woman walking her dogs through the woods.`, 3.02 s, whole window 20 s).
- Window DetailLadder: passed (florence-2-base / caption, 3/3 assertions passed, first caption `A woman walking her dogs through the woods.`, 2.57 s, whole window 21 s).
- Window Batch: passed (florence-2-base / caption, 2/2 assertions passed, first caption `A woman walking her dogs through the woods.`, 2.81 s, whole window 16 s).
- Window Compare: passed (florence-2-base / caption, 6/6 assertions passed, first caption `A woman walking her dogs through the woods.`, 2.80 s, whole window 65 s).
- Window Gallery: passed (florence-2-base / caption, 1/1 assertions passed, first caption `A woman walking her dogs through the woods.`, 2.49 s, whole window 13 s).
- Window Diag: passed (florence-2-base / caption, 9/9 assertions passed, first caption `A woman walking her dogs through the woods.`, 2.37 s, whole window 12 s).
- Window CaptionCards: passed (florence-2-base / caption, 1/1 assertions passed, first caption `A woman walking her dogs through the woods.`, 2.57 s, whole window 13 s).
- Window AlbumLab: passed (florence-2-base / caption, 2/2 assertions passed, first caption `A woman walking her dogs through the woods.`, 2.61 s, whole window 15 s).
- GPU execution was not verified in this release; the worker config accepts `device: cuda` / `dtype: float16`, but the claim is CPU only.

## Download and check models

Models live outside the Git repository at `${CAPTION_LAB_ROOT}/models/<model-directory>`; `download_models.py` uses only the Python standard library.

```powershell
$env:CAPTION_LAB_ROOT = (Join-Path (Get-Location) 'data')   # any data root you like
python download_models.py                    # download all files from ModelScope (resumable)
python download_models.py --model florence-2-base
python scripts\download_models.py --check    # verify sizes
python scripts\download_models.py --check --hash   # verify sizes and SHA-256
```

ModelScope repositories of this repository: `PassByYou888/Florence-2-base-ft`, `PassByYou888/Florence-2-large-ft`. Upstream projects, commits, licences and file inventories are in `docs/MODELS.md`; `config/models.json` records byte size and SHA-256 of every file.

## Quick start (Windows x64)

1. **Prepare a data root**: set `CAPTION_LAB_ROOT` (for example `(Join-Path (Get-Location) 'data')`). Models go to `<root>\models\...` and this repository's worker environment to `<root>\envs/florence\...`.
2. **Download models**: `python download_models.py`, then `python scripts\download_models.py --check --hash`.
3. **Create the Python 3.11 worker environment**: The shared Florence/BLIP worker environment `envs/florence` (Python 3.11 + PyTorch CPU), pinned in `requirements/worker-florence2-py311.txt`, adapter `src/captionlf/workers/florence2.py`.
   ```powershell
   pip install torch==2.16.0 torchvision==0.29.2 --index-url https://download.pytorch.org/whl/cpu
   pip install -r requirements\worker-florence2-py311.txt
   ```
4. **Run the one-shot self-test** (model load + a real caption):
   ```powershell
   $env:HF_HUB_OFFLINE = "1"; $env:TRANSFORMERS_OFFLINE = "1"
   & "$env:CAPTION_LAB_ROOT\envs/florence\Scripts\python.exe" -X utf8 caption_lf_service.py --selftest --image demos\assets\park_dog.jpg --model florence-2-base --task caption
   ```
5. **Start the resident service** (or let a Pascal demo start it automatically):
   ```powershell
   .\scripts\start_service.ps1 -Background -LogFile logs\caption_service_stdout.log
   python tests\lf_client_smoke.py ipc:caption demos\assets\park_dog.jpg
   ```
   The service listens on `ipc:caption` and preloads `florence-2-base`; other models start on demand.
6. **Fetch the LingoFuse runtime DLLs and build the Pascal demos**:
   ```powershell
   .\scripts\fetch_runtime.ps1 -Source "<LingoFuse binary directory>"
   .\scripts\build_pascal_demo.ps1            # wraps pmmake; outputs in demos\pascal\Binary\
   ```
7. **Run the demos** from the repository root:
   ```powershell
   .\demos\pascal\Binary\_1800_Florence2_CLI.exe --image=demos\assets\park_dog.jpg
   .\demos\pascal\Binary\_1801_Florence2_Studio.exe --auto --image=demos\assets\park_dog.jpg --shot=demos\screenshots\shot.png
   ```
   All nine demos are described in `docs/DEMOS.md` and `demos/README.md`; `scripts\run_caption_demos.ps1` runs the whole suite.

Detailed steps: `docs/BUILD_AND_RUN.md`.

## Architecture

```mermaid
flowchart LR
    A[Pascal client or demo] -->|LingoFuse JSON over ipc:caption| B[zCaption-Florence2 Python service]
    B --> C[Worker process: Florence2 adapter]
    C --> E[Local model directory ${CAPTION_LAB_ROOT}/models]
    A -->|caption sentence or structured error| A
```

Pascal side: `Caption.Facade` → `Caption.Service.Manager` (attach or start the Python service) → `Caption.Client` (LingoFuse transport) → `Caption.Json` / `Caption.Types` / `Caption.Protocol`. Every call uses the same envelope:

```json
{"ok": true, "v": 1, "api": "caption.caption", "data": {"caption": "A woman walking her dogs through the woods.", "model": "florence-2-base", "task": "caption"}}
```

A failure returns `{"ok": false, "error": {"code": "...", "message": "..."}}`; the full API list and error codes are in `docs/API.md`.

## Repository layout

- `caption_lf_service.py` — service entry point (`--selftest`, `--info`, `--models`, `--endpoint`, `--config`).
- `src/captionlf/` — `config.py`, `proto.py`, `lfbridge.py`, `engine.py`, `workers/` (`florence2` adapter and `worker_main.py`).
- `config/service.json` — endpoint, preload, 2 model entries, timeouts and worker interpreter.
- `config/models.json` — model manifest with sizes and SHA-256.
- `clients/pascal/` — `Caption.Types.pas`, `Caption.Json.pas`, `Caption.Protocol.pas`, `Caption.Client.pas`, `Caption.Service.Manager.pas`, `Caption.Facade.pas`; `clients/pascal/README.md` explains their use.
- `clients/pascal/lf/` and `vendor/lingofuse/` — unmodified LingoFuse Pascal and Python bindings.
- `demos/pascal/_1800_Florence2_CLI/` — console demo.
- `demos/pascal/_NNNN_Florence2_<role>/` — eight LCL window demos (each a `Cap*.lfm` design file + `Cap*.pas` + `.lpr`); see `demos/LEDGER.md`.
- `demos/pascal/common/` — shared demo core `CaptionGui.Core.pas`, theme unit `CaptionGui.Theme.pas` (Aurora Lab) and `CaptionDemo.Kit.pas`.
- `demos/pascal/zcore/` — bundled Z core library units.
- `demos/pascal/pmmake.pms` — Pascal Make script (discovers every `.lpi`/`.lpr`, outputs in `demos/pascal/Binary/`).
- `demos/assets/` — two real test photos (Pexels License, credits in `demos/README.md`); `demos/screenshots/` — real demo screenshots.
- `scripts/` — `download_models.py`, `start_service.ps1`, `fetch_runtime.ps1`, `build_pascal_demo.ps1`, `run_caption_demos.ps1`.
- `requirements/worker-florence2-py311.txt` — pinned worker packages; `tests/` — Python smoke scripts; `source-data/demo/` — sanitized real-run evidence; `docs/` — API, models, dependencies, build/run, demos and UI design.

## Documentation

- `docs/API.md` — service identity, protocol, every `caption.*` method, parameters, results and error codes.
- `docs/MODELS.md` — ModelScope repositories, upstream projects, licences, sizes and SHA-256 of the main weights.
- `docs/DEPENDENCIES.md` — worker packages, Pascal toolchain, runtime DLLs and data-root layout.
- `docs/BUILD_AND_RUN.md` — step-by-step local setup, service startup, smoke test and Pascal compilation.
- `docs/DEMOS.md`, `demos/README.md`, `demos/LEDGER.md` — the nine demos, click paths, `--auto` switches, screenshots and the real-run ledger.
- `docs/UI_DESIGN.md` — window inventory, sizes, fonts, colours, theme, click paths and screenshot list.
- `clients/pascal/README.md` — Pascal client architecture and code examples; `PLATFORM_COMPATIBILITY.md` — tested and unverified combinations; `llms.txt` — machine-readable summary.

## Licensing and legal risk checklist

- **Project code and documentation**: Apache License 2.0 (`LICENSE`). No CLA required.
- **Model weights are not distributed in Git**: downloaded from the public ModelScope mirrors (`PassByYou888/*`) under the upstream licences; redistributors must keep upstream licence files and attribution.
- **Florence-2**: MIT (Microsoft Corporation), full text in `LICENSES/Florence-2-MIT.txt`.
- **LingoFuse bindings and DLL runtime**: MIT (`LICENSES/lingofuse-MIT.txt`); DLL binaries are not redistributed here; mimalloc is MIT.
- **PyTorch, Transformers, timm, einops and other Python packages**: installed by the user from official distributions, not bundled here.
- **Pascal toolchain**: Lazarus/FPC is not redistributed here; the Z core library source copy in `demos/pascal/zcore` is bundled and used under its upstream licence.
- **Demo photos**: two real photos from Pexels (Pexels License, free to use; attribution in `demos/README.md`). No AI-generated photo is presented as a real scene.
- **Compliance notes**: no GPLv3 engine binaries and no model weights are included; all model and runtime licences are permissive. Re-check upstream model pages and installed packages before commercial redistribution and keep all texts listed in `THIRD_PARTY_NOTICES.md`.

## Dependencies

- **Python control process**: standard library only (Python 3.10+; 3.14 used for verification) plus the `vendor/lingofuse` binding.
- **Python worker environment** (Python 3.11 x64), pinned in `requirements/worker-florence2-py311.txt`; key packages:
  - `torch==2.16.0` (CPU wheel verified) and `torchvision==0.29.2`
  - `transformers==4.46.3`, `tokenizers==0.20.4`, `safetensors==0.8.0`, `huggingface_hub==0.36.2`
  - `timm==1.0.32`, `einops==0.8.2` (needed by the Florence-2 remote code)
  - `sentencepiece==0.2.3`, `pillow==13.0.0`, `numpy==2.2.6`, `PyYAML==6.0.5`
  - Why Python 3.11: the Florence-2 remote code targets `transformers` 4.46.x; Python 3.14 with Transformers 5.x failed to load it.
- **LingoFuse runtime**: `LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, `mimalloc-redirect.dll` (`deploy/` and `demos/pascal/Binary/`, not in Git).
- **Pascal toolchain**: Lazarus 2.x with FPC 3.2.2 (x86-64); windows use LCL, the bundled `demos/pascal/zcore` and `clients/pascal/lf`.
- **Related projects**: the multi-engine parent zCaption-LF (GitHub `PassByYou888/zCaption-LF`) and the sibling single-backend repositories zCaption-Florence2 / zCaption-BLIP / zCaption-OFA / zCaption-mPLUG; same protocol, identical client units, only one family service runs at a time.

## Technology Systems

- **S17 AI System** — Florence2 caption model integration, model manifest and verification, single-worker process supervision and the `caption.caption` inference capability (English).
- **S07 Cross-Language RPC and Distributed System** — LingoFuse service (App `Caption`, endpoint `ipc:caption`), JSON envelope protocol, Pascal client units and the attach-or-start service manager.
- **S13 Desktop GUI engineering (Lazarus/FPC LCL)** — eight distinct `.lfm`-driven windows and the theme unit `CaptionGui.Theme.pas` (Aurora Lab).

## Code Statistics

Tracked source files only (`.py` / `.pas` / `.lpr` / `.lfm` / `.ps1` / `.sh` / `.bat`); generated folders (`Binary`, `Temp`, `logs`, `deploy`), documentation, `source-data`, `LICENSES`, images and JSON manifests are excluded. Physical lines = all lines; code lines exclude blank and comment-only lines; `.lpi` descriptors are not counted. Includes the unmodified `vendor/lingofuse/` binding; the own-files figure excludes `vendor/`.

- Total: 173 code files, 211,471 physical lines, 183,499 code lines, 7,013,516 bytes.
- Python: 55 files, 24,741 physical lines, 18,393 code lines.
- Pascal: 113 files, 186,487 physical lines, 164,903 code lines.
- PowerShell: 4 files, 239 physical lines, 199 code lines.
- Shell: 1 files, 4 physical lines, 4 code lines.
- Own files only (excluding `vendor/lingofuse/`): 130 files, 188,676 physical lines, 166,768 code lines.

## Hypothetical AI Regeneration Cost Estimate

This is a hypothetical estimate for regenerating the tracked code from scratch with a large language model, not a record of actual spending, and it does not claim the code was all written by AI. It reuses the conservative review convention: reading is charged at 20x input tokens, generation at 8x output tokens (retries and review included).

- Source size 7,013,516 bytes → about 2,097,742 source tokens (bytes x 0.2991).
- Engineering input 2,097,742 x 20 = 41,954,840 tokens; output 2,097,742 x 8 = 16,781,936 tokens.
- Low-cost coding-plan equivalent (DeepSeek style, CNY 9 input / CNY 27 output per million tokens): about CNY 831.
- Upper-tier frontier model equivalent (Claude/GPT style, USD 2 input / USD 10 output per million tokens, rate 7.1): about USD 251.73 (CNY 1787).
- About 13985 seconds of AI output at 1,200 tokens/s, plus prompt reading, environment setup, compile debugging and repeated verification.

The real project also needed human review, environment setup, model downloading, CPU runs and several compile/run iterations that no regeneration price captures.

## Demos and real screenshots

eight windows around three-granularity captioning and the instant-output feel: DetailLadder, six-row Compare, Batch, CaptionCards, AlbumLab and more. All are written in Lazarus + FPC + LCL: every window has a same-named `.lfm` design file (`object ... end` text format) paired with `.pas` code, body text at least 12 pt (`Font.Height=-16`), and a header stating purpose and click path. The default sample photo is `demos/assets/park_dog.jpg` (Pexels 7210524 by Blue Bird, 1280x853); screenshots are client areas captured by the demo itself after real inference.

**1800 - console CLI** — windowless tool: reads one image, calls this repository's model, prints the caption and timings, writes `_result.json` and `_run.log`. Real output: `A woman walking her dogs through the woods.`.

**1801 - Studio** — Turn one photo into one plain sentence with the local caption model (no LLM). Real run: `A woman walking her dogs through the woods.`

![_1801_Florence2_Studio](demos/screenshots/1801_florence2_studio.png)

**1802 - DetailLadder** — Florence-2 only: run caption, detailed and more_detailed on one photo and watch the detail grow. Real run: `A woman walking her dogs through the woods.`

![_1802_Florence2_DetailLadder](demos/screenshots/1802_florence2_detailladder.png)

**1803 - Batch** — Caption every image of a folder and collect the sentences in one grid. Real run: `A woman walking her dogs through the woods.`

![_1803_Florence2_Batch](demos/screenshots/1803_florence2_batch.png)

**1804 - Compare** — Send one photo to every model of this repository (Florence-2 also expands the three tasks) and compare. Real run: `A woman walking her dogs through the woods.`

![_1804_Florence2_Compare](demos/screenshots/1804_florence2_compare.png)

**1805 - Gallery** — Browse a folder as a small gallery and caption the photo you select. Real run: `A woman walking her dogs through the woods.`

![_1805_Florence2_Gallery](demos/screenshots/1805_florence2_gallery.png)

**1806 - Diag** — One-click check of service info, protocol, default model, model list, readiness and a live caption probe. Real run: `A woman walking her dogs through the woods.`

![_1806_Florence2_Diag](demos/screenshots/1806_florence2_diag.png)

**1807 - CaptionCards** — Wrap one caption into a shareable Markdown card (repo, model, task, ms and a quote-style sentence). Real run: `A woman walking her dogs through the woods.`

![_1807_Florence2_CaptionCards](demos/screenshots/1807_florence2_captioncards.png)

**1808 - AlbumLab** — Caption a whole folder and write a Markdown album sheet (one section per photo: name, link, caption, ms). Real run: `A woman walking her dogs through the woods.`

![_1808_Florence2_AlbumLab](demos/screenshots/1808_florence2_albumlab.png)

## About the author

**Lao Zhang (QQ: 600585)** — independent developer, z-series open-source tools.

- QQ: 600585
- GitHub: [PassByYou888](https://github.com/PassByYou888)
- ModelScope: [PassByYou888](https://www.modelscope.cn/models/PassByYou888)
