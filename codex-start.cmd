@echo off
setlocal
REM ============================================================
REM  Codex CLI starter with a custom API endpoint (CLIProxyAPI)
REM
REM  Usage:
REM    codex-start.cmd                          use defaults below
REM    codex-start.cmd list                     list models served by the proxy
REM    codex-start.cmd <base_url> <api_key> [model]
REM    codex-start.cmd -- <codex args...>       pass extra args to codex
REM    codex-start.cmd --yolo ...               flags as first arg are forwarded too
REM
REM  You can also pre-set CLIPROXY_BASE_URL / CLIPROXY_API_KEY /
REM  CLIPROXY_MODEL / CLIPROXY_WIRE_API as environment variables.
REM ============================================================

REM ---- defaults: EDIT THESE for your remote CLIProxyAPI ----
if not defined CLIPROXY_BASE_URL set "CLIPROXY_BASE_URL=http://your-server-ip:8317/v1"
if not defined CLIPROXY_API_KEY  set "CLIPROXY_API_KEY=sk-CHANGE_ME"
if not defined CLIPROXY_MODEL    set "CLIPROXY_MODEL=gpt-5.2-codex"
REM wire_api: "responses" (recommended for gpt-5 codex models) or "chat"
if not defined CLIPROXY_WIRE_API set "CLIPROXY_WIRE_API=responses"

REM ---- first arg starting with "-" means: forward ALL args to codex ----
set "FIRST_ARG=%~1"
set "FORWARD_ALL="
if defined FIRST_ARG if not "%FIRST_ARG%"=="--" if "%FIRST_ARG:~0,1%"=="-" set "FORWARD_ALL=1"

REM ---- positional overrides (skipped for "--" or flag-style first arg) ----
if not "%~1"=="--" if not defined FORWARD_ALL (
    if not "%~1"=="" if not "%~1"=="list" set "CLIPROXY_BASE_URL=%~1"
    if not "%~2"=="" set "CLIPROXY_API_KEY=%~2"
    if not "%~3"=="" set "CLIPROXY_MODEL=%~3"
)

REM ---- "list" mode: query /models from the proxy and exit ----
if "%~1"=="list" (
    echo [codex-start] GET %CLIPROXY_BASE_URL%/models
    powershell -NoProfile -Command ^
      "try { (Invoke-RestMethod -Uri '%CLIPROXY_BASE_URL%/models' -Headers @{ Authorization = 'Bearer %CLIPROXY_API_KEY%' }).data.id } catch { Write-Host ('[codex-start] ERROR: ' + $_.Exception.Message); exit 1 }"
    exit /b %ERRORLEVEL%
)

REM ---- collect extra args to forward to codex (after "--", or all if flag-style) ----
set "EXTRA_ARGS="
set "PASSED_DASH="
:parse_args
if "%~1"=="" goto args_done
if "%PASSED_DASH%"=="1" set "EXTRA_ARGS=%EXTRA_ARGS% "%~1""
if defined FORWARD_ALL set "EXTRA_ARGS=%EXTRA_ARGS% "%~1""
if "%~1"=="--" set "PASSED_DASH=1"
shift
goto parse_args
:args_done

if "%CLIPROXY_API_KEY%"=="sk-CHANGE_ME" (
    echo [codex-start] WARNING: API key is still the placeholder.
    echo [codex-start] Edit this file or run: codex-start.cmd ^<base_url^> ^<api_key^> [model]
)

echo [codex-start] provider : CLIProxyAPI
echo [codex-start] base_url : %CLIPROXY_BASE_URL%
echo [codex-start] model    : %CLIPROXY_MODEL%
echo [codex-start] wire_api : %CLIPROXY_WIRE_API%

REM NOTE: "call" is required. Without it, the npm codex.cmd shim's
REM endlocal/goto trick unwinds this script's setlocal frame and codex
REM never sees CLIPROXY_API_KEY ("Missing environment variable").
call codex ^
  -c model_provider=cliproxy ^
  -c model_providers.cliproxy.name="CLIProxyAPI" ^
  -c model_providers.cliproxy.base_url="%CLIPROXY_BASE_URL%" ^
  -c model_providers.cliproxy.env_key="CLIPROXY_API_KEY" ^
  -c model_providers.cliproxy.wire_api="%CLIPROXY_WIRE_API%" ^
  -c model="%CLIPROXY_MODEL%" ^
  %EXTRA_ARGS%

endlocal
