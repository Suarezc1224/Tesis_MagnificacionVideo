---
name: tesis-overleaf
description: Redactar, reescribir o revisar en español académico los capítulos, resúmenes, ecuaciones, figuras y tablas de la tesis de magnificación de video para Overleaf o LaTeX en TT_Overleaft. Incluye borradores solicitados en el chat.
---

# Redacción de la tesis en Overleaf

Aplicar la [guía de estilo compartida con el PDF](../../../Codex/ESTILO_TESIS.md) antes de redactar. Para una propuesta en el chat, entregar el fragmento en el formato solicitado. Para una edición, cambiar sólo las fuentes correspondientes al encargo.

## Preparar el fragmento

1. Seguir los `\input` activos de [main.tex](../../../TT_Overleaft/main.tex) hasta el archivo que contiene el pasaje. Consultar el objetivo y los párrafos vecinos. El número del archivo puede diferir del capítulo impreso. El diagrama de arquitectura, la implementación de los algoritmos y los protocolos pertenecen a Metodología. Resultados comienza con la interfaz de MATLAB y sus tres capturas, seguidas de las comprobaciones y las mediciones. La carpeta Desarrollo conserva fragmentos de ambos capítulos.
2. Identificar qué se quiere explicar, qué evidencia lo respalda y qué queda por comprobar. Al interpretar mediciones, seguir [tesis-analisis-resultados](../tesis-analisis-resultados/SKILL.md). Al verificar literatura o claves, seguir [tesis-referencias](../tesis-referencias/SKILL.md). Excluir contenido heredado de SCADA, Modbus o MACsec.
3. Escribir en prosa explicativa. Dar a cada decisión una finalidad y a cada conclusión un resultado verificable. Ajustar la transición de entrada y salida para que el fragmento encaje en la sección.

## Integrar en LaTeX

- Mantener los comandos de la plantilla, los símbolos del capítulo y las claves de [glosario](../../../TT_Overleaft/sections/00_Glosario.tex) y [bibliografía](../../../TT_Overleaft/Bibliografia.bib). Usar `\gls` según la definición existente y `\cite` junto a la afirmación. La plantilla genera la numeración bibliográfica.
- Conservar las etiquetas. Para remitir a elementos, usar `\fig`, `\tab`, `\ref` o `\eqref` según el contexto, sin duplicar el nombre del elemento. Colocar `\label` después de `\caption` en tablas y figuras. Usar un espacio de no separación entre valor y unidad, por ejemplo `30~Hz`.
- Introducir la ecuación en la oración, definir sus términos y explicar cómo se aplica. Por ejemplo, en los estímulos sintéticos la referencia `\eqref{eq:met_amplitud_ganancia}` remite al cociente de amplitudes. Verificar que la etiqueta sigue activa antes de reutilizarla.

## Comprobar y entregar

Releer el pasaje junto a su contexto y comprobar las claves y referencias afectadas. Cuando la tarea requiera compilar, seguir [ENTORNO](../../../Codex/ENTORNO.md) desde `TT_Overleaft` y revisar las páginas con [tesis-pdf](../tesis-pdf/SKILL.md). Informar del archivo o sección, los cambios, las comprobaciones realizadas y cualquier evidencia pendiente. Distinguir la edición local de una publicación en Overleaf.
