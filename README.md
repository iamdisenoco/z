# Z

Caja de herramientas del estudio: **material de referencia** y **dashboards** en un solo lugar.

> Sitio público: https://iamdisenoco.github.io/z/
> Local: `C:\Users\User\Z\index.html`

## Estructura

```
/
├── index.html              home: material de referencia + dashboards
├── assets/
│   └── archivos/           PDFs, imágenes y documentos propios
├── data/
│   └── referencias.js      catálogo del material (se edita sin tocar el diseño)
├── modelos-ia/
│   ├── index.html          comparador de modelos de IA de OpenCode
│   └── actualizar-modelos.ps1
├── pizarra/
│   └── index.html          acceso a la pizarra Excalidraw local del agente
├── .opencode/
│   ├── agents/              orquestador y ocho especialistas
│   ├── opencode.json        agente inicial de Z
│   ├── sincronizar.ps1      comparte los perfiles con otros repositorios
│   └── skills/elegir-modelo/SKILL.md   skill: qué modelo usar en cada tarea
└── README.md
```

## Secciones

### 01 · Material de referencia

Catálogo de tarjetas filtrable por tipo y texto. Cada ítem vive en `data/referencias.js`:

```js
{
  titulo: "Nombre",
  desc:   "Para qué sirve",
  tipo:   "doc",            // doc | video | tool | template
  icono:  "📘",
  url:    "https://…",
  tags:   ["tema"]
}
```

Los archivos propios van en `assets/archivos/` y se enlazan con una ruta relativa.

### 02 · Dashboards

| Página | Qué hace | Fuentes en vivo |
|---|---|---|
| [Modelos de IA](modelos-ia/index.html) | Qué modelo usar para cada tarea: puntajes, costo real por tarea y radar de 7 dimensiones | [LiveBench 2.0](https://livebench.ai), [models.dev](https://models.dev) |

### 03 · Pizarra

Acceso a la pizarra Excalidraw que corre en la máquina, en `http://127.0.0.1:47430`. El agente dibuja con el MCP `whiteboard` y el usuario puede dibujar encima. La página solo guarda el enlace en `localStorage`: el tablero no se publica y no hay backend en el sitio.

### 04 · Skills

| Skill | Qué hace | Ruta |
|---|---|---|
| `elegir-modelo` | Recomienda qué modelo de OpenCode usar en cada tarea (mínimo suficiente, gratis vs fuerte vs subagente) leyendo el dashboard de modelos | [`.opencode/skills/elegir-modelo/SKILL.md`](.opencode/skills/elegir-modelo/SKILL.md) |

### 05 · Una sola conversación en OpenCode

Abre Z y escribe el objetivo, por ejemplo: «En Making, revisa el cambio de Bandeja y prueba el menú móvil. Dime si hay bloqueos». El [orquestador](.opencode/agents/orquestador.md) organiza los frentes independientes, recibe los informes de sus hijos y responde en el mismo hilo. Puedes preguntar «¿cómo va?» o ajustar el alcance ahí. Las sesiones independientes abiertas anteriormente no se convierten en hijas.

| Perfil | Trabajo | Modelo configurado |
|---|---|---|
| `orquestador` | Coordinar y consolidar resultados y GTD | GPT-6.3 Astra |
| `z-publico` | Ordenar texto público o sintético suministrado, sin herramientas | DeepSeek V4.1 Flash Free |
| `z-analisis` | Investigar y contrastar fuentes, sin escribir | GPT-6.2 Sol |
| `z-desarrollo`, `z-integracion` | Implementar y unir cambios en una copia aislada | GPT-6.3 Astra |
| `z-diseno` | Interfaz y accesibilidad | Sonnet |
| `z-revision` | Revisión independiente de solo lectura | Opus |
| `z-qa`, `z-seguimiento` | Pruebas locales y conciliación de evidencias | GPT-6.1 Terra Fast |

En OpenCode V2 las sesiones nuevas de Z usan `orquestador` por defecto. Una sesión existente conserva su agente y modelo; se puede elegir `orquestador` en el mismo hilo. Los hijos usan los modelos de sus perfiles. El registro en GTD depende de las skills y el acceso del equipo local.

Se elige un rol por necesidad, sin pasar cada tarea por todos los modelos. La oferta gratuita de DeepSeek es temporal; se comprueba antes de delegar. El perfil no recibe datos privados. Sol no se presume gratuito: la tarifa o cuota depende del proveedor conectado. No se configura recarga ni sustitución de pago automática.

**Para compartir con otros repositorios en Windows**, desde la raíz de Z:

```powershell
powershell -NoProfile -File .\.opencode\sincronizar.ps1
opencode debug agents
```

El script copia solo estos perfiles y `elegir-modelo` al directorio de usuario de OpenCode. Conserva el agente inicial de cada otro proyecto. Repetir tras editar los originales. `-WhatIf` anticipa las operaciones y `-Retirar` quita solo las copias gestionadas. Ante cambios locales divergentes se detiene. Si la interfaz aún muestra el catálogo anterior, usa `/reload`.

## Diseño

Base limpia y espaciosa (Apple/Notion) con un retro contenido: papel crema, tinta cálida, acentos tomate/mostaza/oliva atenuados, serif editorial en títulos, bordes finos, sombras suaves y textura de papel apenas perceptible. Sin frameworks ni build: HTML, CSS y JS planos.

## Publicación

El sitio se sirve con **GitHub Pages** desde la rama `main`. Para actualizar:

```powershell
cd C:\Users\User\Z
git add -A
git commit -m "…"
git push
```

GitHub Pages reconstruye solo en menos de un minuto.

## Notas

- Los datos de los dashboards se consultan desde el navegador contra APIs públicas con CORS abierto: no hay backend.
- La lista de "Mis modelos" sale de `opencode models`; se refresca con `modelos-ia/actualizar-modelos.ps1`.
- Todo es relativo: la carpeta funciona igual desde el disco o desde la web.
