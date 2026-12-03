@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "PATH=%~dp0.tools\mingit\cmd;%~dp0.tools\gh\bin;%PATH%"

echo.
echo   青禾校园网站 · 更新并发布
echo   ------------------------------------
set /p MSG=请输入本次更新说明（直接回车使用默认）: 
if "%MSG%"=="" set "MSG=更新网站内容"

git add -A
git commit -m "%MSG%"
git push origin main

echo.
echo   已推送。GitHub Pages 通常 1 分钟内自动更新：
echo   https://zzyyff10086.github.io/qinghe-campus/
echo.
pause
