# Ejemplo de Estimación — Sistema Civora (existing)

Este archivo muestra una estimación real usando el skill `hh-estimator` en modo **existing**
sobre el proyecto Civora (plataforma municipal multicanal).

## Cómo reproducirlo

```
/hh-estimator existing
```

Claude preguntará el nombre del proyecto y el equipo. En este caso:
- Proyecto: `civora`
- Modo: `existing`
- Equipo: 1 dev senior
- Tarifa: $50 USD/h

---

## Phase 0 — Actores y Casos de Uso (ejemplo)

### Actores identificados

| Actor | Tipo | Peso | Justificación |
|---|---|---|---|
| Ciudadano | Complejo | 3 | Múltiples flujos: abrir ticket, seguimiento, respuesta bot |
| Funcionario | Complejo | 3 | Gestión completa de tickets, historial, reasignación |
| Jefatura | Promedio | 2 | Reportes, reasignación crítica, gestión de equipo |
| Administrador | Complejo | 3 | Configuración de municipio, categorías, catálogos, reglas |
| Super Admin | Promedio | 2 | Override de municipalidad, gestión global |
| Firebase Auth | Simple | 1 | API estándar, sin lógica de negocio propia |
| Google Gemini | Promedio | 2 | Integración bidireccional (RAG + generación) |
| WhatsApp | Promedio | 2 | API externa con protocolo específico |

**UAW = 3+3+2+3+2+1+2+2 = 18**

### Casos de Uso identificados (muestra)

| Caso de Uso | Transacciones | Clasificación | Peso |
|---|---|---|---|
| Autenticar usuario | 3 | Simple | 5 |
| Crear ticket (ciudadano) | 6 | Promedio | 10 |
| Gestionar ticket (funcionario) | 9 | Complejo | 15 |
| Bot conversacional (FAQ/RAG) | 8 | Complejo | 15 |
| Crear ticket por bot | 7 | Promedio | 10 |
| Administrar catálogos | 5 | Promedio | 10 |
| Gestionar sectores GeoJSON | 6 | Promedio | 10 |
| Dashboard y reportes | 4 | Promedio | 10 |
| Configurar reglas de asignación | 5 | Promedio | 10 |
| Geocodificación automática | 4 | Promedio | 10 |

**UUCW = 105 | UUCP = UAW + UUCW = 123**

---

## Phase 2 — Resultado (ejemplo aproximado)

Con TCF ≈ 0.87 y ECF ≈ 0.92 (sistema distribuido, multi-tenant, auth, integraciones externas):

```
UCP = 123 × 0.87 × 0.92 ≈ 98.5

Factor de productividad: 20 (1 dev senior, requisitos estables, TS/React conocidos)

Esfuerzo base: 98.5 × 20 = 1.970 horas
Duración: 1.970 / (1 × 160) ≈ 12.3 meses

Escenario base: ~$98.500 USD (a $50/h)
Escenario optimista (×0.85): ~$83.700 USD
Escenario pesimista (×1.25): ~$123.100 USD
```

> Este es un ejemplo ilustrativo. Los valores reales dependen de la validación del usuario
> en Phase 0 y los factores TCF/ECF relevados en Phase 1.
