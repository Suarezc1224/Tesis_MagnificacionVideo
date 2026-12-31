# Contexto permanente de la tesis

Fecha de establecimiento: **2026-12-07**, America/Guayaquil. Este sistema conserva conocimiento e instrucciones en la carpeta del proyecto. No contiene copias de los recursos científicos.

## Recuperar el contexto en otra sesión

1. Abrir la raíz `Tesis_MagnificacionVideo`, no un repositorio anidado. Pedir a Codex que lea [AGENTS.md](../AGENTS.md).
2. Leer [PROGRESO](PROGRESO.md), [PENDIENTES](PENDIENTES.md) y [RESTRICCIONES](RESTRICCIONES.md). Revisar el estado Git actual sin modificarlo.
3. Elegir la documentación y habilidad pertinentes en la tabla siguiente. Verificar las rutas y la evidencia sólo en el área que se vaya a usar.
4. Continuar desde el punto registrado en PROGRESO dentro del alcance solicitado. Al cerrar una tarea importante, actualizar ese punto de forma incremental.

Prompt listo para usar: [prompts/continuar.md](prompts/continuar.md). No es necesario exportar chats ni cambiar ajustes globales.

## Índice y fuente única de cada tema

| Documento | Consultarlo para |
| --- | --- |
| [CONTEXTO](CONTEXTO.md) | Objetivos, problema, alcance, metodología y fuentes |
| [INSTRUCCIONES](INSTRUCCIONES.md) | Preferencias explícitas y mantenimiento incremental |
| [ESTILO_TESIS](ESTILO_TESIS.md) | Redacción académica para Overleaf y revisión del PDF de la tesis |
| [PROGRESO](PROGRESO.md) | Evidencia disponible, errores conocidos y punto de continuación |
| [DECISIONES](DECISIONES.md) | Decisiones y alternativas descartadas |
| [ARQUITECTURA](ARQUITECTURA.md) | Rutas, componentes y flujo de datos |
| [ENTORNO](ENTORNO.md) | Herramientas y comandos con sus efectos |
| [RESTRICCIONES](RESTRICCIONES.md) | Límites obligatorios y archivos preexistentes |
| [PENDIENTES](PENDIENTES.md) | Trabajo abierto y criterio de cierre |
| [skills/README](skills/README.md) | Inventario y rutas de habilidades nativas |
| [agents/README](agents/README.md) | Agentes, coordinación y alternativa sin delegación |
| [config/COMPATIBILIDAD](config/COMPATIBILIDAD.md) | Descubrimiento nativo, permisos y cambio de cuenta |

## Cómo interpretar lo registrado

- **Confirmado:** instrucción explícita del usuario o inspección directa del archivo indicado.
- **Reportado:** resultado descrito en documentación/registro local; no se volvió a ejecutar aquí.
- **Inferido:** interpretación razonable pendiente de confirmación; no convertirla en requisito.
- **Pendiente/desconocido:** falta evidencia o una decisión del usuario.

Las fuentes originales prevalecen para sus datos; si se contradicen, contrastar código y registros pertinentes y dejar constancia de la discrepancia. No asumir que el README más general está actualizado. No se dispone de conversaciones anteriores a esta solicitud.
