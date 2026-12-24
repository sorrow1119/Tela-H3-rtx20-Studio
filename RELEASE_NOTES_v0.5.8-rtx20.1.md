# Tela Studio v0.5.8-rtx20.1

## 适配范围

- Studio 基线：v0.5.8
- 引擎：wawo-123/tela-rtx20xx-sm75 v0.5.26
- 目标 GPU：NVIDIA RTX 20 系 Turing，`sm_75`；RTX 2060 Super 8GB 已实测
- Release 包包含 wawo 引擎 `bin/`、`assets/`、`presets/` 与许可证/第三方声明

## 主要改动

- 放宽引擎版本与架构拦截，允许 wawo v0.5.26 与 sm_75 通过自检。
- 从 INT8 ConvRot 文本编码器导出 INT4，运行固定 `--quant text=int4`。
- Pika Flex LoRA 旧保存状态迁移与持久化修复；保留正确 LoRA 参数拼接。
- 过滤引擎不支持的参数并自动加入 tokenizer；无限画布入口隐藏。
- 保留原作者署名、启动提示、防骗声明、官方链接、完整性校验与许可证文件。

## 模型清单

模型不随 Release 提供，请自行下载并放入：

- `minimax-h3-ref2va-int4.safetensors` → `models\diffusion_models`
- `qwen3vl_32b_minimax_h3_int8_convrot.safetensors` → `models\text_encoders`（作为 INT4 导出源）
- `qwen3vl_32b_minimax_h3_int4.safetensors` → `models\text_encoders`
- `pika_h3_flex_ref2va_v1_bf16.safetensors` → `models\loras`
- `minimax_h3_video_vae_int8_convrot.safetensors`、`minimax_h3_audio_vae_fp32.safetensors` → `models\vae`
- `ostris_h3_image_vae_fp16.safetensors` → `models\vae`

INT4 导出命令：

```powershell
bin\tela.exe quantize --in models\text_encoders\qwen3vl_32b_minimax_h3_int8_convrot.safetensors -o models\text_encoders\qwen3vl_32b_minimax_h3_int4.safetensors --format int4
```

## 前置条件

CUDA 12.x 运行时、Visual C++ 2022 x64 运行库，以及将 `ffmpeg.exe` / `ffprobe.exe` 所在目录加入 `PATH`。缺失时分别可能出现 CUDA DLL、VC++ DLL 或 ffmpeg/ffprobe 找不到的错误。下载链接见 README。

## 已知限制

- 仅适配 `sm_75`；黄色 sm_75 提示属于已知适配提示。
- RTX 2060 Super 日常建议 Pika Flex 6 步与 480P；不要使用自动推荐档。
- 不包含模型、`studio_config.json`、任务历史、outputs、缓存、事务证据或本机凭据/绝对路径。
