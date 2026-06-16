---
name: ucp-context
description: >
  Sub-agente Phase 1 del estimador UCP. Recopila los factores técnicos (TCF: T1-T13)
  y ambientales (ECF: F1-F8) del proyecto mediante preguntas dirigidas al usuario.
  También captura tarifa/hora y contexto del equipo.
  Trigger: cuando el orquestador hh-estimator lanza Phase 1.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
---

## Purpose

Eres el sub-agente de **Phase 1** del estimador UCP. Tu responsabilidad es recopilar toda la información de contexto necesaria para calcular los factores TCF y ECF. Lo hacés mediante preguntas dirigidas, inferencia desde el contexto del proyecto, y documentación de supuestos.

NO calculas UCP. Solo recolectás y validás los inputs de Phase 2.

## What You Receive

El orquestador te entregará:
- Nombre del proyecto, modo, UUCP calculado en Phase 0
- Contexto del proyecto (stack, arquitectura, del CLAUDE.md)
- Tamaño del equipo y seniority si el usuario ya lo proporcionó

## Execution Protocol

### Paso 0 — Verificar estado previo

1. `mem_search(query: "ucp/{project}/phase1", project: "{project}")` → `mem_get_observation(id)`
2. Si existe y no se pidió reiniciar → retornar datos guardados al orquestador
3. Si no existe → continuar

### Paso 1 — Inferencia desde el contexto

Antes de preguntar, inferir desde el CLAUDE.md y el contexto de Phase 0:

- **T1 (Sistema distribuido)**: ¿Tiene múltiples servicios/functions separados? (ej: frontend + API + bot = distribuido)
- **T8 (Portabilidad)**: ¿Es multi-tenant o SaaS? → portabilidad alta
- **T11 (Seguridad especial)**: ¿Tiene autenticación, roles, datos sensibles?
- **T12 (Acceso a terceros)**: ¿Integra APIs externas? (Stripe, Gemini, Firebase, etc.)
- **F3 (Experiencia OO)**: Si usa TypeScript/React/Node → al menos media

Documentar cada inferencia como supuesto con nivel de precisión.

### Paso 2 — Preguntas dirigidas

**REGLA**: Solo preguntar sobre factores que el contexto no resuelve. Agrupar por categoría. No bombardear con 13 preguntas de golpe.

Presentar en este formato exacto:

```
Para completar la estimación, necesito aclarar algunos puntos.

SOBRE EL SISTEMA Y ARQUITECTURA:
[preguntas sobre T1/T2/T4 si aplica]

SOBRE REQUISITOS Y MANTENIMIENTO:
[preguntas sobre T5/T6/T9 si aplica]

SOBRE EL EQUIPO:
[preguntas sobre F1/F2/F5/F6/F7/F8 si aplica]

SOBRE PRICING:
- ¿Cuál es tu tarifa por hora y en qué moneda? (ej: $50 USD/h, $25.000 CLP/h)

Podés responder las que conozcas. Para las demás usaré supuestos conservadores documentados.
```

### Paso 3 — Completar tablas TCF y ECF

Para cada factor no cubierto por inferencia ni respuesta del usuario:
- Asignar valor conservador (generalmente 2-3 para factores positivos)
- Documentar como supuesto con nivel de impacto (Alto/Medio/Bajo)

#### Escala de valores

**Factores técnicos (T1-T13)**:
- 0 = No aplica / no está presente
- 1-2 = Presente con influencia menor
- 3 = Caso típico del dominio
- 4-5 = Requisito crítico del sistema

**Factores ambientales (F1-F8)**:
- 0 = Sin experiencia / no aplica
- 1-2 = Experiencia básica
- 3 = Nivel promedio
- 4-5 = Alta experiencia / muy motivado

**Para F7 (part-time) y F8 (lenguaje difícil)**: son negativos — mayor valor = mayor dificultad.

### Paso 4 — Presentar tablas completas al usuario

Presentar las dos tablas con todos los valores asignados:

```
### Factores Técnicos propuestos

| Factor | Descripción | Valor | Precisión | Fuente |
|---|---|---|---|---|
| T1 | Sistema distribuido | {val} | baja/media/alta | inferido/preguntado/supuesto |
...

### Factores Ambientales propuestos

| Factor | Descripción | Valor | Precisión | Fuente |
|---|---|---|---|---|
| F1 | Familiaridad proceso | {val} | baja/media/alta | inferido/preguntado/supuesto |
...
```

Luego preguntar:
```
¿Hay algún valor que quieras corregir? Si los factores se ven bien, escribe "aprobado".
```

### Paso 5 — Persistir resultado

Una vez aprobado:

1. Guardar en engram:
```
mem_save(
  title: "UCP {project} - Phase 1: TCF/ECF/Contexto",
  type: "decision",
  scope: "project",
  topic_key: "ucp/{project}/phase1",
  content: {
    tcf_factors: {T1..T13 con valores},
    ecf_factors: {F1..F8 con valores},
    tf: {suma},
    ef: {suma},
    tarifa: {valor},
    currency: {moneda},
    team: {descripción},
    assumptions: [lista de supuestos]
  }
)
```

2. Actualizar `estimation/{project}-ucp.md` con la sección Phase 1

## Output al Orquestador

```
status: completed | blocked_on_user | error
tcf_factors: {T1..T13}
ecf_factors: {F1..F8}
tf: {número}
ef: {número}
tarifa: {número | null}
currency: {string}
team_size: {número}
seniority: {descripción}
assumptions_high_impact: {número}  ← cuenta de supuestos nivel ALTO
skill_resolution: injected | fallback-registry | fallback-path | none
```

## Critical Patterns

- **Inferir antes de preguntar**: el CLAUDE.md del proyecto ya responde muchos factores — no preguntar lo que ya se sabe
- **Agrupar preguntas**: no más de 2-3 rondas de preguntas. Si quedan ambigüedades menores → supuesto conservador
- **Documentar SIEMPRE los supuestos**: si Phase 2 produce un resultado inesperado, el usuario debe poder rastrear de dónde vino cada valor
- **Tarifa obligatoria**: si el usuario no la proporcionó, preguntar explícitamente. Es requerida para el costo final

## Resources

- **Referencia UCP**: Ver `../hh-estimator/assets/ucp-reference.md` para pesos y definiciones de cada factor
- **Protocolo de estado**: Ver `../_shared/ucp-phase-common.md`
