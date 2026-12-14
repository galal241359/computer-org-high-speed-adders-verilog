@echo off
setlocal enabledelayedexpansion
REM ---- EDIT THIS LINE: folder that contains quartus_sh.exe on your PC ----
set QBIN=C:\intelFPGA_lite\25.1std\quartus\bin64
REM -------------------------------------------------------------------------
for %%I in ("%~dp0..") do set BASE=%%~fI
if not exist "%BASE%\synth\work" mkdir "%BASE%\synth\work"
for %%A in (0 1 2 3) do (
  for %%N in (8 16 32 64) do (
    for %%S in (1 2 3) do call :one %%A %%N %%S
  )
)
echo ALL DONE
goto :eof

:one
set D=%BASE%\synth\work\a%1_n%2_s%3
if exist "%D%\done.txt" goto :eof
if not exist "%D%" mkdir "%D%"
pushd "%D%"
"%QBIN%\quartus_sh.exe" -t "%BASE%\synth\run_one.tcl" %2 %1 %3 "%BASE%" > run.log 2>&1
if exist "%D%\output_files\top_reg.sta.summary" echo done> "%D%\done.txt"
popd
echo finished arch=%1 N=%2 seed=%3
goto :eof
