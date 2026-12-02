# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Stack

Angular 21 (standalone, Signals, zoneless, Reactive Forms) + Tailwind v4 con tokens semánticos; backend Java 25 / Spring Boot 4. Decidido en `docs/02-arquitectura-y-stack.md`.

## Users

- **Recepción (`RECEPTIONIST`):** trabaja todo el día frente a un monitor de escritorio con teclado. Registra pacientes y tutores, concilia solicitudes públicas, agenda, confirma, reprograma y registra llegadas, a menudo con el paciente enfrente o al teléfono.
- **Profesional de salud (`PRACTITIONER`):** consulta su agenda y escribe, firma y corrige (addenda) notas clínicas en laptop o tablet entre una consulta y otra.
- **Administrador de clínica (`CLINIC_ADMIN`):** en el cliente típico es el mismo dueño que atiende pacientes. Configura logo, color, servicios, horarios, personal, plantillas y aviso de privacidad.
- **Paciente o tutor (público, sin cuenta):** reserva desde el celular en `/c/{slug}/reservar`, verifica su email con un código y acepta el aviso de privacidad. Puede ser una persona mayor o con poca experiencia digital.
- **Administrador de plataforma (`PLATFORM_ADMIN`):** da de alta y activa/inactiva clínicas. Uso esporádico.

Cliente primario de diseño: **consultorio pequeño (1–5 profesionales)**, normalmente un dueño que también atiende y, a veces, una recepcionista. Debe entenderse sin capacitación.

## Product Purpose

SaaS multi-tenant para la gestión operativa de clínicas de cualquier especialidad (fisioterapia, odontología, medicina general, psicología, nutrición…): agenda sin empalmes, padrón de pacientes con protección a menores, reserva pública y expediente clínico configurable conforme a la NOM-004. Evoluciona un sistema PHP hecho para una clínica de fisioterapia.

Éxito: que un consultorio pequeño opere su día (agenda, llegadas, notas) sin capacitación y sin errores de agenda, y que sus pacientes reserven solos desde el celular.

## Positioning

Una sola base de código que cada clínica hace suya: su logo, su color, su terminología (*Fisioterapeuta*, *Odontólogo*…) y sus plantillas clínicas, sin duplicar software. La identidad visible es la de la clínica; ClinicAll queda en segundo plano.

## Operating Context

- Recepción con flujo continuo de llamadas y pacientes presentes; las interrupciones son constantes.
- Profesionales con minutos entre sesiones para escribir y firmar notas.
- La reserva pública ocurre en el celular, desde enlaces compartidos por la clínica.
- Contexto legal mexicano: LFPDPPP (aviso de privacidad, datos sensibles) y NOM-004 (expediente inmutable tras firma, addenda).
- Español de México en toda la interfaz.

## Capabilities and Constraints

- **Roles:** `PLATFORM_ADMIN`, `CLINIC_ADMIN`, `PRACTITIONER`, `RECEPTIONIST`; un usuario puede combinar roles salvo `PLATFORM_ADMIN`. Recepción nunca ve contenido clínico.
- **Personalización por clínica:** logo (PNG/WebP), un color primario que sobrescribe `--accent` (validado, con contraste garantizado), etiquetas de rol y de paciente, y nombre de la clínica.
- **Estados de cita:** `PENDING_VERIFICATION`, `PENDING`, `CONFIRMED`, `COMPLETED`, `NO_SHOW`, `CANCELLED`, `EXPIRED`, más llegada (`checked_in_at`).
- **Notas clínicas:** `DRAFT` → `SIGNED` (inmutable) + addenda.
- **Tokens semánticos obligatorios:** `--bg`, `--surface`, `--text`, `--muted`, `--border`, `--accent`, `--accent-fg`, `--success`, `--warning`, `--danger`, `--focus`, en modo claro y oscuro. Ningún componente usa colores literales.
- **Fuera del MVP:** pagos, portal de pacientes, app nativa, telemedicina.

## Brand Commitments

- **ClinicAll es discreto:** la clínica (logo + `--accent` + nombre) es la protagonista; ClinicAll aparece solo como «powered by» o firma mínima.
- Sin logotipo ni colores propios de ClinicAll definidos todavía.

## Evidence on Hand

Sin testimonios, clientes, métricas ni capturas reales. Los mocks y datos de ejemplo deben ser ficticios (regla no negociable de `CLAUDE.md`). Las fuentes de producto están en `docs/00`–`03`.

## Product Principles

1. **La clínica primero:** cada pantalla debe sentirse de la clínica, no de ClinicAll.
2. **Sin capacitación:** un consultorio pequeño aprende usándolo; las palabras y los flujos son los de su día a día.
3. **Calma bajo interrupción:** recepción retoma una tarea interrumpida sin perder contexto ni datos.
4. **Seguro por defecto y visible:** el estado (firmado, pendiente, vencido) y la privacidad son evidentes, nunca ambiguos.

## Accessibility & Inclusion

- **WCAG 2.2 AA** como mínimo: contraste ≥ 4.5:1 en texto (probado con Vitest en ambos modos), foco visible, operación completa por teclado, objetivos táctiles ≥ 24×24 px (44 px en la reserva pública), respeto de `prefers-reduced-motion`.
- Pacientes y parte del personal pueden ser **personas mayores o con baja alfabetización digital**: texto base generoso, lenguaje simple, sin depender solo del color o de iconos sin etiqueta.
