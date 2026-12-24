# RTX 20 系列（`sm_75` / 6GB 显存）MiniMax-H3 实战使用与踩坑指南

> 适用版本：`tela v0.5.26`（Turing `sm_75`）  
> 实测主力环境：**RTX 2060 6GB（80W 移动端 / `sm_75`） + 32GB 内存 + SATA SSD**（桌面 2060 / 2060S / 2070 / 2080 / 2080 Ti / CMP 40HX 8GB / Tesla T4 表现更好）

本文总结了在 6GB 显存 Turing 显卡上长期运行 MiniMax-H3 生图、身份一致（`refmod`）、局部重绘、像素超分（SeedVR2 / RelayVSR / Real-ESRGAN）及音画视频（FL2VA）的真实踩坑记录与最佳实践。

---

## 一、出图基础与清晰度规则（最重要）

### 1. 清晰度由「脸部像素数」决定
- 受限于潜空间 16× 下采样，**全身构图里人脸若只占 ~150 px，必然发软发糊**。
- **解法**：让主体/人脸在画幅中占比更大（半身或中近景，`1024×1536` 下人脸可达 ~400 px，发丝和睫毛清晰），或直接上**原生高分辨率**渲染。不要指望后期超分去救一张本来只有 150 px 的小脸。
- RTX 2060 6GB 原生渲染实测上限约 **`1920×2880`（5.5 MP）**；更高分辨率建议走超分（见第四节）。

### 2. 步数选择：`--steps 12` 明显比默认 6 步更锐利
- 默认 6 步（PDD 蒸馏）速度快但画面细节偏软；追求高质量静图推荐加 **`--steps 12`**（DiT 约 30 秒，细节提升明显）。
- **注意**：`tela serve` 常驻服务启动时采样步数就已固定（默认 6 步）；需要临时改 `--steps 12` 时应直接走 CLI 命令行。跑 CLI 前若显存紧张，先停掉常驻服务释放显存（`v0.5.26` 也支持 `tela serve --idle-unload-seconds <N>` 自动空闲释放显存）。

### 3. 6GB 流式搬运特性：大图性价比更高
- 6GB 显存跑 10.3 GB INT4 权重是流式搬运，大量时间消耗在 PCIe 权重传输上，因此 `1024×1536` 和 `1920×2880` 的端到端耗时相差并不悬殊（12 步均约 3–5 分钟），**直接出大图比“小图 + 反复超分”更划算**。
- 所有 `--width` / `--height` 必须是 **32 的倍数**（例如 `1024×1024`、`2048×1152`、`1536×2048`、`1920×2880`）。

### 4. 标准高质量静图命令示例
```bat
tela.exe render ^
  --models C:\tela_models ^
  --checkpoint minimax-h3-image-int4.safetensors ^
  --quant dit=w4a8 --quant text=int4 --lora none --image-vae auto ^
  --preview off --steps 12 --cfg 1.0 --width 1024 --height 1536 --seed 1234 ^
  --prompt "@prompt.txt" --prompt-neg "blurry, text, watermark, bad hands" ^
  -o output.png
```

---

## 二、身份一致性（`refmod` + `--ref`）避坑

