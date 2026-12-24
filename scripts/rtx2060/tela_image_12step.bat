@echo off
setlocal
if "%TELA_VRAM_BUDGET%"=="" set "TELA_VRAM_BUDGET=auto"
tela.exe render ^
  --checkpoint minimax-h3-image-int4.safetensors ^
  --quant dit=w4a8 --quant text=int4 ^
  --lora none --image-vae auto ^
  --steps 12 --cfg 1.0 --preview off ^
  %*
