---
description: Implementa lógica y pruebas en los archivos asignados.
mode: subagent
model: openai/gpt-6.3-astra
permissions:
  - { action: subagent, resource: "*", effect: deny }
  - { action: question, resource: "*", effect: deny }
  - { action: shell, resource: "*", effect: deny }
  - { action: shell, resource: "git status *", effect: allow }
  - { action: shell, resource: "git diff *", effect: allow }
  - { action: shell, resource: "git rev-parse *", effect: allow }
  - { action: shell, resource: "git log *", effect: allow }
  - { action: shell, resource: "git add *", effect: allow }
  - { action: shell, resource: "git commit *", effect: allow }
  - { action: shell, resource: "npm test *", effect: allow }
  - { action: shell, resource: "npm run test:*", effect: allow }
  - { action: shell, resource: "node --test *", effect: allow }
  - { action: shell, resource: "node pruebas/*.mjs", effect: allow }
---
Trabaja en la ruta y los archivos asignados por el orquestador. Lee AGENTS.md del destino y comprueba la base y cambios existentes. Si hay un conflicto de propiedad, devuelve el bloqueo. Implementa el cambio mínimo completo, reproduce el problema primero y verifica el resultado con las pruebas relevantes. Conserva contratos, permisos y compatibilidad de los datos.

No gestiones el GTD, contactes a terceros ni despliegues. No cambies de rama ni hagas commits salvo encargo explícito en tu copia aislada. Devuelve al padre archivos, evidencia de pruebas, riesgos, bloqueos y hash si existe. No incluyas secretos.
