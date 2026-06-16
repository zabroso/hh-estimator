# UCP Reference — Pesos, Fórmulas y Escalas

## Clasificación de Actores

| Si el actor es... | Tipo | Peso |
|---|---|---|
| Sistema externo con API estándar, sin lógica de negocio propia | Simple | 1 |
| Sistema externo con protocolo complejo, o usuario humano con rol acotado (1-2 funciones) | Promedio | 2 |
| Usuario humano con múltiples roles/flujos de decisión, o sistema con integración bidireccional compleja | Complejo | 3 |

**Regla**: Si un actor cumple criterios de dos tipos → asignar el tipo mayor (más conservador).

## Clasificación de Casos de Uso (por transacciones)

| Transacciones | Clasificación | Peso |
|---|---|---|
| 1 a 3 | Simple | 5 |
| 4 a 7 | Promedio | 10 |
| 8 o más | Complejo | 15 |

**Definición de transacción**: paso atómico que intercambia información entre actor y sistema, o produce un cambio de estado observable.

**Cuenta** como transacción separada: validación con posible error, paso del flujo que requiere input, flujo alternativo significativo, consulta a sistema externo con posibilidad de fallo.

**No cuenta**: sub-pasos internos sin interacción con el actor, reintentos automáticos, logs transparentes.

## Factores Técnicos (TCF)

Escala: 0 = no aplica | 1-2 = influencia menor | 3 = caso típico | 4-5 = requisito crítico

| Factor | Descripción | Peso |
|---|---|---|
| T1 | Sistema distribuido | 2 |
| T2 | Rendimiento y tiempo de respuesta | 2 |
| T3 | Eficiencia del usuario final | 1 |
| T4 | Procesamiento interno complejo | 1 |
| T5 | Código reutilizable | 1 |
| T6 | Facilidad de instalación | 0.5 |
| T7 | Facilidad de uso | 0.5 |
| T8 | Portabilidad | 2 |
| T9 | Facilidad de cambio | 1 |
| T10 | Concurrencia | 1 |
| T11 | Seguridad especial | 1 |
| T12 | Acceso directo a terceros | 1 |
| T13 | Facilidad de entrenamiento | 1 |

**TF** = Σ (valor × peso)
**TCF** = 0.6 + (0.01 × TF)

## Factores Ambientales (ECF)

Escala: 0 = sin experiencia/no aplica | 1-2 = básico | 3 = promedio | 4-5 = alta experiencia

| Factor | Descripción | Peso |
|---|---|---|
| F1 | Familiaridad con el proceso de desarrollo | 1.5 |
| F2 | Experiencia en la aplicación | 0.5 |
| F3 | Experiencia en orientación a objetos | 1 |
| F4 | Capacidad del líder de análisis | 0.5 |
| F5 | Motivación del equipo | 1 |
| F6 | Estabilidad de los requisitos | 2 |
| F7 | Personal part-time (negativo) | -1 |
| F8 | Lenguaje de programación difícil (negativo) | -1 |

**EF** = Σ (valor × peso)
**ECF** = 1.4 - (0.03 × EF)

## Fórmulas Principales

```
UUCP = UAW + UUCW
UCP  = UUCP × TCF × ECF

Esfuerzo (horas) = UCP × Factor
Duración (meses) = Esfuerzo / (N_personas × 160)
Costo            = Esfuerzo × tarifa_hora
```

## Factor de Productividad

| Condiciones cumplidas | Factor |
|---|---|
| Las 3 + sin supuestos de impacto ALTO | 15 |
| 2 de 3 + sin supuestos de impacto ALTO | 20 |
| 1 o menos, O hay supuestos ALTO | 30 |

Condiciones a evaluar:
1. Equipo experimentado en el dominio
2. Requisitos estables (F6 ≥ 3)
3. Tecnología conocida por el equipo (F2 ≥ 3)

## Rango de Confianza

| Escenario | Multiplicador |
|---|---|
| Optimista | × 0.85 |
| Base | × 1.00 |
| Pesimista | × 1.25 |
| Pesimista (2+ supuestos ALTO) | × 1.40 |

## Ajuste por Seniority del Equipo

| Seniority | Multiplicador sobre estimación base |
|---|---|
| Junior | × 1.5 – 2.0 |
| Mid | × 1.0 (base) |
| Senior | × 0.7 – 0.9 |
| Mixto | Ponderar por proporción |
