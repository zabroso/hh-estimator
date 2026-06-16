# hh-estimator

Skills de Claude Code para estimar proyectos de software usando **Use Case Points (UCP)** — metodología de Gustav Karner.

Calcula esfuerzo en horas, duración en meses y costo total. Funciona tanto para sistemas nuevos (greenfield) como para valorizar sistemas ya construidos (existing).

---

## Cómo funciona

El estimador coordina tres sub-agentes especializados en secuencia:

```
Phase 0 — ucp-discovery   → extrae actores y casos de uso desde docs del proyecto
Phase 1 — ucp-context     → recopila factores técnicos (TCF) y ambientales (ECF)
Phase 2 — ucp-calculator  → calcula UCP, esfuerzo, duración y costo con rango de confianza
```

Cada fase requiere validación del usuario antes de avanzar. El resultado se guarda en `estimation/{proyecto}-ucp.md`.

---

## Requisitos

- [Claude Code](https://claude.ai/code) (CLI o extensión de IDE)
- Plugin **Engram** — para persistencia entre fases y sesiones  
  Las fases guardan estado en Engram; sin él, deberás reintroducir datos entre sesiones

---

## Instalación

```bash
git clone https://github.com/tu-usuario/hh-estimator.git
cd hh-estimator
chmod +x install.sh
./install.sh
```

El script copia los skills a `~/.claude/skills/` y muestra qué instaló.

### Instalación manual

Si preferís copiar manualmente:

```bash
cp -r skills/hh-estimator   ~/.claude/skills/
cp -r skills/ucp-discovery  ~/.claude/skills/
cp -r skills/ucp-context    ~/.claude/skills/
cp -r skills/ucp-calculator ~/.claude/skills/
cp -r skills/_shared        ~/.claude/skills/
```

---

## Uso

Dentro de Claude Code, en cualquier proyecto:

```
/hh-estimator                 — flujo completo (pregunta el modo)
/hh-estimator greenfield      — estimar sistema nuevo desde descripción
/hh-estimator existing        — valorizar sistema ya construido
/hh-estimator phase0          — solo Phase 0 (actores y casos de uso)
/hh-estimator phase1          — solo Phase 1 (requiere Phase 0 completada)
/hh-estimator phase2          — solo Phase 2 (requiere Phase 0 y Phase 1)
```

Si el proyecto tiene un `CLAUDE.md`, Phase 0 lo lee automáticamente para inferir actores y casos de uso sin preguntar.

---

## Estructura del repo

```
hh-estimator/
├── install.sh
├── skills/
│   ├── hh-estimator/          ← orquestador principal
│   │   ├── SKILL.md
│   │   └── assets/
│   │       ├── ucp-reference.md    ← tablas de pesos y fórmulas UCP
│   │       └── report-template.md  ← template del reporte final
│   ├── ucp-discovery/         ← Phase 0: extracción de actores y CU
│   │   └── SKILL.md
│   ├── ucp-context/           ← Phase 1: factores TCF/ECF
│   │   └── SKILL.md
│   ├── ucp-calculator/        ← Phase 2: cálculo y reporte
│   │   └── SKILL.md
│   └── _shared/
│       └── ucp-phase-common.md    ← protocolo de estado compartido
└── examples/
    └── civora-sample.md       ← ejemplo de estimación real
```

---

## Output de ejemplo

```
UCP = 98.5 | Factor: 20

Escenario       Horas    Meses    Costo (USD)
─────────────────────────────────────────────
Optimista       1.675    10.5     $ 83.700
Base            1.970    12.3     $ 98.500
Pesimista       2.462    15.4     $123.100

Desglose base:
  Desarrollo          1.084 h   $ 54.175
  Testing / QA          394 h   $ 19.700
  Infraestructura       197 h   $  9.850
  Gestión               295 h   $ 14.775
```

---

## Metodología

Basada en **Use Case Points** (Karner, 1993), adaptada para desarrollo de software moderno:

- **UAW** (Unadjusted Actor Weight): peso de actores por complejidad
- **UUCW** (Unadjusted Use Case Weight): peso de casos de uso por transacciones
- **TCF** (Technical Complexity Factor): 13 factores técnicos
- **ECF** (Environmental Complexity Factor): 8 factores del equipo y contexto
- **Factor de productividad**: 15 / 20 / 30 según condiciones del proyecto

Ver `skills/hh-estimator/assets/ucp-reference.md` para las tablas completas.

---

## Licencia

Apache 2.0 — ver [LICENSE](LICENSE)
