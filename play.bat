@echo off
rem Play against the net in the browser. Wait for  READY http://localhost:9390  and open that address.
set WZ_PB_FOOD_CHOICE=1
set WZ_PB_ON_TOP=1
set WZ_EXTRA_CARD_CHOICE=1
set WZ_RESET_FOOD_CHOICE=1
set WZ_RESET_CHOICE=1
set WZ_GALAH_CHOICE=1
set WZ_OPTIONAL_GAINS=1
set WZ_TEMP_CARDS=1
set WZ_OPTIONAL_START=1
set WZ_OPTIONAL_OTHER=1
set WZ_SPLIT_KEYS=1
set WZ_RAVEN_R1=1
cd /d "%~dp0"
where nvidia-smi >nul 2>nul
if errorlevel 1 goto cpu
julia --project=. -e "using Pkg; Pkg.instantiate()"
julia --project=. web/web_play.jl %*
goto done
:cpu
julia --project=web/cpu -e "using Pkg; Pkg.instantiate()"
julia --project=web/cpu web/cpu/web_play_cpu.jl %*
:done
pause
