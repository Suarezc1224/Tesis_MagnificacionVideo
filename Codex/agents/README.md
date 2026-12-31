# Agentes especializados

El agente principal de la sesión coordina: define alcance, entrega a cada agente sólo fuentes pertinentes, resuelve discrepancias y actualiza el contexto. No necesita una definición duplicada de coordinador.

| Nombre nativo | Propósito | Definición única |
| --- | --- | --- |
| `tesis_matlab` | Implementación/revisión acotada de MATLAB y sus rutas, filtros, controles y metadatos | [tesis_matlab.toml](../../.codex/agents/tesis_matlab.toml) |
| `tesis_evidencia` | Análisis y validación crítica de resultados existentes, sin modificar evidencia ni ejecutar ensayos | [tesis_evidencia.toml](../../.codex/agents/tesis_evidencia.toml) |
| `tesis_redaccion` | Investigación y redacción de tesis/bibliografía con afirmaciones trazables | [tesis_redaccion.toml](../../.codex/agents/tesis_redaccion.toml) |

Las definiciones TOML contienen propósito, conocimientos, responsabilidades, activación, instrucciones, herramientas, restricciones, entregable y coordinación. No fijan un modelo ni permisos del sistema.

## Coordinación

Activar sólo cuando el usuario pida delegación y el cliente exponga un mecanismo compatible. Encargar una pregunta concreta, versión, archivos autorizados y resultado verificable. Separar áreas de escritura; `tesis_evidencia` entrega hallazgos en lectura. El principal integra los resultados y escribe PROGRESO/DECISIONES/PENDIENTES; no permitir ediciones concurrentes de esos archivos. No delegar la mera generación de esta documentación.

Si la herramienta de subagentes no permite seleccionar el nombre nativo, proporcionar su `developer_instructions` como encargo explícito en lugar de afirmar que se cargó automáticamente. Si no hay subagentes, el principal aplica el mismo perfil secuencialmente. Esa alternativa conserva el procedimiento, sin prometer ejecución paralela.

La disponibilidad real depende del cliente, la cuenta y las políticas del espacio de trabajo; las restricciones de sólo lectura de un perfil son instrucciones y no un sandbox independiente. Detalles y fuentes: [compatibilidad](../config/COMPATIBILIDAD.md).
