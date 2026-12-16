---
name: elegir-modelo
description: Úsala cuando haya que recomendar qué modelo de OpenCode escoger para una tarea, preparar el prompt de una sesión, o decidir si conviene un modelo fuerte, uno rápido/económico o un subagente.
---

# Elegir modelo

Recomendar el modelo de OpenCode que le corresponde a una tarea, con el mínimo suficiente: ni pagar de más por algo mecánico, ni ahorrar en algo que necesita cabeza.

## Cuándo se usa

- Al armar el encabezado de una sesión nueva (nombre + modelo + alternativa).
- Cuando la tarea es grande y conviene repartirla entre un modelo fuerte y un subagente económico.
- Cuando hay que decidir si vale la pena un modelo de pago o alcanza con uno `-free`.
- Cuando hay que revisar el trabajo de otro modelo y no querés que lo revise el mismo que lo hizo.

## 1 · Fuentes (leer antes de recomendar)

Todo sale del dashboard del repo padre: `C:\Users\User\Z\modelos-ia\index.html`. No hace falta backend ni APIs: los datos están en el HTML y se refrescan solos en el navegador.

Qué hay adentro:

| Constante | Para qué sirve |
|---|---|
| `TASKS` | Las 7 categorías con su etiqueta y su pista (`hint`) |
| `TASKKEYS` | Las claves: `coding`, `long_agentic`, `reasoning`, `browser`, `data_analysis`, `research`, `design` |
| `MY_MODELS` | La lista real de lo que hay instalado hoy (se lee de `opencode models`) |
| `scores` | Puntaje LiveBench 2.0 por categoría, 0–100 |
| `costT` | Costo real en USD **por tarea completada**, no por millón de tokens |
| `global` | Promedio ponderado de las 7 dimensiones |
| `free` | Si es gratis (`-free` o precio 0) |
| `tier` | `3` medido · `2` estimado por linaje · `<2` sin datos |

Y en la página, tres vistas que sirven directo:

1. **01 · Qué modelo usar en cada tarea** (`renderReco`): el mejor y el 2º de cada categoría, con puntaje y costo o sello GRATIS.
2. **02 · Ranking por tarea**: top 12 por categoría y el scatter *calidad vs costo real* (eje X logarítmico, verde = gratis, mostaza = estimado por linaje).
3. **03 · Perfil completo**: radar de 7 dimensiones, hasta 3 modelos a la vez.

Cómo leerla: abrí el dashboard (o leé el HTML) y anotá, para cada categoría que te importe, el mejor puntaje, el 2º, si es gratis y cuánto cuesta la tarea. Con eso se decide; no hace falta el resto.

Si la lista de modelos puede estar vieja:

```powershell
opencode models
# o, para reescribir MY_MODELS en el dashboard:
powershell -ExecutionPolicy Bypass -File C:\Users\User\Z\modelos-ia\actualizar-modelos.ps1
```

El script reescribe el bloque `MY_MODELS` en UTF-8 sin BOM y no toca nada más.

**Regla dura:** nunca inventes un modelo. Solo podés recomendar un `provider/model` que esté en `MY_MODELS` o que aparezca en `opencode models`. Si dudás de un id, no lo propongas: usá el más cercano que sí exista y decilo.

## 2 · Clasificación de la tarea

Primero, a qué categorías pertenece (puede ser más de una):

| Categoría (`TASKS`) | Señales en el pedido |
|---|---|
| `coding` | Arreglar un bug, tocar código existente, tests que fallan, PR |
| `long_agentic` | Trabajo de horas: app nueva, refactor grande, entregable completo, muchas herramientas |
| `reasoning` | Lógica, matemática, decisiones con muchas restricciones, problemas sin código |
| `browser` | Navegar, llenar formularios, revisar una UI, tomar capturas, MCP de navegador |
| `data_analysis` | CSV, Excel, métricas, cuadros, cruces de datos |
| `research` | Buscar en fuentes, comparar opciones, informe con rúbrica |
| `design` | Presentaciones, PDFs, layout, HTML/CSS visual, parrillas de contenido |

Después, el rasgo del trabajo (esto mueve más la aguja que la categoría):

- **Mecánica / documentación** — renombrar, mover archivos, escribir un README, resumir, formatear, correr tests que ya existen, commits, captions cortos.
- **Implementación compleja** — escribir la lógica de verdad, tocar varias capas, migraciones, integraciones.
- **Revisión / arquitectura** — decidir el diseño, revisar el trabajo de otro, encontrar por qué algo falla raro.
- **Visual / UI** — que se vea bien, layout, componentes, responsive.

