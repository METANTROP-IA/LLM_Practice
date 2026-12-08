@echo off
setlocal

REM Guarda la página de códigos actual y cambia a UTF-8 para que se vean los acentos
for /f "tokens=2 delims=:." %%a in ('chcp') do set "CP_ORIGINAL=%%a"
chcp 65001 >nul

title Desinstalar entorno - HCIA-AI LLM

REM ===================================================================
REM  DESINSTALAR ENTORNO - HCIA-AI LLM
REM  1. Detiene llama-server y llama-cli si están en ejecución.
REM  2. Detiene Jupyter Notebook si está en ejecución.
REM  3. Borra el entorno entorno_hcia_llm (pide confirmación).
REM  4. Si quieres, borra la carpeta llama_cpp, con los programas de
REM     llama.cpp y el modelo (pide confirmación).
REM
REM  No desinstala Miniforge ni toca tus otros entornos, por ejemplo
REM  los de ML_Practice, DL_Practice y Framework_Practice.
REM ===================================================================

REM Nombre del entorno
set "ENV_NAME=entorno_hcia_llm"

echo.
echo  Este programa borra el entorno %ENV_NAME% y, si quieres,
echo  la carpeta llama_cpp. Antes de borrar te pedirá confirmación.

REM -------------------------------------------------------------------
REM  Paso 1. Detener llama.cpp
REM  Si llama-server o llama-cli siguen abiertos, la carpeta llama_cpp
REM  no se puede borrar.
REM -------------------------------------------------------------------
echo.
echo ===== Paso 1. Detener llama.cpp =====
call :detener_programa llama-server
call :detener_programa llama-cli

REM -------------------------------------------------------------------
REM  Buscar Miniforge y activar conda en esta ventana
REM  Si Miniforge no está instalado, no hay entorno que borrar.
REM -------------------------------------------------------------------
set "MF="
if defined CONDA_EXE for %%i in ("%CONDA_EXE%") do for %%j in ("%%~dpi..") do if exist "%%~fj\Scripts\activate.bat" set "MF=%%~fj"
for %%d in ("%USERPROFILE%\miniforge3" "%LOCALAPPDATA%\miniforge3" "%ProgramData%\miniforge3" "%SystemDrive%\miniforge3") do (
    if not defined MF if exist "%%~d\Scripts\activate.bat" set "MF=%%~d"
)
if not defined MF (
    echo.
    echo No se encontró Miniforge. No hay entorno que borrar.
    goto :borrar_llama
)
call "%MF%\Scripts\activate.bat" "%MF%"
if errorlevel 1 goto :error

call conda env list | findstr /I /R /C:"^%ENV_NAME% " >nul
if errorlevel 1 (
    echo.
    echo El entorno %ENV_NAME% no existe. No hay entorno que borrar.
    goto :borrar_llama
)

REM -------------------------------------------------------------------
REM  Paso 2. Detener Jupyter Notebook
REM  Si Jupyter sigue abierto, el entorno no se puede borrar.
REM -------------------------------------------------------------------
echo.
echo ===== Paso 2. Detener Jupyter Notebook =====
call conda activate %ENV_NAME%
python -c "from jupyter_server.serverapp import list_running_servers as l, shutdown_server as d; s = list(l()); r = [d(x) for x in s]; [print('  ', x['url'], 'detenido' if ok else 'no respondio') for x, ok in zip(s, r)]; raise SystemExit(3 if not s else (0 if all(r) else 4))"
if errorlevel 4 (
    echo Algún Jupyter no respondió. Ciérralo desde su ventana con Ctrl + C
    echo y vuelve a ejecutar este archivo.
    goto :error
)
if errorlevel 3 echo No había ningún Jupyter Notebook en ejecución.
call conda deactivate

REM -------------------------------------------------------------------
REM  Paso 3. Borrar el entorno del laboratorio
REM -------------------------------------------------------------------
echo.
echo ===== Paso 3. Borrar el entorno %ENV_NAME% =====
choice /C SN /M "¿Borrar el entorno %ENV_NAME%"
if errorlevel 2 goto :borrar_llama
call conda env remove -n %ENV_NAME% -y
if errorlevel 1 goto :error
echo Entorno %ENV_NAME% borrado.

:borrar_llama
REM -------------------------------------------------------------------
REM  Paso 4. Borrar la carpeta llama_cpp (opcional)
REM  Tiene los programas de llama.cpp y el modelo que descargó
REM  01_Instalar_Entorno.bat. Si la borras, ese archivo los vuelve a
REM  descargar.
REM -------------------------------------------------------------------
if not exist "%~dp0llama_cpp\" goto :fin
echo.
echo ===== Paso 4. Borrar la carpeta llama_cpp =====
echo Tiene los programas de llama.cpp y el modelo, unos 1.6 GB.
choice /C SN /M "¿Borrar la carpeta llama_cpp"
if errorlevel 2 goto :fin
rmdir /S /Q "%~dp0llama_cpp"
if exist "%~dp0llama_cpp\" (
    echo No se pudo borrar toda la carpeta llama_cpp. Cierra las ventanas
    echo de llama.cpp y vuelve a ejecutar este archivo.
    goto :error
)
echo Carpeta llama_cpp borrada.
goto :fin

REM -------------------------------------------------------------------
REM  Detener un programa de llama.cpp por su nombre
REM  Uso: call :detener_programa llama-server
REM -------------------------------------------------------------------
:detener_programa
taskkill /F /IM %1.exe >nul 2>&1
if errorlevel 1 (
    echo %1 no estaba en ejecución.
) else (
    echo %1 se detuvo.
)
exit /b 0

REM -------------------------------------------------------------------
REM  Mensajes de salida
REM -------------------------------------------------------------------
:error
echo.
echo *******************************************************
echo  Ocurrió un error. Revisa los mensajes de arriba.
echo *******************************************************
set "CODIGO=1"
goto :salir

:fin
set "CODIGO=0"

:salir
echo.
echo Presiona cualquier tecla para cerrar . . .
pause >nul
REM Restaura la página de códigos original de la consola
chcp %CP_ORIGINAL% >nul
exit /b %CODIGO%
