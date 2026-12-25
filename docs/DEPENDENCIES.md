# zCaption-Florence2 - Dependencies and Data Root

## Data root layout

`CAPTION_LAB_ROOT` points at a directory outside the repository (default `data` next to the repository root). The service resolves every `${CAPTION_LAB_ROOT}` placeholder in `config/service.json` against it.

- `${CAPTION_LAB_ROOT}/models/<model directory>` - downloaded weights (see `docs/MODELS.md`).
- `${CAPTION_LAB_ROOT}/envs/florence/Scripts/python.exe` - the Python 3.11 worker environment of this repository.

## Python worker environment (`envs/florence`)

Python 3.11 x64 with PyTorch CPU wheels, pinned in `requirements/worker-florence2-py311.txt`:

- `torch==2.16.0` (CPU wheel verified) and `torchvision==0.29.2`
- `transformers==4.46.3`, `tokenizers==0.20.4`, `safetensors==0.8.0`, `huggingface_hub==0.36.2`
- `timm==1.0.32`, `einops==0.8.2` (needed by the Florence-2 remote code)
- `sentencepiece==0.2.3`, `pillow==13.0.0`, `numpy==2.2.6`, `PyYAML==6.0.5`
- Why Python 3.11: the Florence-2 remote code targets `transformers` 4.46.x; Python 3.14 with Transformers 5.x failed to load it.

```powershell
pip install torch==2.16.0 torchvision==0.29.2 --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements\worker-florence2-py311.txt
```

## Control process

- Python 3.10+ (3.14 used for verification), standard library only, plus `vendor/lingofuse` (imported from the repository).

## Pascal side

- Lazarus 2.x / FPC 3.2.2 (x86-64). Client units in `clients/pascal/` (`Caption.*.pas` + `lf/`).
- Demo UI uses LCL, the bundled `demos/pascal/zcore` and the shared demo core in `demos/pascal/common/`.
- Four LingoFuse runtime DLLs (`LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, `mimalloc-redirect.dll`) go to `deploy/` and `demos/pascal/Binary/` via `scripts/fetch_runtime.ps1`; they are not stored in Git.
- Build with `scripts/build_pascal_demo.ps1` (wraps `pmmake demos\pascal\pmmake.pms --build --mode=Release`).
