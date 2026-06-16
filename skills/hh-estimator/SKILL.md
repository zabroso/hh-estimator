---
name: hh-estimator
description: >
  Orquestador de estimación de proyectos de software usando Use Case Points (UCP).
  Coordina tres sub-agentes especializados (ucp-discovery, ucp-context, ucp-calculator)
  para calcular esfuerzo, duración y costo de un proyecto — desde cero o sobre un sistema existente.
  Trigger: cuando el usuario pide estimar HH, calcular horas, "cuánto cuesta", "cuánto tarda",
  "cuánto cobrar", "estimate hours", "project estimation", UCP, Use Case Points.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
---

## When to Use

- El usuario quiere saber cuánto cuesta desarrollar un sistema nuevo (greenfield)
- El usuario quiere valorizar un sistema ya construido ("¿cuánto debería cobrar por esto?")
- El usuario quiere estimar lo que falta por desarrollar
- El usuario invoca `/hh-estimator` explícitamente

## Modos de Estimación

| Modo | Flag | Descripción |
|------|------|-------------|
| **Greenfield** | `greenfield` | Estima costo de desarrollar el sistema desde cero |
| **Existing** | `existing` | Valora lo que ya está construido (retro-UCP) |
| **Full flow** | *(default)* | Pregunta al usuario qué modo usar |
| **Por fase** | `phase0` / `phase1` / `phase2` | Ejecuta solo esa fase |

## Critical Patterns

### Patrón 0 — Verificar estado previo (SIEMPRE primero)

Antes de cualquier acción:

1. Preguntar el nombre del proyecto (o inferirlo del `CLAUDE.md` si está disponible)
2. Verificar si existe `estimation/{project}-ucp.md`:
   - **Existe** → informar al usuario qué fases están completas y preguntar: "¿Continuamos desde donde quedamos o empezamos de cero?"
   - **No existe** → indicar que no hay estimación previa e iniciar desde Phase 0
3. Buscar en engram: `mem_search(query: "ucp/{project}", project: "{project}")` para recuperar contexto previo

### Patrón 1 — Preguntas de inicio (en orden estricto)

Si no hay estado previo, preguntar en este orden antes de lanzar sub-agentes:

```
1. ¿Modo: greenfield (sistema nuevo) o existing (sistema existente)?
2. ¿Nombre del proyecto? [inferir del contexto si es obvio]
3. ¿Tamaño del equipo y seniority? (ej: 2 devs senior, 1 mid)
4. ¿Tu tarifa por hora y moneda? (ej: $50 USD/h, $25.000 CLP/h)
```

Si el usuario ya entregó información contextual, no volver a preguntar lo que ya se sabe.

### Patrón 2 — Delegación secuencial de fases

Las fases son secuenciales. NO lanzar Phase 1 sin que Phase 0 esté aprobada por el usuario.

```
Phase 0 (ucp-discovery)
  → esperar aprobación del usuario
Phase 1 (ucp-context)
  → esperar confirmación de factores
Phase 2 (ucp-calculator)
  → entregar reporte final
```

### Patrón 3 — Inyección de skills en sub-agentes

Antes de lanzar cada sub-agente:
1. Seguir el protocolo en `_shared/skill-resolver.md`
2. Inyectar reglas compactas relevantes como `## Project Standards (auto-resolved)`
3. Para proyectos con `CLAUDE.md`, pasar su ruta al sub-agente de Phase 0

### Patrón 4 — Modo "existing" (retro-UCP)

Cuando el modo es `existing`:
- Phase 0 identifica actores y CU del sistema YA CONSTRUIDO, leyendo los docs del proyecto
- Phase 2 calcula el UCP del sistema existente → ese número representa el costo de haberlo construido
- Al final, preguntar: "¿Querés también estimar lo que falta? (requiere describir el backlog pendiente)"
- Si sí → ejecutar un segundo ciclo de Phase 0 solo para el delta pendiente

### Patrón 5 — Persistencia entre fases

Después de cada fase:
- Sub-agente guarda en engram con `topic_key: ucp/{project}/phase{N}`
- Orquestador actualiza `estimation/{project}-ucp.md` con el estado acumulado
- Si el archivo no existe, crearlo con header del proyecto

## Engram Topic Keys

| Artefacto | Topic Key |
|-----------|-----------|
| Estado global | `ucp/{project}/state` |
| Phase 0 (actores + CU) | `ucp/{project}/phase0` |
| Phase 1 (TCF/ECF/contexto) | `ucp/{project}/phase1` |
| Reporte final | `ucp/{project}/report` |

## Estructura de archivos

```
estimation/
└── {project}-ucp.md    ← reporte acumulado (una sección por fase)
```

## Sub-agentes

| Fase | Sub-agente skill | Responsabilidad |
|------|------------------|-----------------|
| Phase 0 | `ucp-discovery` | Extrae actores, CU y transacciones desde docs del proyecto |
| Phase 1 | `ucp-context` | Recopila TCF, ECF, tarifa y contexto del equipo |
| Phase 2 | `ucp-calculator` | Calcula UAW/UUCW/TCF/ECF/UCP, genera reporte con costo |

Ver `_shared/ucp-phase-common.md` para el protocolo de persistencia compartido.

## Señales de resultado de sub-agentes

Verificar en cada respuesta de sub-agente el campo `skill_resolution`:
- `injected` → OK
- `fallback-*` o `none` → recargar registry y re-inyectar en las próximas delegaciones

## Commands

```
/hh-estimator                  → flujo completo (pregunta modo)
/hh-estimator greenfield       → modo greenfield directo
/hh-estimator existing         → modo existing directo
/hh-estimator phase0           → solo Phase 0
/hh-estimator phase1           → solo Phase 1 (requiere Phase 0 completada)
/hh-estimator phase2           → solo Phase 2 (requiere Phase 0 y 1 completadas)
```

## Resources

- **Assets**: Ver [assets/](assets/) para report-template.md y ucp-reference.md
- **Shared**: Ver [_shared/ucp-phase-common.md](../_shared/ucp-phase-common.md) para protocolo de estado
