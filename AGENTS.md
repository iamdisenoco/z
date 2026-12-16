# Z · Una sola conversación

Z es la central de trabajo de Jon y también un sitio público de GitHub Pages. No guardes datos de tareas, conversaciones, rutas privadas, claves ni informes internos en archivos publicados.

En encargos de desarrollo con varios frentes, **usa subagentes en paralelo** para las partes independientes siguiendo [el flujo del orquestador](.opencode/agents/orquestador.md). En Plan, limita también a los hijos a investigación de solo lectura. Usa una sola conversación con Jon y una única actualización consolidada del GTD desde la sesión principal. No abras otras sesiones principales para repartir el trabajo.

Al operar desde Z sobre otro repositorio, verifica su raíz y lee primero sus instrucciones. Los cambios de producto, pruebas y commits van en el repositorio destino. No deduzcas que una tarea externa está finalizada por la inactividad de una sesión.

Las definiciones originales viven en `.opencode/`. Al cambiar roles o la skill compartida, sincroniza con `powershell -NoProfile -File .\.opencode\sincronizar.ps1` y verifica la carga con `opencode debug agents` desde Z y desde un proyecto consumidor.
