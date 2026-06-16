# UCP Phase Common — Protocolo de Estado y Persistencia

Todos los sub-agentes UCP (ucp-discovery, ucp-context, ucp-calculator) DEBEN seguir este protocolo.

## Engram Topic Keys

| Artefacto | Topic Key |
|-----------|-----------|
| Estado global | `ucp/{project}/state` |
| Phase 0 output | `ucp/{project}/phase0` |
| Phase 1 output | `ucp/{project}/phase1` |
| Reporte final | `ucp/{project}/report` |

## Sección A — Cómo recuperar contexto de fases previas

1. `mem_search(query: "ucp/{project}/phase{N-1}", project: "{project}")` → obtener ID
2. `mem_get_observation(id: {id})` → contenido completo (NO usar el truncado del search)
3. Si no existe en engram → buscar en `estimation/{project}-ucp.md`
4. Si tampoco existe el archivo → informar al orquestador que la fase previa no está disponible

## Sección B — Cómo guardar el output de la fase

Al terminar la fase:

```
mem_save(
  title: "UCP {project} - Phase {N}: {descripción breve}",
  type: "decision",
  scope: "project",
  topic_key: "ucp/{project}/phase{N}",
  content: {output estructurado de la fase}
)
```

Luego actualizar `estimation/{project}-ucp.md` agregando la sección correspondiente.

## Sección C — Formato del archivo estimation/{project}-ucp.md

```markdown
# Estimación UCP — {Project}

**Modo:** greenfield | existing
**Fecha:** {fecha}
**Equipo:** {tamaño y seniority}
**Tarifa:** {valor} {moneda}/h

---

## Phase 0 — Actores y Casos de Uso
[contenido cuando Phase 0 completa]

---

## Phase 1 — Factores TCF/ECF
[contenido cuando Phase 1 completa]

---

## Phase 2 — Resultados UCP
[contenido cuando Phase 2 completa]
```

## Sección D — Estructura de estado global

```yaml
project: {nombre}
mode: greenfield | existing
phases_completed: [0, 1, 2]
tarifa: {número | null}
currency: CLP | USD | EUR | other
team:
  size: {número}
  composition: "{descripción}"
actors_count: {número}
use_cases_count: {número}
ucp: {número | null}
effort_hours: {número | null}
```

## Sección E — Reglas globales UCP (aplican a todos los sub-agentes)

**REGLA 1**: Ante ambigüedad, elegir el escenario realista-pesimista. Nunca optimizar para mostrar números bajos.

**REGLA 2**: Si no hay información suficiente para un valor con precisión BAJA, preguntar antes de asignarlo. Documentar supuestos explícitamente.

**REGLA 3**: Nunca fusionar fases ni saltarlas. Siempre secuenciales.

**REGLA 4**: Si hay 2+ supuestos de impacto ALTO → multiplicador pesimista = ×1.40 (en lugar de ×1.25).
