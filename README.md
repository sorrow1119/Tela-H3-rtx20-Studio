# Tela Studio v0.5.8
## RTX 20xx / sm_75 适配分支

本仓库是 [panxxpan/Tela-H3-Studio](https://github.com/panxxpan/Tela-H3-Studio) 的 RTX 20 系（`sm_75`）适配分支，由 [sorrow1119](https://github.com/sorrow1119) 维护。引擎使用 [wawo-123/tela-rtx20xx-sm75](https://github.com/wawo-123/tela-rtx20xx-sm75) `v0.5.26`，面向 Windows 10/11 与 RTX 20 系 Turing 显卡；RTX 2060 Super 8GB 已实测。

与原版的后端差异：

- 放宽引擎版本与显卡架构拦截，允许 wawo `v0.5.26` 与 `sm_75` 通过自检。
- 以 `INT8 ConvRot` 文字编码器为源，先用 `tela quantize --format int4` 导出本地 INT4 文本编码器，运行时固定使用 `--quant text=int4`。
- 识别并复用共享 ComfyUI 模型目录中的视频 VAE 与音频 VAE。
- wawo 不会自动查找 tokenizer，生成命令会在检测到文件后自动加入 `--tokenizer` 绝对路径。
- 过滤 wawo `v0.5.26` 不支持的新版本参数，同时保留 wawo 已支持的窗口参数。
- 固定保留 6GB 显存预算、`text=int4` 与一键防爆参数。
- 修复 Pika Flex LoRA 旧保存状态迁移与持久化，并继续隐藏无限画布入口。

原作者署名、启动提示、防骗声明、许可证要求与完整性校验模块均保留不动。请以仓库内原有 `LICENSE`、`studio/core/integrity_guard.py` 和启动流程为准。

### 运行前置条件（Windows 10/11）

本 Release 已包含 wawo `v0.5.26` 引擎；不要再下载或覆盖官方 `sfumato-ai/tela` 引擎。安装下列运行前置条件后，再启动 Studio：

- **CUDA 12.x 运行时（本包按 CUDA 12.8 构建）**：安装 [NVIDIA CUDA Toolkit 12.8 Windows x86_64 安装程序](https://developer.download.nvidia.com/compute/cuda/12.8.0/local_installers/cuda_12.8.0_571.96_windows.exe)，也可先查看 [CUDA 12.8 下载页](https://developer.nvidia.com/cuda-12-8-0-download-archive)。缺少或版本不匹配时，常见表现是 Windows 提示找不到 `cudart64_12.dll` / `cublasLt64_12.dll`，或 `tela doctor` 在 CUDA 初始化、kernel image 加载阶段失败。
- **Microsoft Visual C++ 2022 x64 运行库**：从 [Microsoft 官方说明页](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist/) 下载并安装 [VC_redist.x64.exe](https://aka.ms/vs/17/release/vc_redist.x64.exe)。缺少时常见表现是找不到 `VCRUNTIME140_1.dll` / `MSVCP140.dll`，或 `tela.exe` 启动时报应用程序无法正常启动（常见代码 `0xc000007b`）。
- **ffmpeg 与 ffprobe**：先看 [FFmpeg 官方下载页](https://ffmpeg.org/download.html)，Windows 可直接下载 [gyan.dev essentials zip](https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip)；该压缩包的 `bin` 目录同时包含 `ffmpeg.exe` 和 `ffprobe.exe`。把这两个文件所在的目录加入系统 `PATH`，然后在新终端执行 `ffmpeg -version` 与 `ffprobe -version` 验证。缺少时常见表现是 Studio/媒体检查提示 `ffmpeg` 或 `ffprobe` 找不到，视频探测、导入或导出失败。

## RTX 20xx 安装与模型

1. 从本仓库的 [Releases](https://github.com/sorrow1119/Tela-H3-rtx20-Studio/releases) 下载 `v0.5.8-rtx20.1` 发布包并解压到不含中文或空格的目录。
2. 运行 `启动Tela创作中台.bat`，首次启动按提示完成 Python 依赖初始化。
3. 将模型放入以下相对目录；模型权重不随发布包提供，需要自行从 Hugging Face 下载：

| 用途 | 文件 | 目录 | 下载 |
| --- | --- | --- | --- |
| Ref2VA INT4 主模型 | `minimax-h3-ref2va-int4.safetensors` | `models\diffusion_models` | [sfumato-ai/MiniMax-H3-INT4](https://huggingface.co/sfumato-ai/MiniMax-H3-INT4/blob/main/dit/minimax-h3-ref2va-int4.safetensors) |
| 文字编码器（wawo 必需） | `qwen3vl_32b_minimax_h3_int8_convrot.safetensors` | `models\text_encoders` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/text_encoders/qwen3vl_32b_minimax_h3_int8_convrot.safetensors) |
| Pika Flex 6 步极速 LoRA | `pika_h3_flex_ref2va_v1_bf16.safetensors` | `models\loras` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/loras/pika_h3_flex_ref2va_v1_bf16.safetensors) |
| 视频 VAE | `minimax_h3_video_vae_int8_convrot.safetensors` | `models\vae` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/vae/minimax_h3_video_vae_int8_convrot.safetensors) |
| 音频 VAE | `minimax_h3_audio_vae_fp32.safetensors` | `models\vae` | [Comfy-Org/MiniMax-H3](https://huggingface.co/Comfy-Org/MiniMax-H3/blob/main/vae/minimax_h3_audio_vae_fp32.safetensors) |
| 生图 VAE | `ostris_h3_image_vae_fp16.safetensors` | `models\vae` | [ostris/ostris_h3_image_vae](https://huggingface.co/ostris/ostris_h3_image_vae/blob/main/ostris_h3_image_vae_fp16.safetensors) |


**INT4 文本编码器准备**：发布包不包含模型权重。先把现有 `qwen3vl_32b_minimax_h3_int8_convrot.safetensors` 放入 `models\text_encoders`，再在发布包根目录执行：

```powershell
bin\tela.exe quantize --in models\text_encoders\qwen3vl_32b_minimax_h3_int8_convrot.safetensors -o models\text_encoders\qwen3vl_32b_minimax_h3_int4.safetensors --format int4
```

Studio 生成命令会保留 `--quant text=int4`；INT8 源文件和导出的 INT4 文件均由用户自行管理，不提交到仓库或 Release 包。
推荐固定使用 **Pika Flex 6 步极速**，不要使用自动推荐档。RTX 2060 Super 8GB 实测 `832x480`、`10 秒`视频约需 `7 分 30 秒`；实际耗时会随驱动、后台程序、输入素材和显存状态变化。

引擎来源：[wawo-123/tela-rtx20xx-sm75](https://github.com/wawo-123/tela-rtx20xx-sm75)，版本 `v0.5.26`。该适配仅覆盖 RTX 20 系 Turing / `sm_75`；其他架构不属于本分支适配范围，请使用与自身硬件匹配的其他发行版。

[![Language: English | 简体中文 | 繁體中文](https://img.shields.io/badge/Language-EN%20%7C%20%E7%AE%80%E4%BD%93%20%7C%20%E7%B9%81%E9%AB%94-blue)](#language-support--多语言支持)
[![Release: v0.5.8-rtx20.1](https://img.shields.io/badge/Release-v0.5.8--rtx20.1-2563EB)](https://github.com/sorrow1119/Tela-H3-rtx20-Studio/releases/tag/v0.5.8-rtx20.1)
[![Engine: wawo tela v0.5.26 / sm_75](https://img.shields.io/badge/Engine-wawo%20tela%20v0.5.26%20%2F%20sm__75-10B981)](https://github.com/wawo-123/tela-rtx20xx-sm75)

**English** | [简体中文](./README.zh-CN.md) | [Changelog](./CHANGELOG.md)

Tela Studio is an unofficial local web workbench derived from [panxxpan/Tela-H3-Studio](https://github.com/panxxpan/Tela-H3-Studio). This RTX 20xx branch ships the [wawo-123/tela-rtx20xx-sm75](https://github.com/wawo-123/tela-rtx20xx-sm75) `v0.5.26` engine for NVIDIA Turing `sm_75` GPUs, while retaining the original Studio workspaces, attribution, startup notices, integrity checks, and license requirements.

![Tela Studio v0.4.3 Main Interface](./docs/screenshots/tela-studio-main.png)

> This branch release contains the Studio interface and the wawo `v0.5.26` engine (`bin/`, `assets/`, and `presets/`). Model weights and the external CUDA 12.x, Visual C++ x64, FFmpeg, and ffprobe prerequisites are not bundled; install the prerequisites below and download models separately. This project is independent and not affiliated with Sfumato AI.

---

## Language Support / 多语言支持

**English, 简体中文, and 繁體中文** are built into both **Beginner** and **Pro** workspaces across **Character Swap, Video Generation, and High-Resolution Images**.

- Click **简体**, **繁體**, or **EN** in the top bar to switch instantly without restarting.
- Your preference is stored in the browser (`tela.ui.language`) and restored automatically on future visits.
- Switching languages affects presentation only — model identifiers, user prompts, CLI flags, and generation payloads stay 100% identical.
- See the [localization guide](./docs/I18N.md) for the i18n architecture, `tools/audit_i18n.py` maintenance workflow, and adding new languages.

## What's New in v0.5.8

- **Prompt `@` Autocomplete Overhaul & Lightbox Layering**:
  - Fixed active-focus `<Picture N>` insertion failures, elevated `.ref-pop` (`z-index: 115`) and lightbox (`z-index: 125`) stacking, added `@` completion to the Expand Prompt modal and Storyboard shot cards, and added full-width `＠` trigger support plus `inpaint` / `extend` / `dub` / Swap context labels.
- **Long LoRA Name Flex Overflow Fix & Global Grid Hardening**:
  - Fixed extra/main LoRA selectors with long filenames squeezing strength inputs and delete buttons out of bounds, and hardened `.ss-wrap` and `.g2/.g3/.g4` grids against horizontal overflow.
- **`1MP–16MP` Image Ladder + Source Aspect / Pixels Follow-Reference ([PR #56](https://github.com/panxxpan/Tela-H3-Studio/pull/56), thanks [@fivemz](https://github.com/fivemz))**:
  - Added full `1mp` / `2mp` / `4mp` / `6mp` / `8mp` / `12mp` / `16mp` presets (42 32px-aligned tiers) plus `source` aspect/pixel matching with exact output downscaling to the reference dimensions.
- **Hybrid Base & `ref2v_turbo` LoRA Detection + Built-in Turbo 6-Step Direct Run ([PR #63](https://github.com/panxxpan/Tela-H3-Studio/pull/63) / [Issue #61](https://github.com/panxxpan/Tela-H3-Studio/issues/61), [Issue #64](https://github.com/panxxpan/Tela-H3-Studio/issues/64), thanks [@jqiris](https://github.com/jqiris), [@kumo-31](https://github.com/kumo-31))**:
  - Fixed `hybrid (fl2va+ref2va)` checkpoints with `lora=auto` falling back to 25 steps and `ref2v_turbo_8step/4step` detection, and allowed built-in Turbo/6step/4step/distill checkpoints to run low-step passes without an external LoRA.
- **Upscale Source/Result Compare & Lightbox Zoom, Dialogue Syntax Highlighting, Image Caption Language Sync, Steps/Elapsed Readout & Model Manager Highlight ([PR #54](https://github.com/panxxpan/Tela-H3-Studio/pull/54), [#55](https://github.com/panxxpan/Tela-H3-Studio/pull/55), [#57](https://github.com/panxxpan/Tela-H3-Studio/pull/57), [#58](https://github.com/panxxpan/Tela-H3-Studio/pull/58), [#59](https://github.com/panxxpan/Tela-H3-Studio/pull/59), thanks [@fivemz](https://github.com/fivemz))**:
  - Added Side-by-Side / Curtain / Onion-Skin upscale comparison and scroll/drag/double-click lightbox zoom, `+ Dialogue` template & `(S1) says: <d>` syntax highlighting, UI-aligned H3-Image captioning language, stage steps/elapsed metrics, and click-to-highlight missing dependencies in Model Manager.

### Earlier in v0.5.2

- **Inherited upstream history — original `sfumato-ai/tela v0.5.22` engine work (not the runtime engine of this RTX20 fork)**:
  - Added native FP16 Video VAE decoding (`--quant vae-video-dec=fp16`) with standalone FP16 VAE catalog entry & readiness checks.
  - Added the `TAEH3` 9.9 MB INT8 neural live preview decoder catalog entry (`vae_approx/`) and unified `--preview` modes (`auto` / `taeh3_12` / `taeh3_24` / `linear` / `off`), where `auto` probes local `TAEH3` weights first to avoid domestic network stalls.
  - Added `--quant text=int4` prebuilt W4A8 compatibility guard, `--quant text=w4a16` CPU repack option, and `tela quantize` v2 mixed-precision flags (`--av-lambda`, `--keep-int8-blocks`).
- **Dual-Layer RSA-2048 + SHA-256 Official Integrity & Anti-Resale Guard**:
  - Added `studio/core/integrity_guard.py` and `Source-Available Community License v1.1` strict non-resale clause, startup author & anti-scam refund notice modal (`Official Free · panxxpan` top-bar badge), per-task verification gate (`403` intercept), and a non-dismissible offline/tamper lockout alarm modal.

### Earlier in v0.5.1

- **Boot Reliability & Browser Compatibility**:
  - Overrode Windows Registry `.js` `text/plain` ES-Module MIME mappings, added a direct `studio/app.py` `sys.path` guard, older-Chromium `Object.hasOwn`/`at`/`replaceAll` polyfills, `?v=0.5.1` cache-busted static URLs, resilient modal opening, and an 8s boot diagnostic watchdog.
- **Thumbnail Cache & Stage Decoder VRAM Release ([PR #50](https://github.com/panxxpan/Tela-H3-Studio/pull/50), thanks [@pokedo0](https://github.com/pokedo0))**:
  - Added `/api/thumb` lightweight JPEG thumbnail caching (`<img loading="lazy">`) and PiP-safe stage `<video>` decoder VRAM release / DOM reuse.
- **Auto-Shutdown, Notifications, `0.1 MP` Draft, Gallery Starring & Stage Params ([PR #52](https://github.com/panxxpan/Tela-H3-Studio/pull/52), [PR #51](https://github.com/panxxpan/Tela-H3-Studio/pull/51), thanks [@pokedo0](https://github.com/pokedo0), [@chenyufei434-glitch](https://github.com/chenyufei434-glitch))**:
  - Added post-queue auto-shutdown with live countdown cancel banner, unified Windows WinRT Toast notifications + 3-note completion chime (`video_done.wav`), `0.1 MP` fast video draft preset, gallery starring (`★ Starred Only`), and a collapsible stage parameter details panel.
- **Kohya H3 LoRA, Flat Extra Model Dirs & Searchable LoRA Dropdowns ([PR #47](https://github.com/panxxpan/Tela-H3-Studio/pull/47), [PR #48](https://github.com/panxxpan/Tela-H3-Studio/pull/48), [PR #49](https://github.com/panxxpan/Tela-H3-Studio/pull/49), thanks [@MarsSovereign](https://github.com/MarsSovereign))**:
  - Added Kohya-format H3 LoRA recognition, ComfyUI grouped `w4/w6` (`weight_s_rel`) TE warning, flat `.safetensors` extra model dir support, searchable LoRA dropdowns, and decimal typing fix.
- **Video Swap Multi-Image Upload, Role Tags & AI Input Manager ([Issue #53](https://github.com/panxxpan/Tela-H3-Studio/issues/53), thanks [@Jimmy9511](https://github.com/Jimmy9511))**:
  - Added `<Picture 2..7>` drag-and-drop multi-image upload, per-image asset role tags, and a pre-AI-write input manager.

### Earlier in v0.5.0

- **Inherited upstream history — original `sfumato-ai/tela v0.5.21` kernel work (not the runtime engine of this RTX20 fork)**:
  - Lossless `-c:v copy` Video-to-Audio dubbing (`--dub`) & seamless multi-frame video+audio continuation (`--extend [:frames][:at=idx][:no-audio][:soft]`) submodes in Video workspace;
  - Composable base-H3 guidance (`--guidance` & `--slg`), host text-refiner residency (`--refiner-residency host`, saving ~1.5 GiB VRAM on LoRA renders), and reproducible render metadata (`--metadata embed|sidecar|none`);
  - Direct loading of unpruned Comfy-Org H3 checkpoints (`minimax_h3_{fl2va,ref2va}_{bf16,int8_convrot}`) via load-time rank-8 AdaLN projection, `tela doctor --json` CUDA kernel-image diagnostics (`kernel_image_ok`), and Windows non-ASCII safe-path staging for `--dub`/`--extend`/`--from`.
- **Full-Stack Clean Architecture Refactoring**:
  - **Backend Layered Decomposition**: Decomposed the 16,668-line `studio/app.py` monolith into a strictly unidirectional layered architecture (`studio/core`, `studio/catalog`, `studio/schemas`, `studio/runtime`, `studio/compilers`, `studio/services`, `studio/routes`) behind a 199-line backward-compatible `studio/app.py` facade, featuring composable Pydantic mixins, a `DEPRECATED_FIELD_ALIASES` schema migrator, and `TASK_REGISTRY`.
  - **Frontend Native ES Modules**: Decomposed the 14,065-line HTML monolith into a 3,450-line HTML shell (`studio/static/index.html`) + 3 modular CSS stylesheets + 11 zero-build Native ES Modules (`core`, `components`, `workspaces`, `modals`) with `StudioStore` transaction batching, a 3-guard `BindingEngine`, keyed `AbortController` preview cancellation, `<script type="importmap">`, and `/static/` `Cache-Control: no-cache`.
  - **Atomic Self-Updater Pruning**: Enhanced the self-updater with atomic whitelisted orphan-file and empty-directory pruning across both upgrades and rollbacks.

## Requirements

- **OS & GPU**: Windows 10 or 11 with an NVIDIA RTX 20-series Turing GPU (`sm_75`) and 6 GB VRAM minimum. This release's prebuilt wawo engine targets `sm_75`; RTX 30/40/50-series binaries are not the target of this package.
- **NVIDIA driver**: A driver compatible with CUDA 12.x; CUDA 12.8 support is recommended for the bundled wawo binary.
- **Runtime prerequisites**: CUDA 12.x runtime, Visual C++ 2022 x64 Redistributable, and `ffmpeg.exe` / `ffprobe.exe` on `PATH`. See **运行前置条件（Windows 10/11）** above for verified download links and failure symptoms.
- **Disk Space**: 40 GB+ free space for models. Existing ComfyUI models can be reused read-only via zero-space discovery in **Settings** / **Models**.
- **System Memory**: On machines with 32 GB RAM or less, set a 45–65 GB Windows page file on SSD. Tela Studio reads real available commit memory and VRAM for live OOM protection.
- **Python**: Python 3.9+ (portable Python 3.12 is downloaded automatically on first launch if missing).
- **Engine**: The `v0.5.8-rtx20.1` Release package already includes wawo `tela-rtx20xx-sm75` `v0.5.26` under `bin/`, together with its `assets/`, `presets/`, and tokenizer files. Do not copy Studio into another Tela directory and do not replace the bundled engine with an official build.

## Installation

1. Download `Tela-H3-Studio-v0.5.8-rtx20.1-win64-rtx20-sm75.zip` from this fork's [Release](https://github.com/sorrow1119/Tela-H3-rtx20-Studio/releases/tag/v0.5.8-rtx20.1) and extract it to a path without Chinese characters or spaces.
2. Install the CUDA 12.x runtime and Visual C++ 2022 x64 Redistributable, install FFmpeg, and add the directory containing `ffmpeg.exe` and `ffprobe.exe` to `PATH` as described above. Open a new terminal and verify `ffmpeg -version` and `ffprobe -version` both work.
3. The Release package already contains the wawo engine, `bin/qwen2-tokenizer`, `assets/`, and `presets/`. Do **not** download the official Tela engine and do **not** copy `studio/` into an official Tela directory.
4. Double-click `启动Tela创作中台.bat`. Keep the background console window open while using the workbench.
5. Click **Models** (模型管家) in the top bar:
   - **This RTX20 branch**: use an NVIDIA RTX 20-series Turing GPU (`sm_75`); the bundled engine is not a general RTX 30/40/50-series build.
   - **Existing ComfyUI users**: Point to your ComfyUI models folder and click **Link / Scan** to reuse MiniMax-H3 weights with zero extra disk usage.
   - **Fresh setup**: Pick a model directory and download the models listed in the RTX20 section above. The engine and runtime prerequisites come from this Release and the prerequisite links above.

## Key Features

- **Dual Workspaces & L0–L6 Pipeline Guard**: Seamless sync between **Beginner Mode** and **Pro Mode** (`01 Pipeline & Models → 02 Media & Audio → 03 Canvas & Windowing → 04 Sampling & Checks`), uniform 6-card pipeline presets (LightX2V 8-step, Pika Flex 6-step, CZX 15-step, Native 25-step + TeaCache, pi-H3 4-step DWD, Auto Reset), live conflict diagnostics with one-click fixes, and a mandatory Pre-Flight Check before every render.
- **Multi-GPU Selection & `CUDA_VISIBLE_DEVICES` Support**: Switch GPUs on the fly from **Models** or **Settings**. Automatically passes `--device N` to `tela doctor`, `render`, and `quantize`, and aligns hardware checks, precision recommendations, and VRAM budgets to the selected GPU.
- **Single-Pass Default & Adaptive 6 GB–32 GB+ Block Streaming**: Video generation renders in one continuous pass by default (only splitting into windows when explicit `||` beats are written, avoiding unwanted scene repetition). Adaptive `--vram-budget` 50-layer block streaming protects 6 GB–32 GB+ GPUs (with `--preload-codecs off` on ≤12 GB cards), plus manual **Conservative / Recommended / Aggressive / Custom GB** VRAM safety lines in **Settings**.
- **Character Swap & Viggle Remake Editing**: Supports both **Ref2VA Classic Swap** and **Viggle Remake 6-step Swap / Video Edit** (`--remake on`, `--pins`, `--keyframe-until`, `0.38/0.57 MP` ladder, `0.28 MP` guide speedup), frame-locked side-by-side and draggable curtain comparison, aspect-preserving center crop, 5-second preview or unlimited full-length output, and anti-bleed controls.
- **Video Generation**: Standard T2V/I2V, Multi-Reference (`≤9 images + 1 video + 1 audio`), and First/Last Frame (FL2VA). Official `0.4 / 0.5 / 0.7 / 0.98 / 1.5 / 2.0 MP` resolution ladder, fractional durations (e.g. `2.5s`) snapping to `17k+5` frames, prompt-driven `||` Context Window beat sizing, and `v0.4.21` `--ref-cache`, `attn=fp4`, feathered `vae-video-dec=int8|int8:bf16`, `--crf`, `--pix-fmt`, and `--cuda-graph` controls.
- **Sampling Recipes, ComfyUI Importer & Official H3 AI Prompting**: Interactive SVG `--knots` Sigmas editor, ComfyUI JSON parameter extractor (ignoring bypassed `strength=0` nodes), and optional OpenAI-compatible AI prompt assistant following official MiniMax-H3 formatting (`[Shot 1]`, verbatim `<d>` dialogue, `N/A` default music).
- **16 MP Still Images & AI High-Res Upscaling**: Uses native **H3-Image** by default (6-step PDD with `--audio none` and Ostris 2D Image VAE), gracefully falling back to single-frame video checkpoints only if H3-Image is absent; supports `4 MP / 8 MP / 16 MP` grids, `4:3` framing, and one-click handoff to Swap, Video, or **AI Upscale** (**RelayVSR** & **SeedVR2** 3B/7B via `--upscaler`, standalone or chained).
- **Host RAM Budget & NVMe Spill**: Configure `--ram-budget` and `--spill-dir` right inside **Settings** alongside per-GPU VRAM safety presets and multi-GPU selection. CUDA 12.x, Visual C++ x64, FFmpeg, and ffprobe remain external Windows prerequisites for this branch.

Generated outputs are saved under `outputs/` alongside `.meta.json` parameter snapshots for one-click gallery playback and parameter reuse.

## Acknowledgments

Thank you to the community members and upstream authors who helped shape Tela Studio:

- **[@fivemz](https://github.com/fivemz)** — Contributed `1MP–16MP` & source aspect/pixel follow-reference, upscale comparison & lightbox zoom, dialogue highlighting, image caption language sync, steps/elapsed readout, and Model Manager dependency highlighting landed in `v0.5.3` ([PR #54](https://github.com/panxxpan/Tela-H3-Studio/pull/54)–[#59](https://github.com/panxxpan/Tela-H3-Studio/pull/59)).
- **[@jqiris](https://github.com/jqiris)** — Contributed `hybrid (fl2va+ref2va)` checkpoint & `ref2v_turbo_8step/4step` accelerator LoRA detection fixes landed in `v0.5.3` ([PR #63](https://github.com/panxxpan/Tela-H3-Studio/pull/63) / [Issue #61](https://github.com/panxxpan/Tela-H3-Studio/issues/61)).
- **[@kumo-31](https://github.com/kumo-31)** — Reported built-in Turbo/distilled checkpoints being blocked by L3 at 6 steps without external LoRAs, resolved in `v0.5.3` ([Issue #64](https://github.com/panxxpan/Tela-H3-Studio/issues/64)).

- **[@98jinshanshan](https://github.com/98jinshanshan)** — Contributed Model Manager calibration/scan separation and per-mode Model Readiness status strips integrated in `v0.4.12` ([PR #31](https://github.com/panxxpan/Tela-H3-Studio/pull/31), [PR #32](https://github.com/panxxpan/Tela-H3-Studio/pull/32)).
- **[@wangqianreally](https://github.com/wangqianreally)** — Contributed the Swap Onion Skin overlay comparison mode and trilingual translations integrated in `v0.4.12` ([PR #33](https://github.com/panxxpan/Tela-H3-Studio/pull/33)).
- **[@jerryYuX](https://github.com/jerryYuX)** — Proposed configurable multi-directory extra model roots (`extra_model_dirs`) landed in `v0.4.12` ([Issue #34](https://github.com/panxxpan/Tela-H3-Studio/issues/34)).
- **[@chenfanjey](https://github.com/chenfanjey)** — Reported duplicate upload/output storage growth, leading to SHA-256 upload deduplication & cleanup landed in `v0.4.12` ([Issue #30](https://github.com/panxxpan/Tela-H3-Studio/issues/30)).
- **WeChat Community Workbench Contributor** — Shared community workbench enhancements & UX ideas adapted in `v0.4.12` (real-time hardware monitor HUD, log auto-collapse, Swap Watch-Prompt, hard-cut detection, H3 prompt reference guide, Reinhard color transfer).
- **[@pokedo0](https://github.com/pokedo0)** — Contributed `21:9` ultrawide aspect ratio support landed in `v0.4.11` ([PR #28](https://github.com/panxxpan/Tela-H3-Studio/pull/28)).
- **[@jovanyGao](https://github.com/jovanyGao)** — Reported Windows GBK/UTF-8 prompt encoding errors resolved in `v0.4.11` ([Issue #27](https://github.com/panxxpan/Tela-H3-Studio/issues/27)).
- **[@MarsSovereign](https://github.com/MarsSovereign)** — Contributed UX feedback driving scheduler presets, persistent expert mode, custom recipe fidelity, and mode hints in `v0.4.11` ([Issue #26](https://github.com/panxxpan/Tela-H3-Studio/issues/26)).
- **[@Ning-987](https://github.com/Ning-987)** — Requested unlimited single-task multi-LoRA stacking landed in `v0.4.11` ([Issue #23](https://github.com/panxxpan/Tela-H3-Studio/issues/23)).
- **[@yishiqwq](https://github.com/yishiqwq)** — Contributed detailed diagnostics, root-cause writeups, and test criteria for multi-GPU `CUDA_DEVICE_ORDER=PCI_BUS_ID` ordering, pip official PyPI fallback on HTTP 403, and vertical aspect auto-detection & gallery layout fixed in `v0.4.5` ([Issues #18](https://github.com/panxxpan/Tela-H3-Studio/issues/18), [#19](https://github.com/panxxpan/Tela-H3-Studio/issues/19), [#20](https://github.com/panxxpan/Tela-H3-Studio/issues/20)), and proposed integrating the official MiniMax-H3 prompt-writing skill in `v0.4.11` ([Issue #25](https://github.com/panxxpan/Tela-H3-Studio/issues/25)).
- **[@vstone2024](https://github.com/vstone2024)** — Proposed drag-and-drop reference image reordering to keep `<Picture N>` indices intact ([Issue #22](https://github.com/panxxpan/Tela-H3-Studio/issues/22)).
- **[@madisonTc](https://github.com/madisonTc)** — Reported `hf-mirror.com` download failures and logs, leading to direct HuggingFace fallback and clearer SSL/proxy guidance ([Issue #21](https://github.com/panxxpan/Tela-H3-Studio/issues/21)).
- **[@dj1394](https://github.com/dj1394)** — Requested highlighting and auto-expanding required bundle models in Model Manager for local weight reuse ([Issue #14](https://github.com/panxxpan/Tela-H3-Studio/issues/14)).
- **[@eokoo](https://github.com/eokoo)** — Reported the global drag-and-drop browser navigation bug fixed in `v0.4.1` ([Issue #12](https://github.com/panxxpan/Tela-H3-Studio/issues/12)) and the ComfyUI `loras/` root hardlink duplication bug fixed in `v0.4.5` ([Issue #16](https://github.com/panxxpan/Tela-H3-Studio/issues/16)).
- **[@BIGWOO](https://github.com/BIGWOO)** — Contributed Traditional Chinese (`繁體中文`) localization support ([PR #11](https://github.com/panxxpan/Tela-H3-Studio/pull/11)).
- **爱鼓捣的大白（微信一群）** — Contributed real-world stability and UX improvements adopted in `v0.3.5` and `v0.3.7`: `run_tela.py` ComfyUI `python_embeded` (`._pth`) fix, SSE log auto-reconnect & smart scrolling, elapsed timer, `is_accel_lora` & `runtime_mixed` guards, empty-description swap prompt hardening, horizontal Pro pipeline rail, `@` reference autocomplete, Lightbox preview, and per-tab gallery filtering.
- **[@xiyunyun](https://github.com/xiyunyun)** — Fixed Windows `ffprobe` / `tela` path issues with non-ASCII / Chinese uploaded filenames ([PR #3](https://github.com/panxxpan/Tela-H3-Studio/pull/3)).
- **[@aigc-unclejoel](https://github.com/aigc-unclejoel)** — Contributed the full Simplified Chinese / English bilingual UI, automated localization tests, and `tools/audit_i18n.py` ([PR #2](https://github.com/panxxpan/Tela-H3-Studio/pull/2)).
- **[@jammyjaccy](https://github.com/jammyjaccy)** — Proposed and detailed the multi-GPU device selection (`--device`) and `CUDA_VISIBLE_DEVICES` workflow ([Issue #1](https://github.com/panxxpan/Tela-H3-Studio/issues/1)).
- **[sfumato-ai/tela](https://github.com/sfumato-ai/tela)** — Built the upstream native C++/CUDA inference engine powering MiniMax-H3 and Viggle Remake.

## License

[Source-Available Community License v1.0](./LICENSE). Free for personal, non-commercial use. Organizations at or above USD 1 million in annual revenue or cumulative funding require a commercial license. Redistributions must retain the license and document modifications.
