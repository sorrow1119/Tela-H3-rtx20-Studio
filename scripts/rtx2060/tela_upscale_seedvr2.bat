@echo off
setlocal
if "%~1"=="" (
  echo Usage: tela_upscale_seedvr2.bat ^<input_image^> [output_image] [extra tela flags...]
  exit /b 1
)
set "IN=%~1"
set "OUT=%~2"
if "%OUT%"=="" set "OUT=%~dpn1_seedvr2_x2.png"
if "%TELA_VRAM_BUDGET%"=="" set "TELA_VRAM_BUDGET=3gb"
tela.exe render -i "%IN%" --upscaler seedvr2:x2 --vram-budget %TELA_VRAM_BUDGET% --preview off -o "%OUT%" %3 %4 %5 %6 %7 %8 %9
