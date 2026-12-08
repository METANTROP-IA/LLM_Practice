@echo off
setlocal

REM Guarda la página de códigos actual y cambia a UTF-8 para que se vean los acentos
for /f "tokens=2 delims=:." %%a in ('chcp') do set "CP_ORIGINAL=%%a"
chcp 65001 >nul

title Instalación del entorno de LLM - HCIA-AI

REM ===================================================================
REM  INSTALACIÓN DEL ENTORNO DE LLM - HCIA-AI
REM  Requisito: Miniforge ya instalado.
REM
REM  1. Crea el entorno entorno_hcia_llm con Python 3.12
REM     (la misma versión que DL_Practice y Framework_Practice)
REM  2. Instala las librerías que usa la guía de despliegue de modelos:
REM     requests y openai
REM  3. Instala Jupyter Notebook
REM  4. Descarga llama.cpp (versión b4689, la de la guía) y lo
REM     descomprime en la subcarpeta llama_cpp
REM  5. Descarga el modelo DeepSeek-R1-Distill-Qwen-1.5B en la misma
REM     subcarpeta llama_cpp (unos 1.58 GB)
REM  6. Abre LLM.ipynb en Jupyter Notebook
REM
REM  Si llama.cpp o el modelo ya están en la carpeta llama_cpp, no se
REM  descargan otra vez. Si la descarga del modelo se corta, vuelve a
REM  ejecutar este archivo: continúa donde se quedó.
REM
REM  Uso: deja este archivo junto a LLM.ipynb y haz doble clic.
REM  Después, para trabajar usa 03_Iniciar_Jupyter.bat y
REM  02_Detener_Jupyter.bat.
REM ===================================================================

REM Nombre del entorno y versión de Python
set "ENV_NAME=entorno_hcia_llm"
set "PY_VERSION=3.12"

REM Subcarpeta de llama.cpp y del modelo, y direcciones de descarga
set "LLAMA_DIR=%~dp0llama_cpp"
REM Paquete de llama.cpp de la guía
set "URL_LLAMA=https://certification-data.obs.cn-north-4.myhuaweicloud.com/CHS/HCIA-AI/V4.0/chapter5/llama_cpp.zip"
REM La misma versión (b4689) en el repositorio oficial de llama.cpp, por si falla la de la guía
set "URL_LLAMA_GITHUB=https://github.com/ggml-org/llama.cpp/releases/download/b4689/llama-b4689-bin-win-avx2-x64.zip"
REM Modelo de la guía
set "MODELO=DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf"
set "URL_MODELO=https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf"
REM curl y tar vienen con Windows 10 (versión 1803 o posterior) y Windows 11
set "CURL=%SystemRoot%\System32\curl.exe"
set "TAR=%SystemRoot%\System32\tar.exe"

REM -------------------------------------------------------------------
REM  Buscar Miniforge y activar conda en esta ventana
REM  Equivale a abrir "Miniforge Prompt" desde Inicio.
REM -------------------------------------------------------------------
echo.
echo ===== Buscar Miniforge =====
set "MF="
REM Si este archivo se ejecuta desde Miniforge Prompt, se usa esa instalación
if defined CONDA_EXE for %%i in ("%CONDA_EXE%") do for %%j in ("%%~dpi..") do if exist "%%~fj\Scripts\activate.bat" set "MF=%%~fj"
REM Si no, se busca en las carpetas de instalación habituales
for %%d in ("%USERPROFILE%\miniforge3" "%LOCALAPPDATA%\miniforge3" "%ProgramData%\miniforge3" "%SystemDrive%\miniforge3") do (
    if not defined MF if exist "%%~d\Scripts\activate.bat" set "MF=%%~d"
)
if not defined MF (
    echo ERROR: no se encontró Miniforge.
    echo Instálalo con este comando y vuelve a ejecutar este archivo:
    echo     winget install -e --id CondaForge.Miniforge3
    goto :error
)
echo Miniforge: %MF%
call "%MF%\Scripts\activate.bat" "%MF%"
if errorlevel 1 goto :error

REM -------------------------------------------------------------------
REM  Crear un entorno con Python 3.12
REM  Si el entorno ya existe con Python 3.12, se usa el que está.
REM  Si existe con otra versión, pregunta si se borra para crearlo
REM  de nuevo.
REM -------------------------------------------------------------------
echo.
echo ===== Crear el entorno %ENV_NAME% con Python %PY_VERSION% =====
call conda env list | findstr /I /R /C:"^%ENV_NAME% " >nul
if errorlevel 1 goto :crear_entorno

