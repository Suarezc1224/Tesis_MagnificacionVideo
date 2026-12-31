# Habilidades del proyecto

Las definiciones completas existen una sola vez en `.agents/skills`. Este directorio es su inventario, no una segunda instalación.

| Nombre | Activación | Definición única |
| --- | --- | --- |
| `tesis-contexto` | Recuperar una sesión o mantener progreso/decisiones después de trabajo importante | [SKILL.md](../../.agents/skills/tesis-contexto/SKILL.md) |
| `tesis-revision-matlab` | Desarrollar, revisar o corregir procesamiento/evaluación MATLAB de esta tesis | [SKILL.md](../../.agents/skills/tesis-revision-matlab/SKILL.md) |
| `tesis-analisis-resultados` | Interpretar métricas/figuras y comprobar comparabilidad usando evidencia existente | [SKILL.md](../../.agents/skills/tesis-analisis-resultados/SKILL.md) |
| `tesis-referencias` | Investigar una afirmación o mantener citas y bibliografía científica de la tesis | [SKILL.md](../../.agents/skills/tesis-referencias/SKILL.md) |
| `tesis-overleaf` | Redactar o revisar el texto de la tesis para Overleaf, en el chat o en fuentes LaTeX | [SKILL.md](../../.agents/skills/tesis-overleaf/SKILL.md) |
| `tesis-pdf` | Preparar el PDF de la tesis, revisar su redacción y presentación y localizar correcciones en TeX | [SKILL.md](../../.agents/skills/tesis-pdf/SKILL.md) |

Las dos habilidades de escritura consultan la misma [guía de redacción](../ESTILO_TESIS.md). La revisión del PDF se combina con la herramienta de PDF disponible en el cliente.

Se permite selección automática por descripción. Para invocación explícita, mencionar el nombre o `$tesis-contexto`, según la interfaz del cliente. Si no aparecen, abrir directamente el SKILL.md indicado y aplicar su procedimiento. Cada uno declara herramientas, restricciones y resultado esperado; no exige instalaciones o conectores.

Ver [compatibilidad](../config/COMPATIBILIDAD.md) para descubrimiento nativo. No crear copias globales ni duplicar las habilidades dentro de `Codex/skills`.
