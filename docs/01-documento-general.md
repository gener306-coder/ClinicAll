# ClinicAll — Documento General del Proyecto

**Versión:** 0.2 (Fase 0 — post-auditoría)
**Fecha:** 1 de diciembre de 2026
**Estado:** En revisión final antes de congelar la Fase 0
**Metodología:** Spec-Driven Development (SDD) + Aprendizaje Guiado (Java / Spring Boot / Angular)
**Relacionados:** `00-auditoria-fase0.md`, `02-arquitectura-y-stack.md`, `03-modelo-de-datos.md`, `design/identidad-visual.md`

---

## 1. Contexto y visión del producto

**ClinicAll** es una plataforma web **SaaS multi-tenant** para la gestión operativa de clínicas y consultorios de cualquier especialidad de salud (fisioterapia, odontología, medicina general, psicología, nutrición, entre otras).

Nace como la evolución profesional de un sistema monolítico en PHP puro diseñado originalmente para una clínica de fisioterapia. Se rediseña desde cero con una arquitectura modular, seguridad empresarial y capacidad de personalización por clínica sin duplicar código base.

Cada clínica (*tenant*) opera en su propio espacio aislado y configura:
- Su identidad: logo y color primario.
- La terminología visible.
- El catálogo de servicios y los profesionales.
- Los horarios de atención.
- Las plantillas de expediente clínico.

**Marco legal de referencia (México):**
- **LFPDPPP (2025):** datos personales y datos sensibles de salud.
- **NOM-004-SSA3-2012:** expediente clínico.
- **NOM-024-SSA3-2012:** sistemas de información de registro electrónico para la salud, como referencia de buenas prácticas.

Cada clínica es la **responsable** del tratamiento de sus datos y publica su propio aviso de privacidad; ClinicAll actúa como **encargado**.

---

## 2. Actores y roles del sistema

Las cuentas del personal las crea un responsable autorizado; no existe registro público. El único punto de acceso público es la página de reserva de cada clínica.

Un usuario pertenece a **una sola clínica** (excepto `PLATFORM_ADMIN`) y puede tener **varios roles**. Ejemplo típico: el dueño de un consultorio pequeño es `CLINIC_ADMIN` y `PRACTITIONER` a la vez.

| Rol | Alcance | Responsabilidades principales | Restricciones clave |
|---|---|---|---|
| **`PLATFORM_ADMIN`** | Global (SaaS) | Da de alta, configura y activa/inactiva clínicas; crea las cuentas iniciales de `CLINIC_ADMIN`; consulta la auditoría de plataforma. | Rol exclusivo (no se combina con otros). No accede a pacientes, citas ni expedientes. |
| **`CLINIC_ADMIN`** | Su clínica | Configura identidad, terminología, aviso de privacidad, horarios, servicios y plantillas clínicas; gestiona al personal; consulta indicadores y exporta el CSV de citas. | Aislado a su clínica. Sin acceso a contenido clínico salvo que también sea `PRACTITIONER`. |
| **`PRACTITIONER`** | Su clínica | Define su disponibilidad y excepciones; atiende su agenda; registra notas clínicas, las firma y les añade addenda. | Lee el expediente de cualquier paciente de su clínica (cada lectura queda auditada); solo el autor edita o firma un borrador. |
| **`RECEPTIONIST`** | Su clínica | Registra pacientes y tutores; concilia solicitudes públicas; agenda, reprograma, confirma o cancela citas; registra llegadas. | **Nunca** recibe contenido clínico desde la API. |
| **Público (sin cuenta)** | Clínica vía `slug` | Solicita una cita en `/c/{slug}/reservar` (servicio → profesional → fecha → horario), acepta el aviso de privacidad y verifica su email con un código OTP. | No consulta datos de pacientes ni agendas completas; la API nunca revela si alguien ya es paciente. |

---

## 3. Objetivo general y objetivos específicos

> **Objetivo general:** diseñar, construir y desplegar una plataforma SaaS multi-tenant para la gestión operativa de clínicas personalizables (agenda, pacientes, asistencias y expedientes clínicos configurables), con Java 25 + Spring Boot 4 y Angular 21, bajo estándares profesionales de ingeniería, pruebas automatizadas e infraestructura como código.

**Objetivos específicos del MVP:**