1. **多裁切图训练 `refmod` 明显优于单图**：
   - 准备同一人物的 **3 张裁切图（脸部特写 + 半身 + 全身）** 训练参考模块，特征 token 从 ~945 提升到 ~2803，一致性大幅提高（训练仅需 5–10 秒）：
   ```bat
   tela.exe refmod --ref face.png --ref bust.png --ref full.png -o mychar --name mychar --models C:\tela_models
   ```
   - 生成的 `.safetensors` 放在 `TELA_MODELS\refmods\` 目录，推理时用 `--refmod mychar:1.0:2` 调用。
2. **`--refmod` + `--ref` 份数上限**：
   - `refmod` 可叠加 **1 份** `--ref` 原图增强一致性；但 **`refmod` + 2 份及以上 `--ref` 会触发 HTTP 400（token 预算冲突）**。
   - **6GB 显存垫图分辨率上限**：开 `-RefMode` / `--ref` 垫图时，`1280×1920` 或 `1920×2880` 容易在 6GB 卡上 OOM（常驻服务显存异常返回 500），**垫图建议控制在 `1024×1536` 以内**。
3. **发色/瞳色漂移的数值校准**：
   - 某些复合颜色词（如 `blue-violet`）容易漂移成薰衣草紫；建议在反向词里加对应干扰色（如 `purple hair, lilac hair`），并在需要严格对齐时测量参考图与生成图的 **HSV 中位数** 做定量微调。
   - 写实人像若偏暗/偏黄（平均亮度 `< 120` 属欠曝），提示词补充 `bright high-key, no deep shadows`，或后期轻微 gamma 提亮 + 暖色降饱和。

---

## 三、局部重绘（Inpainting）避坑

1. **走 CLI，不走常驻 API**：
   - 常驻服务 HTTP API 的 `refs` 只认 **base64 data URL**（传本地文件路径会返回 400），且不认 `canvas` 参数；局部重绘请直接走 CLI：`--canvas` + `--mask`。
2. **尺寸对齐**：`--canvas` 输入图尺寸必须为 **32 的倍数**（如 `1200` 会报错，需先裁切/填充到 `1216`）。
3. **蒙版方向与 `--ref` 冲突**：
   - 实测蒙版**白色区域为重绘区**；加 `:invert` 会反过来重画背景。
   - 局部重绘时**不要同时传原图作为 `--ref`**，否则模型会把原图内容重新拉回来。
4. **大面积修改原则**：
   - 蒙版覆盖超过画面 **40%** 且高去噪强度（`denoise ~0.95`）时极易导致结构崩坏。**大面积换装/换场景请直接用 `refmod` + 新提示词整图重生成**，不要硬做大蒙版 inpaint。

---

## 四、放大与超分实测（SeedVR2 / RelayVSR / Real-ESRGAN）

### 1. 首选：`tela` 原生像素超分（推荐）
将超分权重放进 `diffusion_models\`，对应 VAE 放进 `vae\`，一行命令即可跑通（`v0.5.26` 已内置 RelayVSR O(1)-RAM 流式优化，长视频内存峰值从 ~112 GiB 降至 ~2.2 GiB）：
```bat
:: SeedVR2 2倍超分（1920x2880 -> 3840x5760 在 RTX 2060 6GB 上约 150 秒）
tela.exe render -i in.png --upscaler seedvr2:x2 --vram-budget 3gb -o out_4k.png

