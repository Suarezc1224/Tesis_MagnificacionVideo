# Presentación de avance de magnificación de video

Presentación académica en LaTeX Beamer, formato 16:9. Fecha de corte: 2 de diciembre de 2026. El PDF contiene 35 diapositivas: una portada, 30 de exposición principal, dos de anexo técnico y dos de referencias. Los anexos incluyen una tabla de valores y la inspección de una subbanda.

## Archivos principales

- `avance_magnificacion.tex`: diapositivas y notas del presentador mediante `\note{...}`.
- `avance_magnificacion.pdf`: versión compilada para proyectar.
- `estilo.tex`: fuentes, colores, tamaños y plantillas compartidas.
- `graficas/`: gráficos PGFPlots y tabla editables en LaTeX.
- `datos/`: copias de las mediciones utilizadas y datos de los gráficos.
- `figuras/`: copias de figuras y capturas existentes.
- `bibliografia.bib`: selección de entradas originales de la bibliografía de la tesis, con las mismas claves.
- `procedencia.json`: rutas originales y SHA256 de los activos copiados.
- `tex/beamer/`: copia local sin modificaciones de Beamer 3.78, obtenida de CTAN, con sus licencias. Evita depender de la instalación automática de este paquete.

La carpeta es independiente de la compilación de la tesis. Se puede copiar completa a otro equipo o subirla como proyecto a Overleaf.

Se incluyen Beamer y los archivos de tamaños de fuente de `extsizes` porque no estaban instalados en el entorno local. `rutas_beamer.tex` permite localizarlos al abrir el documento en TeXstudio y `compilar.ps1` configura adicionalmente la búsqueda recursiva. No se cambia la instalación global de MiKTeX. Las procedencias y licencias se conservan dentro de `tex/`.

## Compilar en TeXstudio

1. Abre `avance_magnificacion.tex`.
2. Selecciona **XeLaTeX** como compilador.
3. Ejecuta XeLaTeX, BibTeX y dos veces XeLaTeX.

En Overleaf, selecciona igualmente XeLaTeX y este archivo como documento principal. El estilo utiliza Arial y Consolas cuando están instaladas, con alternativas TeX Gyre Heros y Latin Modern Mono para otros entornos. El contenido matemático utiliza las fuentes de LaTeX.

En PowerShell, desde esta carpeta:

```powershell
.\compilar.ps1
```

El script guarda los auxiliares en `build/` y copia el PDF final a esta carpeta. No modifica la tesis ni repite experimentos de MATLAB.

## Organización y uso

La exposición principal está pensada para unos 25–30 minutos, ajustables según el tiempo disponible. Para una exposición breve se pueden omitir las diapositivas de detalle piramidal, los complementos o el anexo. Las etiquetas de cada `frame` permiten localizarlas rápidamente.

El estilo toma de la tesis el azul institucional, el logotipo y la tipografía Arial. Las figuras reproducidas conservan las etiquetas de sus autores; las notas explican las correspondencias cuando procede.

## Cómo interpretar la evidencia

Se distinguen expresamente dos conjuntos:

1. **Ensayo inicial archivado en Desarrollo/**: tres originales, 21 salidas con alpha=15 y nueve controles alpha=0. Los gráficos de resultados provienen de sus AVI medidos y de `metricas.csv`. No representan nuevas corridas de Tesis3.
2. **Verificación de Tesis3 del 29/11/2026**: pruebas de consistencia numérica, rutas de procesamiento, interfaces y exportaciones. La gráfica del evaluador utiliza una salida ideal generada analíticamente, no la salida de un algoritmo.

Las tablas históricas pertenecen a funciones archivadas de Tesis2. La versión `2026.11-classical` incorpora cambios de implementación, por lo que se requieren nuevas corridas y calibración antes de comparar versiones. Una verificación corta de funcionamiento no demuestra superioridad visual, validez en videos reales ni tiempo real.

La adquisición real, los ensayos calibrados, el piloto y la evaluación subjetiva se presentan como trabajo pendiente. Los campos NaN de tiempo y recursos no se sustituyen por cifras inventadas. Las ganancias de intensidad del círculo se distinguen de las ganancias de desplazamiento.

## Fuentes y exclusiones

Se utilizaron los capítulos de Generalidades, Marco teórico, Estado del arte, Metodología y Desarrollo, los CSV archivados, la documentación de validación de Tesis3 y sus capturas. No se usaron los apartados que todavía contienen texto de la plantilla SCADA/Modbus, porque no describen este proyecto.

Las figuras originales de EVM, PVM y Riesz provienen de las versiones de autor identificadas en la tesis y conservan atribución y referencia a CC BY-NC-SA 4.0. El inventario completo y las notas de procedencia de la tesis están en `TT_Overleaft/figures/articulos/LEEME.txt`. Las otras ilustraciones y gráficas son de elaboración propia o capturas del software del proyecto.

Los valores de los gráficos están en `datos/ganancias.dat`, derivados de `datos/metricas_historicas.csv`. Para actualizar resultados hay que regenerar ese archivo y la tabla de valores, revisar las afirmaciones de las diapositivas y recompilar. Mantén identificada cada nueva versión del ensayo.
