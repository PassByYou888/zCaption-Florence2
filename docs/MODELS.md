# zCaption-Florence2 - Models

Weights are never committed. `download_models.py` fetches every file from the dedicated ModelScope repositories listed below and verifies size and SHA-256 against `config/models.json`.

## Summary

- 2 model(s), 21 files, 2,009,499,978 bytes (1.87 GiB) in total.
- Default model: `florence-2-base` (preloaded by the service).
- Output language: English.
- Task support: `caption` / `detailed` / `more_detailed`.
- Worker environment: `envs/florence` (Python 3.11, PyTorch CPU).

## Model list

### florence-2-base

- Title: Florence-2-base-ft (Microsoft, PyTorch)
- License: MIT
- ModelScope repository: `PassByYou888/Florence-2-base-ft`
- Upstream: microsoft/Florence-2-base-ft
- Destination: `${CAPTION_LAB_ROOT}/models/Florence-2-base-ft` (10 files, 465,870,336 bytes)
- Primary weight: `model.safetensors` (463,221,266 bytes, SHA-256 `58757d657ff44051314c8030b68e04cb1bb618ca9a4885418f111f6fb708185a`)
- Tasks: caption / detailed / more_detailed; languages: en; max_new_tokens: 96
- Aliases: florence, florence2, florence-2
- Notes: English captions at three granularities; 0.23B params; CPU ~ a few seconds per image

### florence-2-large

- Title: Florence-2-large-ft (Microsoft, PyTorch)
- License: MIT
- ModelScope repository: `PassByYou888/Florence-2-large-ft`
- Upstream: microsoft/Florence-2-large-ft
- Destination: `${CAPTION_LAB_ROOT}/models/Florence-2-large-ft` (11 files, 1,543,629,642 bytes)
- Primary weight: `model.safetensors` (1,540,980,506 bytes, SHA-256 `8b4e610c952eef90a836c56cda0f398a672a3a6ca7b4d96b0e09a86dee42e2c3`)
- Tasks: caption / detailed / more_detailed; languages: en; max_new_tokens: 96
- Aliases: florence-large, florence2-large
- Notes: English captions at three granularities; 0.77B params; slower on CPU

## File inventory

### florence-2-base files

- `config.json` - 2,430 bytes
- `configuration_florence2.py` - 15,125 bytes
- `modeling_florence2.py` - 127,415 bytes
- `processing_florence2.py` - 46,372 bytes
- `preprocessor_config.json` - 806 bytes
- `tokenizer.json` - 1,355,863 bytes
- `tokenizer_config.json` - 34 bytes
- `vocab.json` - 1,099,884 bytes
- `LICENSE` - 1,141 bytes
- `model.safetensors` - 463,221,266 bytes (weight)

### florence-2-large files

- `config.json` - 2,445 bytes
- `configuration_florence2.py` - 15,125 bytes
- `generation_config.json` - 51 bytes
- `modeling_florence2.py` - 127,415 bytes
- `processing_florence2.py` - 46,372 bytes
- `preprocessor_config.json` - 806 bytes
- `tokenizer.json` - 1,355,863 bytes
- `tokenizer_config.json` - 34 bytes
- `vocab.json` - 1,099,884 bytes
- `LICENSE` - 1,141 bytes
- `model.safetensors` - 1,540,980,506 bytes (weight)

## Licences

- **Florence-2**: MIT (Microsoft Corporation), full text in `LICENSES/Florence-2-MIT.txt`.

The full texts are in `LICENSES/`; see also `THIRD_PARTY_NOTICES.md`.
