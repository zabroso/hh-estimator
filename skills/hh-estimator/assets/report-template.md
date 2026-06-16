# Estimación UCP — {PROJECT_NAME}

**Fecha:** {FECHA}
**Modo:** {greenfield | existing}
**Equipo:** {COMPOSICIÓN Y SENIORITY}
**Tarifa:** {TARIFA} {MONEDA}/h

---

## Resumen Ejecutivo

{1-2 párrafos describiendo el alcance estimado, el nivel de confianza general y los factores de riesgo principales}

---

## Phase 0 — Actores y Casos de Uso

### Actores (UAW)

| Actor | Descripción | Tipo | Peso | Precisión | Justificación |
|---|---|---|---|---|---|
| {nombre} | {qué hace} | Simple/Promedio/Complejo | {1/2/3} | baja/media/alta | {referencia al contexto} |

**UAW Total: {valor}**

### Casos de Uso (UUCW)

| Caso de Uso | Descripción | Transacciones | Clasificación | Peso | Precisión | Justificación |
|---|---|---|---|---|---|---|
| {nombre} | {qué resuelve} | {N} | Simple/Promedio/Complejo | {5/10/15} | baja/media/alta | {referencia} |

**UUCW Total: {valor}**
**UUCP = UAW + UUCW = {valor}**

---

## Phase 1 — Factores de Ajuste

### Supuestos Documentados

| # | Supuesto | Impacto si es incorrecto | Nivel |
|---|---|---|---|
| 1 | {descripción} | {efecto} | Alto/Medio/Bajo |

### Factores Técnicos (TCF)

| Factor | Descripción | Valor | Peso | V×P | Precisión | Justificación |
|---|---|---|---|---|---|---|
| T1 | Sistema distribuido | | 2 | | | |
| T2 | Rendimiento | | 2 | | | |
| T3 | Eficiencia usuario | | 1 | | | |
| T4 | Procesamiento complejo | | 1 | | | |
| T5 | Código reutilizable | | 1 | | | |
| T6 | Facilidad instalación | | 0.5 | | | |
| T7 | Facilidad de uso | | 0.5 | | | |
| T8 | Portabilidad | | 2 | | | |
| T9 | Facilidad de cambio | | 1 | | | |
| T10 | Concurrencia | | 1 | | | |
| T11 | Seguridad especial | | 1 | | | |
| T12 | Acceso a terceros | | 1 | | | |
| T13 | Facilidad entrenamiento | | 1 | | | |

**TF = {valor} | TCF = 0.6 + (0.01 × TF) = {valor}**

### Factores Ambientales (ECF)

| Factor | Descripción | Valor | Peso | V×P | Precisión | Justificación |
|---|---|---|---|---|---|---|
| F1 | Familiaridad proceso | | 1.5 | | | |
| F2 | Experiencia aplicación | | 0.5 | | | |
| F3 | Experiencia OO | | 1 | | | |
| F4 | Capacidad líder | | 0.5 | | | |
| F5 | Motivación equipo | | 1 | | | |
| F6 | Estabilidad requisitos | | 2 | | | |
| F7 | Personal part-time | | -1 | | | |
| F8 | Lenguaje difícil | | -1 | | | |

**EF = {valor} | ECF = 1.4 - (0.03 × EF) = {valor}**

---

## Phase 2 — Resultados UCP

### Métricas de cálculo

| Métrica | Valor |
|---|---|
| UUCP | {valor} |
| TCF | {valor} |
| ECF | {valor} |
| **UCP** | **{valor}** |
| Factor de productividad | {15/20/30} |
| **Esfuerzo total (horas)** | **{valor}** |
| N° de personas | {valor} |
| Horas/mes | 160 |
| **Duración estimada (meses)** | **{valor}** |

**Factor seleccionado: {valor}** — Condiciones: {descripción de condiciones cumplidas}

### Rango de Confianza

| Escenario | Multiplicador | Horas | Duración (meses) | Costo ({MONEDA}) |
|---|---|---|---|---|
| Optimista | × 0.85 | {valor} | {valor} | {valor} |
| **Base** | **× 1.00** | **{valor}** | **{valor}** | **{valor}** |
| Pesimista | × 1.25 | {valor} | {valor} | {valor} |

### Desglose de Costo

| Concepto | Horas | Costo ({MONEDA}) |
|---|---|---|
| Desarrollo | {valor} | {valor} |
| Testing | {valor} | {valor} |
| Infraestructura / DevOps | {valor} | {valor} |
| Gestión / Coordinación | {valor} | {valor} |
| **Total** | **{valor}** | **{valor}** |

---

## Riesgos y Recomendaciones

{Lista de riesgos identificados durante la estimación y recomendaciones para mitigarlos}

---

*Generado con UCP (Use Case Points) — Gustav Karner methodology*
