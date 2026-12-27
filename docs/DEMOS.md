# zCaption-Florence2 - Demos

Nine Pascal demos ship with this repository: one console CLI and eight Lazarus/FPC LCL windows. Every window is defined by a real `.lfm` design file paired with a `.pas` unit (`{$R *.lfm}`), body text is at least 12 pt (`Font.Height=-16`) and the header states purpose and click path. All numbers below come from the archived real run in `source-data/demo/suite_evidence.json`.

## Common switches of the GUI demos

- `--auto` - run the built-in scenario without clicking, then close.
- `--image=<path>` - image used by the scenario (default `demos/assets/park_dog.jpg` found from the exe folder).
- `--shot=<png path>` - where the demo saves its own client-area screenshot.
- `--endpoint=<name>` - LingoFuse endpoint (default `ipc:caption`).

Every GUI demo writes `<exe name>_result.json` and `<exe name>_run.log` next to the executable.

## Demo list

### _1800_Florence2_CLI - CLI

Console tool. Reads one image, calls the local service through the Pascal client, prints the caption and timings, writes `_1800_Florence2_CLI_result.json` and `_1800_Florence2_CLI_run.log`.

Options: `--image=<path>` `--model=<id>` `--task=caption` `--info` `--base=<repo root>` `--endpoint=ipc:caption` `--no-start` `--json=<file>` `--log=<file>`. Exit code 0 on success, 1 on caption failure, 2 on bad arguments, 3 when the service is not reachable.

Example: `demos\pascal\Binary\_1800_Florence2_CLI.exe --image=demos\assets\park_dog.jpg --model=florence-2-base`

- Real run: model `florence-2-base`, task `caption`, caption `A woman walking her dogs through the woods.`, inference 2.66 s

### _1801_Florence2_Studio - Single-image caption workbench

Purpose: Turn one photo into one plain sentence with the local caption model (no LLM).

Click path: 1. [Browse image...] or keep the sample photo; 2. pick the model in [Model] (Florence-2 also switches caption / detailed / more_detailed); 3. click [Describe]; 4. read caption, timings and model info on the right. --auto describes once and writes _result.json + screenshot.

Design file: `CapFL2Studio.lfm` / `CapFL2Studio.pas` (class `TFL2Studio`), project `_1801_Florence2_Studio.lpr`.

- Real run: passed 1/1; screenshot `demos/screenshots/1801_florence2_studio.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (3.02 s)

### _1802_Florence2_DetailLadder - Three-level detail ladder

Purpose: Florence-2 only: run caption, detailed and more_detailed on one photo and watch the detail grow.

Click path: 1. pick image and model; 2. click [Run ladder]; 3. compare the three panels and their timings. --auto runs all three tasks.

Design file: `CapFL2DetailLadder.lfm` / `CapFL2DetailLadder.pas` (class `TFL2DetailLadder`), project `_1802_Florence2_DetailLadder.lpr`.

- Real run: passed 3/3; screenshot `demos/screenshots/1802_florence2_detailladder.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (2.57 s)
  - `florence-2-base` / `detailed`: `In this image we can see a woman standing on the ground and holding the belts of the dogs. We can also see some grass, a group of trees and the sky which looks cloudy.` (3.44 s)
  - `florence-2-base` / `more_detailed`: `A woman in a black shirt and white pants is walking her dogs. There are four dogs in front of her. The dogs are black, white and brown. The woman is holding a leash that is attached to the dogs. The ground under the woman is covered in dry grass. There is a lot of trees behind the woman.` (4.64 s)

### _1803_Florence2_Batch - Batch describe queue

Purpose: Caption every image of a folder and collect the sentences in one grid.

Click path: 1. [Browse folder...] to choose a folder (default demos\assets); 2. pick model; 3. click [Describe all]; 4. read caption / ms / status per row, log on the right. --auto runs the whole folder.

Design file: `CapFL2Batch.lfm` / `CapFL2Batch.pas` (class `TFL2Batch`), project `_1803_Florence2_Batch.lpr`.

