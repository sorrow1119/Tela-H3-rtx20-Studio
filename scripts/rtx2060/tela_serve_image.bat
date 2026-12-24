@echo off
setlocal
if "%TELA_VRAM_BUDGET%"=="" set "TELA_VRAM_BUDGET=auto"
tela.exe serve --listen 127.0.0.1:8080 ^
  --checkpoint minimax-h3-image-int4.safetensors ^
  --quant dit=w4a8 --quant text=int4 ^
  --lora none --image-vae auto ^
  %*
