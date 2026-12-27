@echo off
chcp 65001 >nul
set "PY=C:\Users\42781\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe"
if not exist "%PY%" set "PY=python"
if "%~1"=="" (
  if exist "%USERPROFILE%\Downloads\love_you_level_XX.json" (
    "%PY%" "%~dp0apply_map.py" "%USERPROFILE%\Downloads\love_you_level_XX.json" %*
  ) else (
    echo 用法: 把编辑器导出的 love_you_level_XX.json 拖到这个 apply_map.cmd 上（JSON 自带关卡号），或:
    echo    apply_map.cmd C:\path\to\love_you_level_XX.json [--level 11] [--dry-run]
    echo    没带参数时会找 %USERPROFILE%\Downloads\love_you_level_XX.json
    pause
  )
) else (
  "%PY%" "%~dp0apply_map.py" "%~1" %2 %3 %4 %5 %6
)
pause