1. **Aislamiento multi-tenant estricto**, garantizado por el ORM (Hibernate `@TenantId`) y por la base de datos (FKs compuestas `(clinic_id, id)`), con pruebas A/B automáticas en cada HU.
2. **Personalización por especialidad:** nombre, logo, color primario (`--accent`, con contraste verificado), etiquetas visibles (*Fisioterapeuta*, *Odontólogo*…) y duración de servicios.
3. **Motor de agenda sin empalmes**, garantizado por un *exclusion constraint* de PostgreSQL. Reserva en cascada, interna y pública.
4. **Pacientes con protección a menores:** tutor obligatorio si el paciente es menor de 18 años **a la fecha de la cita** (zona horaria de la clínica); teléfono E.164; consentimientos con evidencia (aviso de privacidad, datos sensibles, WhatsApp).
5. **Expediente clínico conforme a NOM-004:** plantillas versionadas (JSON Schema) y notas **inmutables tras la firma**, con correcciones mediante addenda; conservación ≥ 5 años.
6. **Seguridad y trazabilidad:**
   - Access JWT RS256 de 15 min, guardado solo en memoria.
   - Refresh token opaco en cookie `HttpOnly`, `Secure`, `SameSite=Strict`, con rotación.
   - Baja lógica.
   - Auditoría solo de inserción, incluidas las lecturas del expediente.
7. **Despliegue reproducible:**
   - Docker Compose en local.
   - Pruebas unitarias, de integración (Testcontainers) y E2E (5 flujos).
   - CI/CD en GitHub Actions (OIDC).
   - AWS con Terraform: imagen Docker → ECR → EC2 + RDS.

---

## 4. Flujo operativo principal

```text
PLATFORM_ADMIN ── da de alta ──▶ Clínica (slug, zona horaria, branding, aviso de privacidad)
                                      │
CLINIC_ADMIN ──── configura ──────────┼──▶ Servicios y plantillas clínicas versionadas
                                      └──▶ Personal (PRACTITIONER / RECEPTIONIST)
                                                │
PRACTITIONER ──── define ───────────────────────┴──▶ Disponibilidad semanal + excepciones
                                                          │
           ┌──────────── consulta horarios disponibles ───┘
           │
  Público ─┴─▶ Solicitud (PENDING_VERIFICATION, bloquea el horario 15 min)
           │        └─ OTP por email ──▶ PENDING ──▶ Recepción concilia con paciente
           │                                         (valida tutor si es menor) ──▶ CONFIRMED
  Recepción ─▶ Cita interna con paciente ya registrado ─────────────────────────────▶ CONFIRMED
                                                                                         │
                                       Llegada (checked_in_at) ──▶ COMPLETED / NO_SHOW ──┘
                                                │
                                                └──▶ Nota clínica (borrador → firmada → addenda)
```

---

## 5. Reglas de negocio y principios de seguridad

* **Aislamiento multi-tenant (Anti-IDOR):**
  * El `clinic_id` sale del JWT firmado (rutas autenticadas) o del `slug` de una clínica activa (rutas públicas), nunca del body.
  * Un recurso de otra clínica responde `404 Not Found`, igual que uno inexistente.
  * Una clínica inactiva responde `404` en lo público y `401` en lo autenticado (comprobación por petición con caché de 60 s).
* **Menores de edad:**
  * La fecha de nacimiento es obligatoria.
  * Si la edad, calculada en el servidor a la fecha local de la cita (o a la fecha actual al registrar al paciente), es menor de 18, se exige al menos un tutor (nombre, apellidos, parentesco y teléfono E.164).
  * El consentimiento de un menor lo otorga el tutor.
* **Integridad de la agenda:**
  * Una cita requiere un profesional activo, que ofrezca el servicio y que tenga disponibilidad en ese horario.
  * El empalme lo impide la base de datos (constraint `EXCLUDE`); un conflicto responde `409 Conflict`.
  * Los `POST` de reserva aceptan `Idempotency-Key`.
* **Reserva pública:**
  * Bloquea el horario durante 15 min mientras se verifica el email con un OTP (5 intentos como máximo).
  * Protegida con Turnstile y *rate limiting*.
  * Nunca crea ni enlaza pacientes por sí misma: recepción concilia la solicitud.
  * Una solicitud verificada que no se concilia vence en 24 h desde la verificación, o 2 h antes de la cita si eso ocurre primero. Por eso la reserva pública exige al menos 3 h de antelación.
* **Preparación para WhatsApp (Fase 2):** teléfonos E.164, consentimiento registrado como evidencia (`patient_consents`), `confirmation_channel` en la cita y notificaciones desacopladas mediante eventos persistentes.
* **Baja lógica obligatoria:**
  * No hay `DELETE` físico de clínicas, usuarios, servicios, pacientes, citas ni expedientes.
  * El usuario de BD de la aplicación **no tiene permiso `DELETE`** sobre esas tablas.
  * Una solicitud ARCO de cancelación se resuelve con bloqueo e inactivación, respetando la retención mínima de 5 años de la NOM-004.
* **Expediente clínico:**
  * Una nota firmada es inmutable (lo garantiza un trigger en la BD); las correcciones son addenda firmadas.
  * Cada lectura, firma y exportación queda auditada.
* **Privacidad de datos de salud:**
  * Las respuestas autenticadas llevan `Cache-Control: no-store, private`.
  * DTOs separados por rol.
  * Los logs nunca incluyen bodies ni datos clínicos.
