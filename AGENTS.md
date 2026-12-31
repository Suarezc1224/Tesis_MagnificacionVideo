# Instrucciones de Codex para esta tesis

Proyecto: magnificación de video en MATLAB; comparación principal EVM, PVM y Riesz. Trabajar en español. Las instrucciones actuales del usuario y las políticas del entorno tienen precedencia sobre estos documentos.

## Antes de trabajar

1. Leer [Codex/README.md](Codex/README.md), [PROGRESO](Codex/PROGRESO.md), [PENDIENTES](Codex/PENDIENTES.md) y [RESTRICCIONES](Codex/RESTRICCIONES.md). Consultar los demás documentos sólo según la tarea.
2. Confirmar la raíz y revisar `git status --short`. `Tesis3/Evaluacion` y `Tesis3/Filtros` son repositorios anidados con cambios previos: no revertirlos, restaurarlos ni sincronizarlos automáticamente.
3. Identificar la versión y las fuentes antes de actuar: resultados históricos de `Desarrollo`/`Tesis2` y código `2026.11-classical` de `Tesis3` no son una misma corrida.
4. Retomar el punto de continuación de PROGRESO; no repetir tareas completadas. Distinguir confirmado, reportado por una fuente local, inferido y pendiente de verificar.

## Reglas obligatorias

- Mantener cambios mínimos e incrementales; preservar código, evidencia y cambios del usuario ajenos a la tarea.
- No crear respaldos, comprimidos, versiones portables ni duplicados de recursos. Referenciar los originales. No copiar datasets, videos, imágenes, modelos, resultados ni entornos. Pedir autorización antes de eliminar archivos existentes.
- No ejecutar simulaciones, experimentos, entrenamientos ni regenerar datos durante tareas de contexto/documentación. Una tarea experimental posterior requiere una instrucción que autorice ese alcance; documentar el protocolo antes de ejecutarlo.
- No reinstalar dependencias, cambiar configuraciones globales, guardar secretos, exportar conversaciones masivamente ni hacer commits/pushes automáticos.
- Explorar primero documentación, nombres y metadatos; usar `rg` y lecturas acotadas. No recorrer contenido binario o dependencias masivamente.
- No presentar planes como resultados ni una prueba corta como eficacia experimental. No inventar mediciones, referencias o conversaciones anteriores. No incorporar texto de plantillas de otros proyectos.
- Respetar el protocolo científico y las limitaciones de [CONTEXTO](Codex/CONTEXTO.md) y [DECISIONES](Codex/DECISIONES.md).

## Habilidades y agentes

Inventarios: [habilidades](Codex/skills/README.md) y [agentes](Codex/agents/README.md). Las definiciones únicas están en `.agents/skills/*/SKILL.md` y `.codex/agents/*.toml`.

Para contexto, código, evidencia y bibliografía, consultar según corresponda `tesis-contexto`, `tesis-revision-matlab`, `tesis-analisis-resultados` y `tesis-referencias`. Si el cliente no descubre una habilidad, leer directamente su archivo en el inventario.

Para redactar o corregir la tesis en Overleaf, incluso en el chat, aplicar [tesis-overleaf](.agents/skills/tesis-overleaf/SKILL.md). Para preparar o revisar su PDF, combinar [tesis-pdf](.agents/skills/tesis-pdf/SKILL.md) con la habilidad de PDF disponible. Ambas siguen la [guía de redacción](Codex/ESTILO_TESIS.md).

Agentes: `tesis_matlab`, `tesis_evidencia`, `tesis_redaccion`. Usarlos sólo cuando el usuario solicite delegación; no iniciar varios agentes para mantener documentación. El agente principal coordina e integra. Si el cliente no permite agentes personalizados, usar la definición como instrucciones del agente principal, sin simular una ejecución delegada.

## Después de una tarea importante

Actualizar sólo lo afectado: PROGRESO (hecho, evidencia, verificación y punto exacto de continuación), PENDIENTES (prioridades), DECISIONES (motivo y alternativas), y documentación/habilidades/agentes cuyos procedimientos hayan cambiado. Registrar errores relevantes y soluciones verificadas; señalar pruebas no ejecutadas y por qué. Conservar referencias a resultados originales y evitar transcribir logs o historiales completos.
