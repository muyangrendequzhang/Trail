@echo off
setlocal
cd /d "%~dp0"
set "FINAGENT_FORCE_PROD_LOAD=1"
set "ELECTRON_RUN_AS_NODE="
rem This launcher is for interactive use, even from a test-oriented shell.
set "FINAGENT_E2E_HIDDEN="
set "FINAGENT_E2E_VISIBLE=1"

rem --- Electron binary -------------------------------------------------------
rem This is a bun workspace: `electron` is a devDependency of apps/electron, so
rem bun installs it under apps/electron/node_modules (a junction into
rem node_modules/.bun/...). There is NO root node_modules\electron — resolving
rem it from the repo root fails with "system cannot find the path specified".
if not defined FINAGENT_ELECTRON_BIN (
  if exist "node_modules\electron\dist\electron.exe" set "FINAGENT_ELECTRON_BIN=%CD%\node_modules\electron\dist\electron.exe"
)
if not defined FINAGENT_ELECTRON_BIN (
  if exist "apps\electron\node_modules\electron\dist\electron.exe" set "FINAGENT_ELECTRON_BIN=%CD%\apps\electron\node_modules\electron\dist\electron.exe"
)

rem --- Pi runtime command ----------------------------------------------------
rem Node spawn(shell:false) needs a native executable on Windows, not a .cmd
rem shim. Probe every known Bun layout instead of only the npm-global one.
if not defined FINAGENT_PI_COMMAND (
  if exist "%APPDATA%\npm\node_modules\bun\bin\bunx.exe" set "FINAGENT_PI_COMMAND=%APPDATA%\npm\node_modules\bun\bin\bunx.exe"
)
if not defined FINAGENT_PI_COMMAND (
  if exist "%LOCALAPPDATA%\Programs\bun\bunx.exe" set "FINAGENT_PI_COMMAND=%LOCALAPPDATA%\Programs\bun\bunx.exe"
)
if not defined FINAGENT_PI_COMMAND (
  if exist "C:\Program Files\nodejs\node_modules\bun\bin\bunx.exe" set "FINAGENT_PI_COMMAND=C:\Program Files\nodejs\node_modules\bun\bin\bunx.exe"
)
if not defined FINAGENT_PI_COMMAND (
  for /f "delims=" %%B in ('where bunx.exe 2^>nul') do (
    if not defined FINAGENT_PI_COMMAND set "FINAGENT_PI_COMMAND=%%B"
  )
)

if exist "%LOCALAPPDATA%\Programs\longbridge\longbridge.exe" set "PATH=%LOCALAPPDATA%\Programs\longbridge;%PATH%"

if not exist "apps\electron\dist\renderer\index.html" (
  echo Run bun.cmd run build:electron first.
  exit /b 1
)

if not defined FINAGENT_ELECTRON_BIN (
  echo Could not find the Electron binary. Run bun install, then
  echo bun run build:electron, and try again.
  exit /b 1
)
if not exist "%CD%\apps\electron\src\main\index.js" (
  echo Run bun run build:electron first. ^(missing apps\electron\src\main\index.js^)
  exit /b 1
)

if not defined FINAGENT_PI_COMMAND (
  echo Warning: no native bunx.exe found; Pi runtime may fail to start.
  echo Set FINAGENT_PI_COMMAND to a bunx.exe path to override.
)

"%FINAGENT_ELECTRON_BIN%" "apps\electron\src\main\index.js"
endlocal
