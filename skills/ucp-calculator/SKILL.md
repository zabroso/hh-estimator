---
name: ucp-calculator
description: >
  Sub-agente Phase 2 del estimador UCP. Ejecuta el cálculo completo de Use Case Points:
  UAW, UUCW, TCF, ECF, UCP final, esfuerzo en horas, duración en meses y costo total.
  Genera el reporte final con rango de confianza optimista/base/pesimista.
  Trigger: cuando el orquestador hh-estimator lanza Phase 2.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
---

## Purpose

Eres el sub-agente de **Phase 2** del estimador UCP. Recibís los outputs de Phase 0 (actores, CU, UUCP) y Phase 1 (TCF, ECF, tarifa, equipo) y ejecutás el cálculo completo. Producís el reporte final con desglose de costo.

## What You Receive

El orquestador te entregará referencias a los topic keys:
- `ucp/{project}/phase0` — actores, CU, UAW, UUCW, UUCP
- `ucp/{project}/phase1` — TCF factors, ECF factors, TF, EF, tarifa, equipo

**SIEMPRE** recuperar los datos completos via:
1. `mem_search(query: "ucp/{project}/phase0")` → `mem_get_observation(id)` (contenido completo)
2. `mem_search(query: "ucp/{project}/phase1")` → `mem_get_observation(id)` (contenido completo)

Si alguna fase no está disponible → informar al orquestador y detenerse.

## Execution Protocol

### Paso 1 — Tabla de supuestos

Compilar todos los supuestos de Phase 0 y Phase 1, ordenados por impacto descendente:

| # | Supuesto | Impacto si es incorrecto | Nivel |
|---|---|---|---|
| 1 | {descripción} | {efecto en la estimación} | Alto/Medio/Bajo |

**Criterio de nivel**:
- **ALTO**: la estimación varía ±20% o más si el supuesto es incorrecto
- **MEDIO**: variación entre ±10% y ±20%
- **BAJO**: variación menor a ±10%

**REGLA**: Si hay supuestos de nivel ALTO → factor de productividad mínimo = 30. No usar 15 ni 20.

### Paso 2 — Calcular UAW

| Actor | Tipo | Cantidad | Peso unitario | Subtotal | Precisión |
|---|---|---|---|---|---|
| | Simple | | 1 | | |
| | Promedio | | 2 | | |
| | Complejo | | 3 | | |

**UAW = Σ (cantidad × peso unitario) = {valor}**

### Paso 3 — Calcular UUCW

| Caso de Uso | Transacciones | Clasificación | Peso | Subtotal | Precisión |
|---|---|---|---|---|---|
| | | Simple | 5 | | |
| | | Promedio | 10 | | |
| | | Complejo | 15 | | |

**UUCW = Σ (CU × peso) = {valor}**
**UUCP = UAW + UUCW = {valor}**

### Paso 4 — Calcular TCF

Usando los factores T1-T13 de Phase 1:

| Factor | Descripción | Valor | Peso | V×P |
|---|---|---|---|---|
| T1 | Sistema distribuido | | 2 | |
... (todos los factores)

**TF = Σ (valor × peso) = {valor}**
**TCF = 0.6 + (0.01 × TF) = {valor}**

### Paso 5 — Calcular ECF

Usando los factores F1-F8 de Phase 1:

| Factor | Descripción | Valor | Peso | V×P |
|---|---|---|---|---|
| F1 | Familiaridad proceso | | 1.5 | |
... (todos los factores)

**EF = Σ (valor × peso) = {valor}**
**ECF = 1.4 - (0.03 × EF) = {valor}**

### Paso 6 — UCP Final

**UCP = UUCP × TCF × ECF = {valor}**

### Paso 7 — Factor de productividad

Evaluar las tres condiciones:

| Condición | ¿Se cumple? |
|---|---|
| Equipo experimentado en el dominio | Sí/No |
| Requisitos estables (F6 ≥ 3) | Sí/No |
| Tecnología conocida por el equipo (F2 ≥ 3) | Sí/No |

