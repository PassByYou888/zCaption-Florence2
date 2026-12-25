# zCaption-Florence2 - UI Design

All eight window demos use Lazarus + FPC + LCL with the Z-Studio 2.10 text-design workflow: the window is described in a real `.lfm` design file (`object T...: T...Form ... end`), paired with a `.pas` unit that only holds fields, event handlers and bindings (`{$R *.lfm}`). No window creates standard controls in code.

## Shared shell

- Form size: 1240x840 (Diag 1180x800, DetailLadder 1240x860, FastSnap 1180x800); `BorderStyle = bsSingle`, `Position = poScreenCenter`.
- Font: `Microsoft YaHei UI`; body text `Font.Height = -16` (12 pt), window title `-28` (bold), badge `-15`, header purpose line `-16` (wrapped, `WordWrap = True`).
- Header panel `PnlHeader` (height 160) hosts `PaintBoxHeader` (`OnPaint` paints the family gradient via `PaintCapHeader(PaintBox, Style)`), `LblTitle`, `LblBadge` ("FLORENCE-2 · LingoFuse ipc:caption") and `LblPurpose` (purpose + click path).
- Content panel `PnlMain` (`Align = alClient`) hosts a top action bar `PnlBar`, the working area and a right-hand `MemoLog` run log.
- Theme unit: `demos/pascal/common/CaptionGui.Theme.pas`, style **Aurora Lab** - background RGB(244,246,252), card RGB(255,255,255), ink RGB(28,32,54), border RGB(214,220,238), header gradient RGB(22,28,66) → RGB(58,44,124), accent RGB(45,212,191).
- Shared demo core: `demos/pascal/common/CaptionGui.Core.pas` (service ensure/attach, client helper, JSON result writer, screenshot capture, image listing, log writer) and `CaptionDemo.Kit.pas`.
- Resource strings live in code constants; `.lfm` files carry captions and layout, so the window can be opened and edited in any LCL designer.

## Window inventory

### _1801_Florence2_Studio - Single-image caption workbench

- Design file: `demos/pascal/_1801_Florence2_Studio/CapFL2Studio.lfm`; code `CapFL2Studio.pas` (class `TFL2Studio`); boot `_1801_Florence2_Studio.lpr`.
- Title: `Florence-2 Aurora · 单图描述工作台 / Studio`
- Purpose: Turn one photo into one plain sentence with the local caption model (no LLM).
- Click path: 1. [Browse image...] or keep the sample photo; 2. pick the model in [Model] (Florence-2 also switches caption / detailed / more_detailed); 3. click [Describe]; 4. read caption, timings and model info on the right. --auto describes once and writes _result.json + screenshot.
- Screenshot: `demos/screenshots/1801_florence2_studio.png`
- Real run: passed 1/1 assertions

### _1802_Florence2_DetailLadder - Three-level detail ladder

- Design file: `demos/pascal/_1802_Florence2_DetailLadder/CapFL2DetailLadder.lfm`; code `CapFL2DetailLadder.pas` (class `TFL2DetailLadder`); boot `_1802_Florence2_DetailLadder.lpr`.
- Title: `Florence-2 Aurora · 三档详细度阶梯 / DetailLadder`
- Purpose: Florence-2 only: run caption, detailed and more_detailed on one photo and watch the detail grow.
- Click path: 1. pick image and model; 2. click [Run ladder]; 3. compare the three panels and their timings. --auto runs all three tasks.
- Screenshot: `demos/screenshots/1802_florence2_detailladder.png`
- Real run: passed 3/3 assertions

### _1803_Florence2_Batch - Batch describe queue

- Design file: `demos/pascal/_1803_Florence2_Batch/CapFL2Batch.lfm`; code `CapFL2Batch.pas` (class `TFL2Batch`); boot `_1803_Florence2_Batch.lpr`.
- Title: `Florence-2 Aurora · 批量描述队列 / Batch`
- Purpose: Caption every image of a folder and collect the sentences in one grid.
- Click path: 1. [Browse folder...] to choose a folder (default demos\assets); 2. pick model; 3. click [Describe all]; 4. read caption / ms / status per row, log on the right. --auto runs the whole folder.
- Screenshot: `demos/screenshots/1803_florence2_batch.png`
- Real run: passed 2/2 assertions

