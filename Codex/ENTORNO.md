# Entorno y comandos

Inspección del 2026-12-07. No se instalaron dependencias ni se inició MATLAB.

## Herramientas observadas

| Herramienta | Evidencia y límite |
| --- | --- |
| Windows + PowerShell | Consultar la raíz local con `git rev-parse --show-toplevel` desde el repositorio principal |
| MATLAB R2024a | Ejecutable localizado en `C:/Program Files/MATLAB/R2024a/bin/matlab.exe`; validaciones previas reportan esa versión. No se verificó licencia/toolboxes cargados |
| Toolboxes de imágenes/señales | Requeridos por la documentación Tesis3; requisitos MEX específicos deben contrastarse con las rutinas correspondientes |
| MiKTeX | Se localizaron `xelatex`, `bibtex` y `pdflatex` en PATH; no se recompiló el documento |
| Git, rg, Node.js | Disponibles para inspección y mantenimiento documental |
| Codex desktop | Ruta instalada identifica `26.1201.5006.0`; `codex --version` devolvió `codex-cli 0.174.0-alpha.17`, con advertencias de acceso a temporales/alias en el sandbox |
| Python | Los alias WindowsApps `python`/`py` no acreditan una instalación utilizable; `py -0p` falló por acceso. Codex dispone de un Python incluido localizable con su herramienta de dependencias; esa ruta depende de la versión instalada |

El proyecto es principalmente MATLAB/LaTeX. No se encontró un manifiesto general de dependencias entre los documentos inspeccionados. No crear ni reinstalar un entorno para recuperar contexto.

## Comprobaciones de lectura

Desde PowerShell en la raíz:

```powershell
Get-Content AGENTS.md
Get-Content Codex/PROGRESO.md
git status --short
git -C Tesis3/Evaluacion status --short
git -C Tesis3/Filtros status --short
```

Acotar la salida del estado anidado cuando sólo interesen conteos; puede contener muchos cambios previos. Usar `rg --files` con glob de extensiones y rutas concretas. Evitar datos y dependencias en búsquedas de texto.

## Uso de MATLAB para una tarea que lo requiera

Comandos documentados, **no ejecutados en esta configuración**. Abrir interfaces no autoriza procesar ni guardar un ensayo.

```matlab
% Desde la raíz del proyecto, si Tesis3 está disponible localmente.
cd('Tesis3')
iniciar_tesis3('Filtros')
% Alternativas, cerrando antes la GUI anterior:
% iniciar_tesis3('Evaluacion')
% evaluar_videos
```

Después de un cambio funcional y sólo con ejecución dentro del alcance autorizado, `probar_tesis3` ejecuta comprobaciones numéricas, procesamiento y exportación y genera temporales. Antes, leer `Tesis3/documentacion/VALIDACION.md` y comprobar `which gui_magnification -all`/`which phaseAmplify -all` según las funciones afectadas. No ejecutarlo como simple lectura de contexto.

La reproducción del lote histórico está descrita en `Desarrollo/LEEME.txt`. Sus comandos procesan/escriben resultados; no ejecutarlos para verificar esta documentación. Los generadores de `Herramientas/VideosSinteticos` reemplazan entradas existentes; no usarlos sin una tarea que autorice esa operación.

## Compilación documental cuando se solicite

En este equipo, usar XeLaTeX directamente desde `TT_Overleaft`. TeXstudio ya reconoce la directiva de `main.tex`. En consola se verificó `xelatex -disable-installer -interaction=nonstopmode -halt-on-error -file-line-error main.tex`. Si cambia la bibliografía o se regeneran los auxiliares, ejecutar también `bibtex -disable-installer main` y dos pasadas de XeLaTeX. Revisar el registro y las páginas afectadas.

También se verificó `latexmk` 4.90 con XeLaTeX sobre un documento de prueba el 18 de diciembre de 2026. MiKTeX tiene instalado el paquete `latexmk` y utiliza el Perl de Git disponible en `C:\Program Files\Git\usr\bin`, al final del PATH del usuario. Las aplicaciones que conservan el entorno anterior deben volver a abrirse. Si cambia la instalación de Git, comprobar `where.exe perl`, `miktex packages info latexmk` y `latexmk -v` en una consola nueva. Evitar compilaciones simultáneas sobre `main.pdf`.

Para el informe independiente, `Desarrollo/LEEME.txt` indica dos pasadas de `pdflatex` sobre `desarrollo_comparacion.tex`, usando las figuras/tablas existentes. La presentación tiene su procedimiento en `presentaciones/README.md`. Compilar genera o actualiza auxiliares/PDF: hacerlo sólo en tareas que lo necesiten.