call conda run -n %ENV_NAME% python --version | findstr /L /C:"Python %PY_VERSION%." >nul
if not errorlevel 1 (
    echo El entorno %ENV_NAME% ya existe con Python %PY_VERSION%. Se usará el que está.
    goto :entorno_listo
)

echo El entorno %ENV_NAME% ya existe, pero tiene otra versión de Python.
choice /C SN /M "¿Borrarlo y crearlo de nuevo con Python %PY_VERSION%"
if errorlevel 2 goto :cancelado
call conda env remove -n %ENV_NAME% -y
if errorlevel 1 goto :error

:crear_entorno
call conda create -n %ENV_NAME% python=%PY_VERSION% -y
if errorlevel 1 goto :error

:entorno_listo

REM -------------------------------------------------------------------
REM  Ver todos los entornos
REM -------------------------------------------------------------------
echo.
echo ===== Entornos disponibles =====
call conda env list

REM -------------------------------------------------------------------
REM  Activar el entorno
REM -------------------------------------------------------------------
echo.
echo ===== Activar el entorno %ENV_NAME% =====
call conda activate %ENV_NAME%
if errorlevel 1 goto :error

REM -------------------------------------------------------------------
REM  Verificar la versión de Python
REM -------------------------------------------------------------------
echo.
echo ===== Versión de Python =====
python --version

REM -------------------------------------------------------------------
REM  Instalar las librerías de la guía
REM  requests: llamadas a la API del servicio web (experimento 2,
REM            pasos 3 a 5)
REM  openai:   llamadas a la API compatible con OpenAI (experimento 2,
REM            paso 6)
REM -------------------------------------------------------------------
echo.
echo ===== Instalar las librerías de la guía =====
pip install requests
if errorlevel 1 goto :error
pip install openai
if errorlevel 1 goto :error

REM -------------------------------------------------------------------
REM  Instalar Jupyter Notebook
REM  Se instala con pip, igual que lo demás, para no mezclar paquetes
REM  de conda y de pip en el mismo entorno.
REM -------------------------------------------------------------------
echo.
echo ===== Instalar Jupyter Notebook =====
pip install notebook
if errorlevel 1 goto :error

REM -------------------------------------------------------------------
REM  Comprobar que todo se importa
REM -------------------------------------------------------------------
echo.
echo ===== Comprobar las librerías =====
python -c "import requests, openai, notebook; print('requests', requests.__version__); print('openai', openai.__version__); print('notebook', notebook.__version__)"
if errorlevel 1 goto :error

REM -------------------------------------------------------------------
REM  Descargar llama.cpp y descomprimirlo en la subcarpeta llama_cpp
REM  Primero se usa el paquete de la guía (llama_cpp.zip). Si no se
REM  puede descargar, se usa la misma versión (b4689) del repositorio
REM  oficial de llama.cpp en GitHub. Los programas (llama-server.exe,
REM  llama-cli.exe y sus .dll) quedan directamente en llama_cpp.
REM -------------------------------------------------------------------
echo.
echo ===== Descargar llama.cpp =====
if not exist "%CURL%" goto :sin_curl
if not exist "%TAR%" goto :sin_curl
if not exist "%LLAMA_DIR%\llama-server.exe" goto :descargar_llama
echo llama.cpp ya está en la carpeta llama_cpp. No se descarga otra vez.
goto :llama_listo

:descargar_llama
set "ZIP_LLAMA=%~dp0llama_cpp.zip"
set "TMP_LLAMA=%~dp0llama_cpp_tmp"
echo Descargando el paquete de llama.cpp de la guía . . .
"%CURL%" -L --fail --retry 3 --connect-timeout 30 -o "%ZIP_LLAMA%" "%URL_LLAMA%"
if not errorlevel 1 goto :descomprimir_llama
echo No se pudo descargar el paquete de la guía.
echo Descargando la misma versión de llama.cpp de GitHub . . .
"%CURL%" -L --fail --retry 3 --connect-timeout 30 -o "%ZIP_LLAMA%" "%URL_LLAMA_GITHUB%"
if errorlevel 1 goto :error