- Real run: passed 2/2; screenshot `demos/screenshots/1803_florence2_batch.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (2.81 s)
  - `florence-2-base` / `caption`: `A brown dog on a leash being walked by a person.` (2.83 s)

### _1804_Florence2_Compare - Same-image model comparison

Purpose: Send one photo to every model of this repository (Florence-2 also expands the three tasks) and compare.

Click path: 1. keep or pick the comparison photo; 2. click [Run all comparisons]; 3. read model / task / ms / caption per row. --auto runs every combination.

Design file: `CapFL2Compare.lfm` / `CapFL2Compare.pas` (class `TFL2Compare`), project `_1804_Florence2_Compare.lpr`.

- Real run: passed 6/6; screenshot `demos/screenshots/1804_florence2_compare.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (2.80 s)
  - `florence-2-base` / `detailed`: `In this image we can see a woman standing on the ground and holding the belts of the dogs. We can also see some grass, a group of trees and the sky which looks cloudy.` (3.52 s)
  - `florence-2-base` / `more_detailed`: `A woman in a black shirt and white pants is walking her dogs. There are four dogs in front of her. The dogs are black, white and brown. The woman is holding a leash that is attached to the dogs. The ground under the woman is covered in dry grass. There is a lot of trees behind the woman.` (4.76 s)
  - ... 6 captions in total, see `source-data/demo/_1804_Florence2_Compare_result.json`

### _1805_Florence2_Gallery - Gallery browser

Purpose: Browse a folder as a small gallery and caption the photo you select.

Click path: 1. click an image in the left list; 2. preview it in the middle; 3. click [Describe selection]; 4. read the [Caption] panel. --auto captions the first image.

Design file: `CapFL2Gallery.lfm` / `CapFL2Gallery.pas` (class `TFL2Gallery`), project `_1805_Florence2_Gallery.lpr`.

- Real run: passed 1/1; screenshot `demos/screenshots/1805_florence2_gallery.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (2.49 s)

### _1806_Florence2_Diag - Service health check

Purpose: One-click check of service info, protocol, default model, model list, readiness and a live caption probe.

Click path: 1. runs by itself when opened; 2. [Re-check] runs it again; 3. read every [PASS]/[FAIL] row on the left and the log on the right. --auto prints the whole report.

Design file: `CapFL2Diag.lfm` / `CapFL2Diag.pas` (class `TFL2Diag`), project `_1806_Florence2_Diag.lpr`.

- Real run: passed 9/9; screenshot `demos/screenshots/1806_florence2_diag.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (2.37 s)

### _1807_Florence2_CaptionCards - Shareable caption card

Purpose: Wrap one caption into a shareable Markdown card (repo, model, task, ms and a quote-style sentence).

Click path: 1. pick image and model; 2. click [Build card]; 3. preview the card in the middle; [Save card .md] saves again; the card is saved as _card.md. --auto builds and saves.

Design file: `CapFL2CaptionCards.lfm` / `CapFL2CaptionCards.pas` (class `TFL2CaptionCards`), project `_1807_Florence2_CaptionCards.lpr`.

- Real run: passed 1/1; screenshot `demos/screenshots/1807_florence2_captioncards.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (2.57 s)

### _1808_Florence2_AlbumLab - Album narrative

Purpose: Caption a whole folder and write a Markdown album sheet (one section per photo: name, link, caption, ms).

Click path: 1. pick folder and model; 2. click [Build album]; 3. preview the album on the left, log on the right; saved as _album.md. --auto completes it.

Design file: `CapFL2AlbumLab.lfm` / `CapFL2AlbumLab.pas` (class `TFL2AlbumLab`), project `_1808_Florence2_AlbumLab.lpr`.

- Real run: passed 2/2; screenshot `demos/screenshots/1808_florence2_albumlab.png`
  - `florence-2-base` / `caption`: `A woman walking her dogs through the woods.` (2.61 s)
  - `florence-2-base` / `caption`: `A brown dog on a leash being walked by a person.` (2.59 s)

## Screenshots

Every window screenshot is a real client-area capture produced by the demo itself after real inference (`demos/screenshots/<demo number>_<repo>_<role>.png`). The CLI has no window and therefore no screenshot; its run log is archived as `source-data/demo/<cli>_run.log`.
Additional state captures use the same naming: `<name>_ready.png` is the window settled before the run (all eight GUI demos) and `<name>_small_dog.png` is a second run on `demos\assets\small_dog.jpg` (image demos only).

## Running the suite

```powershell
.\scripts\run_caption_demos.ps1 -LabRoot <prepared data root>
```

The runner kills stale `ipc:caption` python processes, starts this repository's service, runs the CLI and the eight windows with `--auto`, enforces a per-demo timeout with one retry, stops the service and writes `logs\demo_suite_summary.json`.