:: RelayVSR 2倍超分（更快、线条更锐利）
tela.exe render -i in.png --upscaler relayvsr:x2 --vram-budget 3gb -o out_4k.png
```
- **避坑**：`--upscaler` 只认明确模型别名或路径，未安装超分模型时传 `auto` 会报 `not found`。
- **“保脸不改容”分层技巧**：生成式超分（SeedVR2）会对人脸做轻微再创作。若要求人物五官 100% 不变，可将超分图与原图 Lanczos 2× 放大图按**椭圆羽化蒙版**合成（脸部区域用 Lanczos、身体与背景用 SeedVR2）。

### 2. 备选：Real-ESRGAN ncnn（Vulkan）三大坑
- **显卡编号坑**：双显卡笔记本上 `-g 0` 往往是 Intel 核显、`-g 1` 才是 RTX 2060（速度差 **20 倍**：27 秒 vs 10 分钟），务必显式指定独显 `-g 1`。
- **模型倍率坑**：`realesrgan-x4plus` 是原生 4× 模型，**必须传 `-s 4`**（传 `-s 2 -t 128` 会导致分块错位、整图花屏成抽象方块）；需要 2× 时先出 4× 再 Lanczos 缩回。原生 2× 模型（如 `realesr-animevideov3-x2`）才能直接 `-s 2`。
- **tile 与模型兼容坑**：6GB 卡 `-t 512` 易出黑图，用 `-t 128` 或 `-t 256`；Upscayl 导出的第三方 ncnn 模型（NMKD / Nomos / LSDIR / HFA2k）与标准 `realesrgan-ncnn-vulkan.exe` 存在分块不兼容。

---

## 五、音画视频生成（MiniMax-H3 FL2VA）实战规则

1. **首帧锚定原则**：
   - FL2VA 强依赖首帧（I2V/FL2VA）。**首帧里没出现的人物、构图、站位，单靠提示词很难凭空生成**；先把首帧静图画准，再进视频流程。
   - 视频提示词要**短（1–2 句）**，只描述**动作、镜头运动与声音**，不要把大段静图构图描述照搬进视频提示词，避免和首帧打架。
2. **合法帧数公式 `17k + 5`**：
   - 24 fps 下仅支持 `5 / 22 / 39 / 56 / 73 / 90 / 107 / 124 / 141 / 192 / 243 / 362` 帧（124 帧 = 5.17 秒，243 帧 = 10.1 秒）。
   - **5 秒（124 帧）单窗最连贯**；超长视频分窗（`--window-frames 90~124 --window-overlap 22 --window-blend warmup:4:5`）在窗口交界处可能出现轻度跳变。
3. **Turing `sm_75` 禁用 `--spark on`**：
   - 在 RTX 20 系列（`sm_75`）上，Spark 稀疏注意力的 reblock kernel 所需共享内存超过 Turing 硬件上限（64 KB），加 `--spark on` 会报 `reblock: device opt-in shared memory below kernel requirement`。**20 系显卡请保持 `--spark off`（默认 dense 注意力）**。
4. **显式 `--checkpoint` 会跳过默认 preset**：
   - 使用离线融合的 6 步视频模型（`minimax-h3-fl2va-pika6step-int4.safetensors`）时，必须显式补齐采样器与时间步节点：
     ```bat
     --sampler lcm --knots 1.0,0.972973,0.923077,0.8,0.571429,0.333333,0.0
     ```
   - 25 步基础模型（`minimax-h3-fl2va-int4.safetensors`）则使用 `--sampler euler --steps 25 --shift 6/3`（画质略干净、动作幅度略大，但耗时约 4 倍）。
5. **生成音轨音量偏小一键修复**：
   - `--audio generate` 输出的音轨响度通常偏低（约 `-33 ~ -46 dB`），用 `ffmpeg` 无损拷贝视频流并做音频增益即可：
     ```bat
     ffmpeg -i in.mp4 -c:v copy -af "volume=25dB,alimiter=limit=0.95" -c:a aac -b:a 192k out.mp4
     ```
6. **抽帧验收命令**：
   ```bat
   ffmpeg -i in.mp4 -vf "select=eq(n\,40)" -vframes 1 frame40.png
   ```

---

## 六、Windows 脚本与环境避坑

- **PowerShell 5.1 中文脚本必须带 UTF-8 BOM**：Windows 自带 PowerShell 5.1 读取无 BOM 的 UTF-8 `.ps1` 会把中文注释/字符串解析乱码并报「字符串缺少终止符」，保存脚本时务必使用带 BOM 的 UTF-8（`UTF8Encoding($true)`）。
- **拖放批处理参数抢占**：PowerShell 脚本接收文件拖放时，建议声明 `[CmdletBinding(PositionalBinding=$false)]` 并把 `$Items` 放在最后一个参数，避免拖入的路径被前面的 `-Steps`/`-Model` 抢占。
- **`Start-Process -RedirectStandardOutput` 环境变量报错**：Windows 下当系统存在大小写重复的 `NO_PROXY`/`no_proxy` 变量时，`Start-Process` 重定向输出会抛异常；改用 `cmd /c start` 或在 `.bat` 内重定向即可规避。
- **大模型下载提速**：HuggingFace 直连不稳定时，可使用 `tela pull <recipe>`（`v0.5.26` 内置 SHA-256 校验）或 64 MB 分片多线程下载，下载完毕务必校验文件字节数。
- **磁盘与内存余量**：32 GB 内存机器跑图/视频前保持空闲内存 ≥ 20 GB，防止触发 `low_host_ram` 退回硬盘流式（会导致 DiT 速度骤降 4–5 倍）；C 盘剩余空间建议保持 ≥ 20 GB。

---

## 七、RTX 2060 6GB 实测耗时速查表（`v0.5.20` – `v0.5.26`）

| 场景 / 操作 | 分辨率 / 规格 | 实测耗时（RTX 2060 6GB + 32GB RAM） |
| :--- | :--- | :---: |
| 静图 6 步（常驻 + 缓存命中） | `1024×1024` | **~11.5 s**（DiT 8.9 s） |
| 静图 6 步（常驻 + 缓存命中） | `2048×1152`（2K） | **~22.4 s**（DiT 19.4 s） |
| 静图 6 步（常驻 + 新提示词） | `2048×1152`（2K） | **~52–57 s**（SATA SSD 读盘） |
| 静图 12 步（CLI 高清晰度） | `1024×1536` | **~1–2 min** |
| 静图 12 步（原生高分辨率） | `1920×2880`（5.5 MP） | **~4–5 min** |
| `refmod` 多图身份模块训练 | 3 张裁切图 | **~5–10 s** |
| `tela` 原生 SeedVR2 2× 超分 | `1920×2880 → 3840×5760` | **~2.5–3 min**（约 150 s） |
| 音画视频（6 步融合模型，单窗） | `640×960` · 124 帧（5.2s） | **~6–7 min** |
| 音画视频（25 步基础模型，单窗） | `640×960` · 124 帧（5.2s） | **~23 min** |
| 社区实测：CMP 40HX 8GB（解锁版） | `0.56 MP` 静图（`v0.4.27`） | **67.5 s**（感谢 `@cosmos4343`） |
