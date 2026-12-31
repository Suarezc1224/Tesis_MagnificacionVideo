# Configuración local y límites de continuidad

Comprobación documental: 2026-12-07. Cliente observado: Codex desktop `26.1201.5006.0`, CLI `0.174.0-alpha.17`. No se inspeccionaron credenciales ni se modificó configuración global.

## Mecanismos elegidos

- **Instrucciones:** `AGENTS.md` en la raíz, con enlaces a Codex. Codex construye sus instrucciones al iniciar; las políticas administradas y las instrucciones de la sesión conservan su precedencia. Fuente: [guía oficial AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md).
- **Habilidades de repositorio:** `.agents/skills/<nombre>/SKILL.md`, con frontmatter `name` y `description`. `Codex/skills` contiene sólo el inventario. Descubrimiento y selección dependen del cliente; si no aparecen, reiniciar la sesión o leer el archivo directamente. Fuente: [guía oficial de skills](https://learn.chatgpt.com/docs/build-skills#where-to-save-skills).
- **Agentes personalizados:** archivos TOML independientes en `.codex/agents`, con `name`, `description` y `developer_instructions`. No hace falta crear un `config.toml` global ni fijar modelos para conservar estas definiciones. Heredan permisos del padre; no crean un sandbox separado. Fuente: [guía oficial de subagentes](https://learn.chatgpt.com/docs/agent-configuration/subagents#custom-agents).

Estas rutas nativas están **dentro de la raíz del proyecto**, fuera de Codex sólo por compatibilidad. No son copias adicionales. No se crearon hooks, MCP, automatizaciones ni servicios.

## Qué está verificado y qué no

El 31 de diciembre de 2026 el cliente mostró las seis habilidades y los tres perfiles de agente del proyecto. Se usó `tesis-contexto` sin lanzar agentes. En otro equipo, comprobar que el cliente muestra los nombres de los inventarios de [habilidades](../skills/README.md) y [agentes](../agents/README.md).

El 30 de diciembre de 2026 se validaron las seis habilidades con `quick_validate.py` y los tres TOML con `tomllib`. El Python incluido con Codex pudo usar PyYAML de `tmp/trad_lib` añadiendo esa ruta sólo al proceso de validación. Es un recurso local opcional.

### Comprobación inicial del 7 de diciembre de 2026

Se comprobaron los 21 archivos nuevos, 71 enlaces locales, los frontmatter YAML simples de cuatro habilidades y el parseo de tres TOML con `tomllib`. `quick_validate.py` no pudo ejecutarse por falta de PyYAML; la comprobación alternativa cubrió el subconjunto YAML usado, campos, nombres, descripciones y marcadores pendientes, sin instalar dependencias. No equivale a probar el descubrimiento del cliente.

No se abrió una segunda sesión ni se lanzaron agentes para probar la carga, por alcance y consumo de recursos. La herramienta de delegación disponible en esta sesión acepta un encargo textual y no expone un selector de nombre de perfil: por ello no se afirma que estos TOML se hayan ejecutado aquí. Su definición sirve también como instrucciones reutilizables.

El helper de manual de la habilidad openai-docs falló por resolución DNS en shell. La documentación específica se consultó por web; no se modificaron proxies o red. Las fuentes oficiales pueden evolucionar: si otro cliente rechaza un formato, verificar su versión y la guía correspondiente antes de cambiar las definiciones.

## Al cambiar de cuenta o espacio de trabajo

1. Abrir la raíz del proyecto local o una revisión de Git que incluya [AGENTS.md](../../AGENTS.md), los documentos de `Codex/`, `.agents/skills/` y `.codex/agents/`. Para comprobar qué archivos contiene la revisión actual, ejecutar `git ls-tree -r --name-only HEAD -- AGENTS.md Codex .agents/skills .codex/agents`.
2. Recuperar contexto con `Codex/prompts/continuar.md`. Los Markdown siguen siendo legibles aunque no haya selección nativa de skills/agentes.
3. Comprobar herramientas, licencias, permisos de escritura, acceso a red y políticas administradas de la nueva sesión; no asumir que se trasladan con los archivos.
4. Si el perfil nativo no está disponible, aplicar su definición en el agente principal. No instalar copias globales ni cambiar políticas para forzar su carga.

La documentación no transfiere chats, memoria, cuotas, modelos contratados, conexiones a apps, autorizaciones, secretos o licencias. Los recursos externos y rutas absolutas de la máquina pueden no existir en otro entorno. Un cambio de cuenta no da a una sesión remota acceso automático a este disco local. La continuidad del conocimiento depende de abrir estos mismos archivos y conservar sus actualizaciones; no de una promesa de memoria automática entre Plus y Business.