### _1804_Florence2_Compare - Same-image model comparison

- Design file: `demos/pascal/_1804_Florence2_Compare/CapFL2Compare.lfm`; code `CapFL2Compare.pas` (class `TFL2Compare`); boot `_1804_Florence2_Compare.lpr`.
- Title: `Florence-2 Aurora · 同图多模型对比 / Compare`
- Purpose: Send one photo to every model of this repository (Florence-2 also expands the three tasks) and compare.
- Click path: 1. keep or pick the comparison photo; 2. click [Run all comparisons]; 3. read model / task / ms / caption per row. --auto runs every combination.
- Screenshot: `demos/screenshots/1804_florence2_compare.png`
- Real run: passed 6/6 assertions

### _1805_Florence2_Gallery - Gallery browser

- Design file: `demos/pascal/_1805_Florence2_Gallery/CapFL2Gallery.lfm`; code `CapFL2Gallery.pas` (class `TFL2Gallery`); boot `_1805_Florence2_Gallery.lpr`.
- Title: `Florence-2 Aurora · 图库浏览描述 / Gallery`
- Purpose: Browse a folder as a small gallery and caption the photo you select.
- Click path: 1. click an image in the left list; 2. preview it in the middle; 3. click [Describe selection]; 4. read the [Caption] panel. --auto captions the first image.
- Screenshot: `demos/screenshots/1805_florence2_gallery.png`
- Real run: passed 1/1 assertions

### _1806_Florence2_Diag - Service health check

- Design file: `demos/pascal/_1806_Florence2_Diag/CapFL2Diag.lfm`; code `CapFL2Diag.pas` (class `TFL2Diag`); boot `_1806_Florence2_Diag.lpr`.
- Title: `Florence-2 Aurora · 服务体检 / Diag`
- Purpose: One-click check of service info, protocol, default model, model list, readiness and a live caption probe.
- Click path: 1. runs by itself when opened; 2. [Re-check] runs it again; 3. read every [PASS]/[FAIL] row on the left and the log on the right. --auto prints the whole report.
- Screenshot: `demos/screenshots/1806_florence2_diag.png`
- Real run: passed 9/9 assertions

### _1807_Florence2_CaptionCards - Shareable caption card

- Design file: `demos/pascal/_1807_Florence2_CaptionCards/CapFL2CaptionCards.lfm`; code `CapFL2CaptionCards.pas` (class `TFL2CaptionCards`); boot `_1807_Florence2_CaptionCards.lpr`.
- Title: `Florence-2 Aurora · 图文卡片 / CaptionCards`
- Purpose: Wrap one caption into a shareable Markdown card (repo, model, task, ms and a quote-style sentence).
- Click path: 1. pick image and model; 2. click [Build card]; 3. preview the card in the middle; [Save card .md] saves again; the card is saved as _card.md. --auto builds and saves.
- Screenshot: `demos/screenshots/1807_florence2_captioncards.png`
- Real run: passed 1/1 assertions

### _1808_Florence2_AlbumLab - Album narrative

- Design file: `demos/pascal/_1808_Florence2_AlbumLab/CapFL2AlbumLab.lfm`; code `CapFL2AlbumLab.pas` (class `TFL2AlbumLab`); boot `_1808_Florence2_AlbumLab.lpr`.
- Title: `Florence-2 Aurora · 相册说明 / AlbumLab`
- Purpose: Caption a whole folder and write a Markdown album sheet (one section per photo: name, link, caption, ms).
- Click path: 1. pick folder and model; 2. click [Build album]; 3. preview the album on the left, log on the right; saved as _album.md. --auto completes it.
- Screenshot: `demos/screenshots/1808_florence2_albumlab.png`
- Real run: passed 2/2 assertions

## Visual review

Every screenshot in `demos/screenshots/` was opened and inspected after the `--auto` run: header gradient and purpose text render inside the gradient band, no clipped button captions, no overlapping controls, the working area shows real captions/timings from the local service and the theme colours match the family.

## Known limits

- The long description column of Compare/Batch grids clips very long sentences at the column edge; the full sentence is always in `<exe>_result.json`.
- Windows only (LCL with `Win32WidgetSet`); 96 DPI layout, no HiDPI scaling claims.