:descomprimir_llama
REM Se descomprime en una carpeta temporal y los programas se mueven a
REM llama_cpp, estén en la raíz del .zip o dentro de otra carpeta.
echo Descomprimiendo en la carpeta llama_cpp . . .
if exist "%TMP_LLAMA%" rmdir /S /Q "%TMP_LLAMA%"
mkdir "%TMP_LLAMA%"
"%TAR%" -xf "%ZIP_LLAMA%" -C "%TMP_LLAMA%"
if errorlevel 1 goto :error
set "BIN_LLAMA="
for /f "delims=" %%f in ('dir /s /b "%TMP_LLAMA%\llama-server.exe" 2^>nul') do set "BIN_LLAMA=%%~dpf"
if not defined BIN_LLAMA (
    echo ERROR: el paquete descargado no tiene llama-server.exe.
    goto :error
)
REM El punto final evita que robocopy lea "\" + comilla como comilla escapada
robocopy "%BIN_LLAMA%." "%LLAMA_DIR%" /E /MOVE /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto :error
rmdir /S /Q "%TMP_LLAMA%"
del "%ZIP_LLAMA%"

:llama_listo
REM Comprueba que llama-server se ejecuta: debe mostrar "version: 4689"
"%LLAMA_DIR%\llama-server.exe" --version
REM Se compara con 0 porque un programa que no arranca devuelve un código negativo
if %errorlevel% neq 0 (
    echo ERROR: llama-server.exe no se ejecuta en esta computadora.
    goto :error
)

REM -------------------------------------------------------------------
REM  Descargar el modelo en la misma subcarpeta llama_cpp
REM  Mientras descarga usa un archivo .part; con -C - , si la descarga
REM  se corta, al volver a ejecutar este archivo continúa donde se quedó.
REM -------------------------------------------------------------------
echo.
echo ===== Descargar el modelo DeepSeek-R1-Distill-Qwen-1.5B =====
if exist "%LLAMA_DIR%\%MODELO%" goto :modelo_existe
echo Son unos 1.58 GB: puede tardar varios minutos.
set "INTENTO=0"

:descargar_modelo
set /a INTENTO+=1
"%CURL%" -L --fail --retry 5 --connect-timeout 30 -C - -o "%LLAMA_DIR%\%MODELO%.part" "%URL_MODELO%"
if not errorlevel 1 goto :modelo_descargado
REM Si la conexión se corta, se reintenta hasta 5 veces desde donde se quedó
if %INTENTO% LSS 5 goto :reintentar_modelo
echo No se pudo descargar el modelo. Revisa tu conexión a internet y vuelve a
echo ejecutar este archivo: la descarga continuará donde se quedó.
goto :error

:reintentar_modelo
echo La descarga se interrumpió. Se reintenta desde donde se quedó . . .
timeout /t 5 /nobreak >nul
goto :descargar_modelo

:modelo_descargado
move /Y "%LLAMA_DIR%\%MODELO%.part" "%LLAMA_DIR%\%MODELO%" >nul
if errorlevel 1 goto :error
goto :modelo_listo

:modelo_existe
echo El modelo ya está en la carpeta llama_cpp. No se descarga otra vez.

:modelo_listo
REM Comprueba el tamaño del modelo (1,577,220,000 bytes aproximadamente)
for %%A in ("%LLAMA_DIR%\%MODELO%") do set "TAM_MODELO=%%~zA"
echo Modelo: %MODELO% (%TAM_MODELO% bytes)
if %TAM_MODELO% LSS 1000000000 (
    echo ERROR: el archivo del modelo está incompleto. Bórralo y vuelve a ejecutar este archivo.
    goto :error
)

:abrir_jupyter
REM -------------------------------------------------------------------
REM  Ejecutar Jupyter Notebook
REM -------------------------------------------------------------------
echo.
echo ===== Ejecutar Jupyter Notebook =====
echo Se abrirá en el navegador. No cierres esta ventana mientras uses Jupyter.
echo Para detenerlo, ejecuta 02_Detener_Jupyter.bat o presiona Ctrl + C aquí.
echo Si Windows pregunta si quieres terminar el trabajo por lotes, contesta N.
cd /d "%~dp0"
if exist "LLM.ipynb" (
    jupyter notebook LLM.ipynb
) else (
    jupyter notebook
)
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

:sin_curl
echo.
echo ERROR: no se encontraron curl.exe o tar.exe en la carpeta de Windows.
echo Vienen con Windows 10 (versión 1803 o posterior) y Windows 11.
goto :error

:cancelado
echo.
echo Instalación cancelada. El entorno no se modificó.
set "CODIGO=1"
goto :salir

:fin
REM Desactivar el entorno
call conda deactivate
echo.
echo Listo.
set "CODIGO=0"

:salir
echo.
echo Presiona cualquier tecla para cerrar . . .
pause >nul
REM Restaura la página de códigos original de la consola
chcp %CP_ORIGINAL% >nul
exit /b %CODIGO%
