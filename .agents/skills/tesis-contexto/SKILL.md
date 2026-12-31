---
name: tesis-contexto
description: Recuperar o mantener el contexto de Tesis_MagnificacionVideo al retomar una sesión o cerrar una tarea importante, usando AGENTS y Codex sin repetir experimentos ni explorar recursos pesados.
---

# Recuperación y mantenimiento del contexto

## Activación y herramientas

Usar al retomar este proyecto o cuando una tarea importante cambie su estado, decisiones o procedimientos. Herramientas: lectura/edición de Markdown, `rg`, metadatos y Git en lectura. No necesita MATLAB, conectores ni dependencias nuevas.

## Procedimiento

1. Confirmar la raíz por AGENTS.md y leer [índice](../../../Codex/README.md), [progreso](../../../Codex/PROGRESO.md), [pendientes](../../../Codex/PENDIENTES.md) y [restricciones](../../../Codex/RESTRICCIONES.md). Revisar el estado Git; conservar cambios previos de los repositorios anidados.
2. Identificar la tarea solicitada y su línea: histórico Desarrollo/Tesis2, implementación Tesis3, tesis o presentación. Leer sólo las referencias necesarias del índice.
3. Contrastar lo que se va a utilizar con el archivo fuente pertinente. Etiquetar como confirmado, reportado, inferido o desconocido; no reconstruir conversaciones inaccesibles.
4. Retomar la acción registrada si sigue dentro del encargo. Si el sistema está completado y no hay una tarea científica solicitada, explicar el estado y obtener el alcance faltante antes de ejecutar trabajo dependiente de él.
5. Al finalizar trabajo importante, editar de forma puntual PROGRESO con resultado, evidencia original, comprobación realizada/no realizada y siguiente acción exacta. Ajustar PENDIENTES; registrar en DECISIONES sólo elecciones que afecten trabajo futuro. Actualizar instrucciones, habilidad o agente si su procedimiento cambió.

## Restricciones

No regenerar todos los documentos por rutina. No convertir una lectura de contexto en auditoría exhaustiva, simulación, entrenamiento o instalación. No copiar recursos, crear respaldos/comprimidos, exportar chats, almacenar secretos, modificar configuración global ni hacer commits/pushes. No confundir tablas históricas con pruebas Tesis3 ni texto SCADA de la plantilla con resultados de esta tesis.

## Resultado esperado

Un estado breve y trazable, archivos de contexto actualizados únicamente donde corresponda y un punto de continuación que otra sesión pueda ejecutar sin adivinar entradas, versión, autorización o verificación pendiente.