* **Autenticación:**
  * Contraseñas con `DelegatingPasswordEncoder` (Argon2id por defecto).
  * Bloqueo progresivo de login.
  * Recuperación con token de un solo uso válido 30 min y respuesta siempre genérica.
  * Desactivar un usuario o cambiar sus roles incrementa su `token_version`, lo que invalida sus tokens.

---

## 6. Alcance del MVP vs. fuera de alcance

| Incluido en el MVP | Fuera de alcance del MVP |
|---|---|
| Multi-tenancy lógico por `clinic_id` con `@TenantId` + FKs compuestas | Cobros, pagos en línea, facturación (CFDI) y caja |
| JWT (RS256) + refresh opaco con rotación, roles como conjunto, recuperación de contraseña | Integración activa con WhatsApp Business Cloud API (solo preparada) |
| Servicios, profesionales, disponibilidad semanal y excepciones | Portal con cuenta propia para pacientes |
| Reserva pública (OTP + Turnstile) e interna, sin empalmes | Telemedicina, videollamadas o chat |
| Pacientes, tutores y consentimientos | HL7/FHIR, aseguradoras |
| Estados de cita y registro de llegada | Recetas con firma electrónica avanzada (e.firma) |
| Expediente con plantillas versionadas, firma y addenda | App móvil nativa |
| Panel por rol, auditoría y exportación CSV de citas (sin datos clínicos) | **Laboratorios post-MVP:** Redis, Packer (AMI inmutable), Kubernetes local |

---

## 7. Metodología de desarrollo y aprendizaje

* **Fuente única de verdad:** cada sprint vive en `docs/sprint-N.md`:
  * Objetivo, decisiones `D1..Dn`, alcance y fuera de alcance.
  * Historias `HU-SN-NN` con criterios de aceptación `CA-NN`.
  * Tareas técnicas `T-SN-NN`.

  No se implementa nada que no esté aprobado en el sprint vigente.
* **Cierre por historia:** cada historia completada genera `docs/HU-SN-NN.md` con contrato API, decisiones, pruebas y **«Notas de aprendizaje»**.
* **Flujo Git:** ramas `feat/hu-sN-NN-...`, *Conventional Commits* y PR con CI en verde + *code review* antes de fusionar a `main`.
* **Modo Mentor (Claude Code + Engram MCP):**
  * El desarrollador implementa la lógica principal.
  * Claude explica cada concepto nuevo desde cero, propone diseño y contrato, y hace un *code review* estricto antes de cada PR.
  * El progreso de aprendizaje se registra en Engram (`clinicall/learning/<tema>`).
  * Detalle completo en `CLAUDE.md`.
* **Diseño antes de vistas:** ninguna vista Angular se desarrolla antes de que exista `docs/design/identidad-visual.md` (definida con las skills *apple-design* + *Impeccable*).
* **Idioma:** documentación y comunicación en español; código, SQL e identificadores en inglés.

---

## 8. Hoja de ruta

0. **Fase 0 — Especificación:** documentos 00–03, `CLAUDE.md` y `design/identidad-visual.md`.
1. **Sprint 0 — Cimientos:**
   * Docker Compose (PostgreSQL 18, Mailpit).
   * Esqueleto Spring Boot 4 + Modulith + Flyway (roles de BD *owner*/*app*).
   * Angular 21 + Tailwind v4 con tokens semánticos y pruebas de contraste.
   * CI en GitHub Actions.
2. **Sprint 1 — Identidad, JWT y multi-tenancy:**
   * Login, refresh y logout.
   * `TenantContext` + `@TenantId`.
   * Clínicas (`PLATFORM_ADMIN`) y cuentas de `CLINIC_ADMIN`.
   * Recuperación de contraseña, auditoría base y *rate limiting* de login.
3. **Sprint 2 — Configuración de clínica, personal y servicios:** branding, terminología y aviso de privacidad; `PRACTITIONER` / `RECEPTIONIST`; catálogo de servicios; asignación profesional-servicio.
4. **Sprint 3 — Pacientes, menores y consentimientos:** padrón, tutores, regla de edad y evidencia de consentimiento.
5. **Sprint 4 — Disponibilidad y motor de agenda:**
   * Reglas semanales, excepciones y cálculo de horarios disponibles.
   * Reserva interna y pública (OTP + Turnstile), conciliación y estados.
   * Llegadas y CSV de citas.
6. **Sprint 5 — Expediente clínico:** plantillas versionadas (semillas + editor de campos), notas, firma, addenda y auditoría de lecturas.
7. **Sprint 6 — Infraestructura y piloto en AWS:** Terraform (`aws_region`, por defecto `mx-central-1`: EC2, RDS PostgreSQL 18 cifrado, S3 privado, ECR, SSM) e imagen Docker desplegada con GitHub Actions (OIDC).
8. **Laboratorios opcionales post-MVP:**
   * Redis (revocación inmediata y *rate limiting* distribuido).
   * Packer (AMI inmutable).
   * Kubernetes local (`kind` / `k3s`).
