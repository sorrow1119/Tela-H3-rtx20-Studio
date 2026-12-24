@echo off
setlocal
if "%TELA_VRAM_BUDGET%"=="" set "TELA_VRAM_BUDGET=auto"
tela.exe serve --listen 127.0.0.1:8080 ^
  --checkpoint minimax-h3-fl2va-pika6step-int4.safetensors ^
  --quant dit=w4a8 --quant text=int4 --quant vae-video-dec=int8 ^
  --spark off --lora none ^
  --sampler lcm --knots 1.0,0.972973,0.923077,0.8,0.571429,0.333333,0.0 ^
  --audio generate ^
  %*
