# LLM Practice: Laboratorio de despliegue de modelos (HCIA-AI)

Cuaderno de Jupyter en español con el experimento 2 de la guía *Model Deployment and Application Lab Guide* de Huawei **HCIA-AI V4.0**: desplegar el modelo DeepSeek-R1-Distill-Qwen-1.5B como servicio web con llama.cpp y conversar con él desde Python, con requests y con la librería de OpenAI. El cuaderno sigue las secciones de la guía, con el texto y los comentarios del código traducidos.

Incluye el cuaderno y scripts `.bat` para instalar todo en Windows con doble clic: el entorno de Python, llama.cpp y el modelo.

## Instalación (Windows 10/11)

Requisitos: una CPU x86 compatible con AVX (como pide la guía), unos 2 GB de espacio libre en disco, unos 2 GB de memoria RAM libre y conexión a internet. Además, tener **Miniforge** instalado. Si no lo tienes:

```
winget install -e --id CondaForge.Miniforge3
```

1. Instala Git, abre una terminal nueva y clona el repositorio:

   ```
   winget install -e --id Git.Git
   git clone https://github.com/METANTROP-IA/LLM_Practice.git
   ```

2. Haz doble clic en `01_Instalar_Entorno.bat`. El script:
   - crea el entorno `entorno_hcia_llm` con Python 3.12 (la misma versión que DL_Practice y Framework_Practice) e instala requests, openai y Jupyter Notebook;
   - descarga llama.cpp (versión b4689, la de la guía) y lo descomprime en la subcarpeta `llama_cpp`;
   - descarga el modelo DeepSeek-R1-Distill-Qwen-1.5B (1.58 GB) en la misma subcarpeta `llama_cpp`;
   - abre `LLM.ipynb` en Jupyter Notebook.

   La descarga del modelo puede tardar varios minutos. Si se corta, vuelve a ejecutar el script: continúa donde se quedó. Si llama.cpp o el modelo ya están descargados, no los descarga otra vez.

3. En Jupyter, ejecuta las celdas en orden, celda por celda con `Shift + Enter`.

## Uso

| Archivo | Qué hace |
|---|---|
| `01_Instalar_Entorno.bat` | Crea el entorno, instala las librerías, descarga llama.cpp y el modelo en `llama_cpp` y abre `LLM.ipynb` en Jupyter Notebook |
| `03_Iniciar_Jupyter.bat` | Abre `LLM.ipynb` en Jupyter Notebook |
| `02_Detener_Jupyter.bat` | Detiene llama-server y cierra Jupyter Notebook (guarda tus cuadernos antes) |
| `04_Desinstalar_Entorno.bat` | Borra el entorno `entorno_hcia_llm` y, si quieres, la carpeta `llama_cpp` (programas y modelo). No toca Miniforge ni tus otros entornos (por ejemplo, los de ML_Practice, DL_Practice y Framework_Practice) |

Mantén los `.bat`, `LLM.ipynb` y la carpeta `llama_cpp` juntos.

### Cómo funciona el cuaderno

La guía escribe el comando que despliega el servicio web (`llama-server`) en una ventana de comandos. El cuaderno hace lo mismo por ti: la celda del paso 1 abre una ventana nueva (`cmd` en Windows, una terminal en Linux) en la carpeta `llama_cpp` y ejecuta ahí el comando de la guía. Deja esa ventana abierta mientras ejecutas las celdas que llaman a la API; ahí ves cada petición que llega. Al terminar, ejecuta la última celda del cuaderno (o `02_Detener_Jupyter.bat`) para detener el servicio.

## Tiempos y descargas

| Paso | Descarga (solo la primera vez) | Tiempo |
|---|---|---|
| `01_Instalar_Entorno.bat`: llama.cpp | Unos 16 MB | Segundos |
| `01_Instalar_Entorno.bat`: modelo | 1.58 GB | Varios minutos, según la conexión |
| Cuaderno | Ninguna | El modelo carga en segundos y responde a unos 24 tokens por segundo en la CPU de una laptop (dato de las capturas de la guía) |

## Contenido