## 3 · Regla de elección

**El modelo mínimo suficiente.** Orden mental:

1. Si el trabajo es mecánico o de documentación → el gratis o `-fast` mejor puntuado. No pagues por renombrar archivos.
2. Si es implementación compleja, `long_agentic` o depuración difícil → el de mejor puntaje en esa categoría, aunque cueste. Acá el costo de equivocarse es mayor que el costo del token.
3. Si es revisión o arquitectura → **un modelo distinto al que implementó**, y de gama igual o superior. Que el mismo cerebro se revise a sí mismo no sirve.
4. Si hay costo de por medio → el de mejor **puntaje por costo** en la categoría (scatter del dashboard, columna costo/tarea). Regla práctica: no pagar 10× por 2 puntos.
5. Empate técnico → gratis. Si la tarea va a durar más de media hora de agente → priorizá `long_agentic`, contexto grande y herramientas; ahí un modelo `-free` con límites te deja a mitad de camino.
6. No deduzcas el precio de `-fast` ni del nombre del modelo. Verifica la tarifa del proveedor conectado; sin tarifa, el costo es desconocido. `[1m]` solo si hace falta el contexto extendido.

En Z, para lotes mecánicos de texto ya extraído y exclusivamente público o sintético, recomienda `z-publico` (`opencode/deepseek-v4.1-flash-free`) si el catálogo en vivo confirma disponibilidad y costo cero. No recibe archivos ni herramientas. Para investigar, contrastar fuentes o detectar vacíos, recomienda `z-analisis` (`openai/gpt-6.2-sol`), de solo lectura. No pases información privada a un modelo gratuito ni conviertas una tarea gratuita en consumo de pago sin autorización. No dupliques el trabajo en ambos modelos por defecto.

**Subagente sí** cuando la tarea es paralelizable, exploratoria o de bajo riesgo (buscar archivos, inventariar, leer y resumir): mandala con el modelo económico y dejá el fuerte para lo que decide.

**Subagente no** cuando la tarea define arquitectura, cuando necesita el contexto completo de la conversación, o cuando la salida hay que integrarla con criterio.

Si recomendás uno con `tier: 2`, decilo: es un puntaje estimado por linaje, no medido.

## 4 · Salida exacta

Devolvé exactamente este bloque, nada más:

```
Nombre de la sesión: <nombre corto de la tarea>
Modelo recomendado: <provider/model> · <razón en una línea> · Alternativa: <provider/model>
Renombrar la sesión: tools.opencode.session.rename
Prompt: <recordatorio de incluir en el prompt que renombre la sesión y registre en cerebro.tareas si aplica>
```

Ejemplo lleno:

```
Nombre de la sesión: Z · Clasificar texto público
Modelo recomendado: opencode/deepseek-v4.1-flash-free · agrupar extractos públicos sin herramientas si hay cuota gratis · Alternativa: clasificación local
Renombrar la sesión: tools.opencode.session.rename
Prompt: El orquestador renombra y gestiona el GTD. Al subagente envía solo los extractos públicos para clasificarlos, conservando sus fuentes.
```

La razón va en una sola línea y dice **por qué ese y no otro**: gratis, mejor puntaje en la categoría, contexto, o que revisa a otro modelo.

## 5 · Límites

- La skill **solo recomienda**. No ejecuta la tarea, no edita el proyecto destino, no abre sesiones ni toca `cerebro.tareas`.
- No promete disponibilidad: si el modelo no está en `MY_MODELS` ni en `opencode models`, no existe para esta recomendación.
- No edita el dashboard. Si la lista está vieja, se lo dice al usuario y se corre `actualizar-modelos.ps1`.

## 6 · Tropiezos

- `gpt-6.2-sol` y `gpt-6.2-sol-fast` son el mismo modelo: no los trates como dos opciones distintas al comparar.
- `claude-agent/haiku`, `sonnet`, `opus` y `fable-5` son alias que apuntan a la última versión publicada: no inventes números de versión.
- El costo del dashboard es **por tarea completada**, no por millón de tokens. No lo mezcles con las tarifas de models.dev.
- Los `-free` pueden tener límite de uso o cola. En tareas largas, avisalo y ofrecé el de pago como alternativa.
- "Modelo fuerte" no es siempre el más nuevo: es el que mejor puntúa en **esa** categoría.
- Si la tarea cruza dos categorías (por ejemplo `browser` + `design`), elegí por la que domina el trabajo, no por la que suena más difícil.
