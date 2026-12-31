# Instrucciones y preferencias del usuario

Origen confirmado: solicitud de configuración permanente recibida el 2026-12-07. No se atribuyen preferencias a conversaciones inaccesibles.

- Conservar contexto dentro de este proyecto y permitir retomarlo con otras sesiones, modelos o cuentas Plus/Business.
- Usar exactamente `Codex` como carpeta de conocimiento y un `AGENTS.md` conciso en la raíz.
- Proceder directamente con el trabajo autorizado. Resolver decisiones rutinarias con el contexto disponible; pedir información sólo si afecta al alcance o a una acción que necesita autorización.
- Trabajar en español; entregar resúmenes breves y rutas concretas.
- Mantener las pruebas de algoritmos en carpetas independientes de `AlgorritmoVM`. La ubicación actual es [Reportes/PruebasVM](../Reportes/PruebasVM/README.md).
- Crear sólo documentos, habilidades y agentes con utilidad real. Mantener una definición única de cada habilidad/agente en su ubicación nativa y un inventario dentro de `Codex`.
- Diferenciar hechos, resultados reportados, inferencias y asuntos desconocidos. Conservar procedencia y limitaciones de las afirmaciones.
- Minimizar tokens, almacenamiento, CPU/GPU, RAM y tiempo. Empezar por documentación y metadatos, sin explorar binarios, datasets o dependencias exhaustivamente.
- Actualizar documentos existentes por cambios puntuales; no regenerar todo el sistema en cada sesión.
- Aplicar las prohibiciones de [RESTRICCIONES](RESTRICCIONES.md). No crear un sistema de respaldos o portabilidad.

## Mantenimiento tras trabajo importante

Modificar PROGRESO con el resultado, archivos originales, verificación realizada/no realizada y siguiente acción. Cerrar o ajustar PENDIENTES. Registrar en DECISIONES sólo elecciones que cambien el comportamiento futuro, incluyendo motivo y alternativas descartadas. Si cambia un comando, formato, supuesto o limitación, actualizar ENTORNO, ARQUITECTURA o la habilidad/agente correspondiente.

No transcribir chats completos, logs extensos ni repetir las mismas instrucciones en cada documento. Usar fechas locales y referencias relativas a la raíz; rutas externas sólo cuando sea necesario y marcadas como dependientes de la máquina. Una prohibición específica de esta tarea no debe presentarse como autorización para futuras ejecuciones.
