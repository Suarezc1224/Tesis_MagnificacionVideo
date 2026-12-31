---
name: tesis-revision-matlab
description: Desarrollar, revisar o corregir MATLAB de magnificación y evaluación de esta tesis, distinguiendo Tesis2 de Tesis3 y verificando filtros, rutas, controles y metadatos antes de ejecutar pruebas autorizadas.
---

# Desarrollo y revisión MATLAB

## Activación, conocimientos y herramientas

Usar para cambios o revisiones concretas del código. Requiere distinguir EVM de intensidad, fase con pirámide orientable y Riesz, muestreo temporal, ROI y reconstrucción. Herramientas: `rg`, lectura/diff Git y editor; MATLAB con toolboxes existentes sólo cuando ejecutar pruebas pertenezca al encargo.

Consultar [arquitectura](../../../Codex/ARQUITECTURA.md), [decisiones](../../../Codex/DECISIONES.md), [entorno](../../../Codex/ENTORNO.md) y el protocolo de la versión afectada.

## Procedimiento

1. Identificar versión y ruta real desde GUI/callback hasta algoritmo. En Tesis3 hay nombres repetidos: revisar el iniciador y `which ... -all` si se inicia MATLAB. En el histórico, consultar `Desarrollo/datos/rutas_funciones.txt` y LEEME.
2. Trazar frecuencia de captura frente a FPS de reproducción, banda respecto a Nyquist, alpha/ganancia, escalas/orientaciones, ROI fuente, cuadros y resolución útil. Revisar AVI+JSON y guardado sólo si la tarea los afecta.
3. En filtros, comprobar simetría conjugada FFT, normalización Butterworth, semántica IIR/FIR y bordes. No atribuir correcciones Tesis3 a resultados de Tesis2. Para complementos, revisar `codigo/methods/README.md` y declarar adaptaciones respecto del paper.
4. Hacer el cambio mínimo preservando trabajo ajeno y evidencia. No modificar ambas GUIs sólo por semejanza. Una revisión puede entregar hallazgos sin editar.
   Para AlgorritmoVM, ubicar las pruebas, ejemplos de verificación y sus resultados fuera del código de aplicación, en [Reportes/PruebasVM](../../../Reportes/PruebasVM/README.md). Mantener los MEX originales separados de la ejecución local.
5. Elegir una comprobación que resuelva el riesgo concreto. La revisión estática no certifica comportamiento numérico. `probar_tesis3` genera temporales y procesa datos: usarlo sólo con ejecución dentro del alcance autorizado. No repetir lotes históricos para validar documentación.
6. Informar comportamiento antes/después, rutas, verificación y límites. Actualizar el contexto tras cambios importantes.

## Restricciones y resultado esperado

No sobrescribir fuentes/datos/resultados históricos, crear respaldos o copias, reinstalar dependencias, cambiar ajustes globales ni hacer commits/pushes. No asumir que alpha=0 histórico es reconstrucción pura ni equivalencia por igual banda nominal. No ejecutar experimentos o entrenamientos ajenos al encargo. Entregar un cambio acotado o hallazgos con ruta/función, impacto y comprobación adecuada; indicar pruebas no ejecutadas y motivo.