```
LLM_Practice/
├── 01_Instalar_Entorno.bat       Scripts de Windows (ver "Uso")
├── 02_Detener_Jupyter.bat
├── 03_Iniciar_Jupyter.bat
├── 04_Desinstalar_Entorno.bat
├── LLM.ipynb                     Cuaderno en español: experimento 2 (secciones 2.1 a 2.3)
└── README.md
```

Estos archivos y carpetas se crean al instalar o al usar el cuaderno, y no se suben a GitHub (están en `.gitignore`):

| Archivo o carpeta | Lo crea | Contenido |
|---|---|---|
| `llama_cpp/` | `01_Instalar_Entorno.bat` | Programas de llama.cpp (`llama-server.exe`, `llama-cli.exe` y sus `.dll`) y el modelo `DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf` |
| `llama_cpp.zip`, `llama_cpp_tmp/`, `llama_cpp/*.part` | `01_Instalar_Entorno.bat` | Descargas sin terminar y archivos temporales; desaparecen al terminar la instalación |
| `llama_server.log` | Cuaderno, paso 1 | Mensajes de llama-server, solo si no se pudo abrir una terminal (Linux sin escritorio) |

## Comandos de los scripts (instalación manual)

Estos son los comandos que ejecuta cada `.bat`, en el mismo orden. Puedes escribirlos tú mismo en **Miniforge Prompt** (Windows), desde la carpeta del repositorio. Para Ubuntu, consulta la sección [Uso en Ubuntu](#uso-en-ubuntu).

### `01_Instalar_Entorno.bat`: instalar el entorno, llama.cpp y el modelo

#### Instalar Miniforge (solo si no lo tienes; el script no lo instala)
```
winget install -e --id CondaForge.Miniforge3
```

#### Activar conda
Abre **Miniforge Prompt** desde Inicio. El script hace lo mismo en su ventana con:
```
"%USERPROFILE%\miniforge3\Scripts\activate.bat" "%USERPROFILE%\miniforge3"
```

#### Ver si el entorno ya existe y con qué versión de Python
```
conda env list
conda run -n entorno_hcia_llm python --version
```

#### Borrar el entorno (solo si ya existe con otra versión de Python)
```
conda env remove -n entorno_hcia_llm -y
```

#### Crear un entorno con Python 3.12
```
conda create -n entorno_hcia_llm python=3.12 -y
```

#### Ver todos los entornos
```
conda env list
```

#### Activar el entorno
```
conda activate entorno_hcia_llm
```

#### Verificar la versión de Python
```
python --version
```

#### Instalar las librerías de la guía
```
pip install requests
pip install openai
```
`requests` lo usan los pasos 3 a 5 del experimento, y `openai`, el paso 6.

#### Instalar Jupyter Notebook
```
pip install notebook
```

#### Comprobar que las librerías se importan
```
python -c "import requests, openai, notebook; print('requests', requests.__version__); print('openai', openai.__version__); print('notebook', notebook.__version__)"
```

#### Descargar llama.cpp y descomprimirlo en la subcarpeta `llama_cpp`
Es el paquete de la guía. `curl` y `tar` vienen con Windows 10 (versión 1803 o posterior) y Windows 11.
```
curl -L --fail -o llama_cpp.zip https://certification-data.obs.cn-north-4.myhuaweicloud.com/CHS/HCIA-AI/V4.0/chapter5/llama_cpp.zip
mkdir llama_cpp_tmp
tar -xf llama_cpp.zip -C llama_cpp_tmp
```
Si la descarga de la guía falla, el script descarga la misma versión del repositorio oficial de llama.cpp:
```
curl -L --fail -o llama_cpp.zip https://github.com/ggml-org/llama.cpp/releases/download/b4689/llama-b4689-bin-win-avx2-x64.zip
```
Después mueve a `llama_cpp` la carpeta del paquete que contiene `llama-server.exe` (cambia `llama_cpp_tmp` por esa carpeta si el `.zip` tiene otra carpeta dentro), borra los temporales y comprueba que el programa se ejecuta; debe mostrar `version: 4689`:
```
robocopy llama_cpp_tmp llama_cpp /E /MOVE
del llama_cpp.zip
llama_cpp\llama-server.exe --version
```

#### Descargar el modelo en la misma subcarpeta `llama_cpp`
Con `-C -`, si la descarga se corta, al repetir el comando continúa donde se quedó:
```
curl -L --fail -C - -o llama_cpp\DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf.part https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf
move /Y llama_cpp\DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf.part llama_cpp\DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf
```
El archivo debe ocupar unos 1,577 millones de bytes (1,540,254 KB en la captura de la guía).

#### Ejecutar Jupyter Notebook
```
jupyter notebook LLM.ipynb
```

#### Desactivar el entorno (al cerrar Jupyter)
```
conda deactivate
```

### `03_Iniciar_Jupyter.bat`: abrir Jupyter Notebook
```
conda activate entorno_hcia_llm
jupyter notebook LLM.ipynb
conda deactivate
```
El último comando se ejecuta cuando cierras Jupyter.

### `02_Detener_Jupyter.bat`: detener llama.cpp y cerrar Jupyter Notebook
Detener llama-server (y llama-cli, si lo abriste tú):
```
taskkill /F /IM llama-server.exe
taskkill /F /IM llama-cli.exe
```
Cerrar Jupyter: presiona `Ctrl + C` en la ventana donde corre, o ejecuta desde otra ventana:
```
conda activate entorno_hcia_llm
python -c "from jupyter_server.serverapp import list_running_servers as l, shutdown_server as d; s = list(l()); r = [d(x) for x in s]; [print('  ', x['url'], 'detenido' if ok else 'no respondio') for x, ok in zip(s, r)]; raise SystemExit(3 if not s else (0 if all(r) else 4))"
conda deactivate
```

### `04_Desinstalar_Entorno.bat`: borrar el entorno
Primero detén llama.cpp y Jupyter (comandos del apartado anterior) y después:
```
conda env remove -n entorno_hcia_llm -y
```
Si ya no necesitas llama.cpp ni el modelo, borra también la carpeta `llama_cpp` (el script pregunta antes de borrarla):
```
rmdir /S /Q llama_cpp
```

## Uso en Ubuntu

Los `.bat` son solo para Windows. En Ubuntu, crea el entorno con los comandos de la sección anterior (`conda create`, `conda activate` y los `pip install`) y después descarga llama.cpp y el modelo en la subcarpeta `llama_cpp`, desde la carpeta del repositorio:

```
mkdir -p llama_cpp && cd llama_cpp
wget https://github.com/ggml-org/llama.cpp/releases/download/b4689/llama-b4689-bin-ubuntu-x64.zip
unzip llama-b4689-bin-ubuntu-x64.zip
mv build/bin/* . && rm -r build llama-b4689-bin-ubuntu-x64.zip
wget -c https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q6_K_L.gguf
./llama-server --version
cd ..
jupyter notebook LLM.ipynb
```

Es la misma versión de llama.cpp de la guía (b4689), del repositorio oficial. El paquete de Ubuntu de la guía (`llama_cpp_ubuntu.zip`) se compiló en otra computadora y puede no funcionar en la tuya. Si `./llama-server --version` muestra un error con `libcurl.so.4`, instálala con `sudo apt install curl`. Los programas de llama.cpp deben ejecutarse desde la carpeta `llama_cpp` (así lo hace el cuaderno), porque ahí buscan sus bibliotecas.

En el cuaderno, la ventana del servicio se abre en `gnome-terminal` (o en `konsole`, `xfce4-terminal` o `xterm`, si es la que tienes), y el programa se escribe `./llama-server`, sin `.exe`. Para detenerlo fuera del cuaderno: `pkill -x llama-server`.

## Usar una GPU NVIDIA (opcional)

El modelo de 1.5B parámetros responde bien con la CPU, así que la GPU no hace falta. Si quieres usarla en Windows:

1. Ejecuta primero `01_Instalar_Entorno.bat`, para que existan la carpeta `llama_cpp` y el modelo.
2. Descarga estos dos archivos de la versión b4689 de llama.cpp (son unos 150 MB y 374 MB):
   - https://github.com/ggml-org/llama.cpp/releases/download/b4689/llama-b4689-bin-win-cuda-cu12.4-x64.zip
   - https://github.com/ggml-org/llama.cpp/releases/download/b4689/cudart-llama-bin-win-cu12.4-x64.zip
3. Descomprime los dos en la carpeta `llama_cpp` y acepta reemplazar los archivos.
4. En el cuaderno, agrega `-ngl 99` al final del comando del paso 1. Con `-ngl 99`, todas las capas del modelo se cargan en la GPU.

Necesitas un controlador de NVIDIA reciente, compatible con CUDA 12.4. En Linux, el paquete oficial de la versión b4689 solo usa la CPU; para usar la GPU hay que compilar llama.cpp con CUDA.

## Cambios respecto a la guía

El cuaderno usa los comandos y el código de la guía. Lo que cambia o se agrega se explica en el cuaderno con una *Nota del repositorio*:

- **Solo el experimento 2:** el cuaderno no incluye el experimento 1 (despliegue en la línea de comandos con `llama-cli`). Lo que el experimento 2 toma de él, llama.cpp y el modelo, lo descarga `01_Instalar_Entorno.bat` en la subcarpeta `llama_cpp`. Si el paquete de llama.cpp de la guía no se descarga, el script usa la misma versión (b4689) del repositorio oficial de GitHub.
- **Preparación:** dos celdas nuevas comprueban que llama.cpp y el modelo estén en `llama_cpp` y definen las funciones que abren y detienen el servicio web.
- **Paso 1:** el comando de la guía se ejecuta en una ventana nueva que abre el cuaderno. En Linux, el programa se escribe `./llama-server`, sin `.exe`. Otra celda espera a que el servicio termine de cargar el modelo antes del paso 3.
- **Paso 2:** no hace falta descargar el cuaderno de la guía, porque los pasos 3 a 6 tienen el mismo código.
- **Paso 4:** la guía escribe las marcas del prompt con la barra del teclado (`<|User|>`), pero en la plantilla del modelo llevan la barra ancha `｜` (`<｜User｜>`). Una celda compara las dos formas con la API `/tokenize` del servicio.
- **Paso 5:** se ordenó la sangría del código (es el mismo código) y una celda muestra cómo quitar el proceso de pensamiento con una expresión regular, como sugiere la guía.
- **2.3:** una nota resume los parámetros de llama.cpp que la guía describe en el experimento 1; una celda permite comparar respuestas con distintos valores de `temperature`, `top_k` y `repeat_penalty`, y otra detiene el servicio web al terminar.
- **Enlaces:** llama.cpp se mudó de `ggerganov/llama.cpp` a `ggml-org/llama.cpp`, y las carpetas de sus ejemplos cambiaron de lugar en versiones posteriores. El cuaderno usa los enlaces de la versión b4689.

## Notas

- El modelo responde mejor en inglés. Puedes preguntarle en español, pero suele pensar en inglés o en chino y sus respuestas son menos precisas.
- El texto entre `<think>` y `</think>` es el proceso de pensamiento del modelo. Con preguntas sencillas, como *Who are you?*, queda vacío.
- Si la ventana de llama-server muestra un error porque el puerto 8080 está ocupado, ya hay un servicio en ejecución (o lo usa otro programa). Detén los servicios con la última celda del cuaderno o con `02_Detener_Jupyter.bat` y vuelve a ejecutar la celda del paso 1.
- Si llama.cpp deja de funcionar, borra los programas de la carpeta `llama_cpp` (puedes dejar el modelo `.gguf`) y vuelve a ejecutar `01_Instalar_Entorno.bat`.

## Créditos

El experimento, los comandos y el código provienen de *HCIA-AI V4.0 Model Deployment and Application Lab Guide* de Huawei Technologies Co., Ltd., a quien pertenecen los derechos de ese material. La traducción y las notas son de este repositorio. llama.cpp es de Georgi Gerganov y los colaboradores del proyecto ggml-org/llama.cpp (licencia MIT). El modelo DeepSeek-R1-Distill-Qwen-1.5B es de DeepSeek (licencia MIT) y se basa en Qwen2.5-Math-1.5B del equipo Qwen (licencia Apache 2.0); la versión cuantizada en formato GGUF es de bartowski.