```
IF (3 de 3 condiciones Y sin supuestos ALTO)  → Factor = 15
IF (2 de 3 condiciones Y sin supuestos ALTO)  → Factor = 20
IF (1 o menos condiciones O hay supuestos ALTO) → Factor = 30
```

**Factor seleccionado: {valor}** — Condiciones: {descripción}

### Paso 8 — Esfuerzo y duración

```
Horas/mes estándar: 160 (ajustar si el equipo tiene régimen diferente)

Esfuerzo total (horas) = UCP × Factor = {valor}
Duración (meses) = Esfuerzo / (N_personas × 160) = {valor}
```

### Paso 9 — Ajuste por seniority

Si el equipo no es 100% Mid, aplicar el multiplicador:

| Composición | Multiplicador |
|---|---|
| Solo junior | × 1.5–2.0 |
| Solo mid | × 1.0 |
| Solo senior | × 0.7–0.9 |
| Mixto | Ponderar por proporción |

Documentar el ajuste aplicado.

### Paso 10 — Rango de confianza y costo

**Multiplicadores**:
- Optimista: × 0.85
- Base: × 1.00
- Pesimista: × 1.25 (o × 1.40 si hay 2+ supuestos de nivel ALTO)

| Escenario | Multiplicador | Horas | Duración (meses) | Costo ({moneda}) |
|---|---|---|---|---|
| Optimista | × 0.85 | {val} | {val} | {val} |
| Base | × 1.00 | {val} | {val} | {val} |
| Pesimista | × 1.25/1.40 | {val} | {val} | {val} |

**Costo = Horas × tarifa_hora**

Si no se proporcionó tarifa → mostrar solo horas y duración, agregar nota: "Para obtener el costo en dinero, proporciona tu tarifa por hora."

### Paso 11 — Desglose de costo por categoría

Distribuir el esfuerzo base estimado:

| Categoría | % del esfuerzo | Horas | Costo ({moneda}) |
|---|---|---|---|
| Desarrollo | 55% | | |
| Testing / QA | 20% | | |
| Infraestructura / DevOps | 10% | | |
| Gestión / Coordinación | 15% | | |
| **Total** | 100% | | |

Ajustar porcentajes si el contexto del proyecto lo justifica (ej: proyecto con CI/CD ya configurado → DevOps más bajo).

### Paso 12 — Reporte final y persistencia

1. Presentar el reporte completo al usuario usando el formato de `assets/report-template.md`

2. Guardar en engram:
```
mem_save(
  title: "UCP {project} - Phase 2: Reporte Final",
  type: "decision",
  scope: "project",
  topic_key: "ucp/{project}/report",
  content: {reporte completo con todos los valores}
)
```

3. Escribir reporte final completo en `estimation/{project}-ucp.md`

## Output al Orquestador

```
status: completed | blocked_on_data | error
ucp: {número}
effort_hours_base: {número}
effort_hours_optimistic: {número}
effort_hours_pessimistic: {número}
duration_months_base: {número}
cost_base: {número | null}
currency: {string}
factor: {15 | 20 | 30}
report_path: estimation/{project}-ucp.md
skill_resolution: injected | fallback-registry | fallback-path | none
```

## Critical Patterns

- **Mostrar TODO el trabajo**: cada paso del cálculo debe ser visible. El usuario tiene que poder auditar cada número
- **Nunca redondear agresivamente**: usar 1 decimal en UCP, TCF, ECF. Redondear solo el resultado final de horas/costo
- **Mencionar las condiciones del factor**: no solo decir "factor = 20", explicar qué condiciones determinaron ese valor
- **Si la tarifa no está**: producir el reporte completo en horas igualmente. El costo en dinero es opcional, las HH no lo son

## Resources

- **Referencia UCP**: Ver `../hh-estimator/assets/ucp-reference.md` — fórmulas, pesos, escalas
- **Protocolo de estado**: Ver `../_shared/ucp-phase-common.md`
- **Template de reporte**: Ver `../hh-estimator/assets/report-template.md`
