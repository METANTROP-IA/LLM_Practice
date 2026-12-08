@echo off
setlocal

REM Guarda la página de códigos actual y cambia a UTF-8 para que se vean los acentos
for /f "tokens=2 delims=:." %%a in ('chcp') do set "CP_ORIGINAL=%%a"
chcp 65001 >nul

title Iniciar Jupyter Notebook - HCIA-AI LLM

REM ===================================================================
REM  INICIAR JUPYTER NOTEBOOK - HCIA-AI LLM
REM  Activa el entorno de laboratorio y abre LLM.ipynb en Jupyter
REM  Notebook, en la carpeta de este archivo.
REM
REM  Para detener Jupyter, ejecuta 02_Detener_Jupyter.bat o presiona
REM  Ctrl + C en esta ventana.
REM ===================================================================

REM Nombre del entorno
set "ENV_NAME=entorno_hcia_llm"

REM -------------------------------------------------------------------
REM  Buscar Miniforge y activar conda en esta ventana
REM  Equivale a abrir "Miniforge Prompt" desde Inicio.
REM -------------------------------------------------------------------
set "MF="
if defined CONDA_EXE for %%i in ("%CONDA_EXE%") do for %%j in ("%%~dpi..") do if exist "%%~fj\Scripts\activate.bat" set "MF=%%~fj"
for %%d in ("%USERPROFILE%\miniforge3" "%LOCALAPPDATA%\miniforge3" "%ProgramData%\miniforge3" "%SystemDrive%\miniforge3") do (
    if not defined MF if exist "%%~d\Scripts\activate.bat" set "MF=%%~d"
)
if not defined MF (
    echo No se encontró Miniforge. Instálalo y ejecuta primero 01_Instalar_Entorno.bat.
    goto :error
)
call "%MF%\Scripts\activate.bat" "%MF%"
if errorlevel 1 goto :error

REM -------------------------------------------------------------------
REM  Verificar que el entorno exista
REM -------------------------------------------------------------------
call conda env list | findstr /I /R /C:"^%ENV_NAME% " >nul
if errorlevel 1 (
    echo No existe el entorno %ENV_NAME%. Ejecuta primero 01_Instalar_Entorno.bat.
    goto :error
)

REM -------------------------------------------------------------------
REM  Activar el entorno
REM -------------------------------------------------------------------
echo.
echo ===== Activar el entorno %ENV_NAME% =====
call conda activate %ENV_NAME%
if errorlevel 1 goto :error

REM -------------------------------------------------------------------
REM  Ejecutar Jupyter Notebook en la carpeta de este archivo
REM -------------------------------------------------------------------
echo.
echo ===== Iniciar Jupyter Notebook =====
echo Carpeta: %~dp0
echo Se abrirá en el navegador. No cierres esta ventana mientras uses Jupyter.
echo Para detenerlo, ejecuta 02_Detener_Jupyter.bat o presiona Ctrl + C aquí.
echo Si Windows pregunta si quieres terminar el trabajo por lotes, contesta N.
echo.
cd /d "%~dp0"
if exist "LLM.ipynb" (
    jupyter notebook LLM.ipynb
) else (
    jupyter notebook
)

REM Jupyter terminó: se desactiva el entorno
echo.
echo Jupyter Notebook se detuvo.
call conda deactivate
goto :fin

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
