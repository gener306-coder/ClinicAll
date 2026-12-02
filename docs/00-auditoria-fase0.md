# ClinicAll — Auditoría Arquitectónica de Fase 0

**Versión:** 1.0
**Fecha:** 1 de diciembre de 2026
**Alcance:** `docs/01-documento-general.md` v0.1 y `docs/02-arquitectura-y-stack.md` v0.1
**Estado:** Cerrada — propuestas R1–R20 aprobadas (ver §5)

---

## 1. Resumen ejecutivo

La visión del producto y el enfoque de seguridad son sólidos. Antes de diseñar el modelo de datos había que cerrar cuatro puntos:

1. Versiones del stack sin soporte a la fecha.
2. Un mecanismo **real** contra empalmes de citas, que no estaba definido.
3. Un aislamiento multi-tenant que dependía solo de que cada consulta se escribiera bien.
4. El marco legal mexicano (NOM-004, LFPDPPP), que condiciona el modelo del expediente.

Además, el alcance era excesivo para una persona que aprende Java + Spring Boot + Angular.

---

## 2. Huecos y riesgos críticos

### A. Stack desactualizado a diciembre de 2026 (bloqueante)
- Spring Boot 3.x ya no tiene soporte OSS; Angular 19 está fuera de LTS.
- `ScopedValue` es *preview* en Java 21 (requiere `--enable-preview`) y final a partir de Java 25.

### B. Multi-tenancy
1. Nada **obliga** a filtrar por `clinic_id`: basta un `findById` olvidado para tener un IDOR.
2. Nada impide referencias cruzadas entre clínicas (cita de la clínica A → paciente de la clínica B).
3. `ThreadLocal` no se propaga a `@Async`, a los listeners de eventos ni a `@Scheduled`.
4. No estaba definido el contexto de tenant para `PLATFORM_ADMIN` (que no tiene clínica).
5. No estaba definido el comportamiento con una clínica inactivada mientras siguen vivos los tokens.
6. No estaba definida la unicidad del email ni las reglas del `slug`.

### C. JWT / sesión
1. La cookie con `Path=/api/auth/refresh` no llega a `/api/auth/logout`.
2. Carrera entre pestañas al rotar el refresh token → falso positivo de reutilización y revocación de toda la familia.
3. Refresh "opaco o JWT" sin decidir.
4. `SameSite=Lax` no protege frente a subdominios del mismo *site*: falta validar `Origin`.
5. Sin definir: algoritmo y claves, hash de contraseña, bloqueo de login, token de recuperación.
6. Redis como *blacklist* de tokens de 15 min: mucha complejidad para poco beneficio.

### D. Datos de salud y menores (México)
1. NOM-004-SSA3-2012: conservación ≥ 5 años; las notas no se editan (correcciones mediante addendum firmado).
2. LFPDPPP (2025): datos sensibles → aviso de privacidad y consentimiento expreso con evidencia.
3. La reserva pública no debe crear ni enlazar pacientes (sobrescritura, enumeración, duplicados).
4. Consentimiento de WhatsApp en menores: lo da el tutor y aplica a su teléfono.
5. Sin definir: a qué fecha y en qué zona horaria se calcula la edad.
6. Auditoría "inmutable" sin mecanismo; faltaba auditar las lecturas del expediente.
7. Riesgo de datos de salud en logs; exportación sin controles.
8. Conflicto entre derechos ARCO, baja lógica y retención NOM-004 sin documentar.

### E. Concurrencia en la reserva
1. "Verificar y luego insertar" en Java no protege ante dos peticiones simultáneas.
2. Acaparamiento de horarios con citas públicas `PENDIENTE` sin verificar.
3. Una caché de horarios disponibles muestra datos obsoletos.
4. Faltaban idempotencia, bloqueo optimista, zona horaria de la clínica, excepciones de agenda y tiempo de amortiguamiento.

---

## 3. Simplificaciones propuestas

| Antes | Después |
|---|---|
| Redis en Sprint 4 | Fuera del MVP; Bucket4j en memoria + PostgreSQL |
| Constructor visual de plantillas | Plantillas semilla + editor de lista de campos (JSON Schema) |
| Packer + Terraform | Docker → ECR → EC2 + Compose, con Terraform |
| Paleta completa por clínica | Logo + color primario (`--accent`) |
| E2E sin límite | 5 flujos críticos |
| Hexagonal implícito | Paquete por módulo + capas simples + `ApplicationModules.verify()` |
| Agenda (S3) antes que pacientes (S4) | Pacientes antes que agenda |

---

## 4. Propuestas

| # | Propuesta |
|---|---|
| R1 | Stack actualizado |
| R2 | Hibernate `@TenantId` + FKs compuestas `(clinic_id, id)` |
| R3 | `clinicId` explícito en eventos y jobs; *Event Publication Registry* de Modulith |
| R4 | Constraint `EXCLUDE USING gist` contra empalmes → 409 |
| R5 | Reserva pública como solicitud verificada por OTP que recepción concilia |
| R6 | `Idempotency-Key` + `@Version` |
| R7 | Refresh token opaco, `Path=/api/auth`, `SameSite=Strict`, `Origin`, periodo de gracia de 30 s + *single-flight* |
| R8 | OAuth2 Resource Server, RS256 con `kid`, claim `tv` (versión de token) |
| R9 | Comprobación de estado de clínica/usuario por petición con caché de 60 s |
| R10 | Sin Redis; Bucket4j + Turnstile |
| R11 | `DelegatingPasswordEncoder`, recuperación segura, bloqueo progresivo |
| R12 | Notas inmutables tras firma + addenda; retención ≥ 5 años |
| R13 | Plantillas versionadas + JSON Schema; sin constructor visual |
| R14 | Evidencia de consentimiento; opt-in del tutor; edad a la fecha de la cita |
| R15 | Auditoría solo de inserción (permisos en BD), lecturas incluidas, logs sin datos de salud |
| R16 | 1 usuario ↔ 1 clínica, email global, roles como conjunto, `PractitionerProfile` |
| R17 | UUIDv7, `timestamptz`, `varchar + CHECK`, columnas estándar, índices parciales |
| R18 | Reordenar sprints; exportación limitada |
| R19 | Docker → ECR → EC2; Packer opcional |
| R20 | 5 flujos E2E + prueba A/B reutilizable |

---

## 5. Resolución (1 de diciembre de 2026)

- **R1–R20 aprobadas.**
- **R1:** se adopta **Java 25 LTS + Spring Boot 4.x + Angular 21 + PostgreSQL 18** (se sustituye "mantener Java 21"). `TenantContext` usa `ScopedValue` (API final en Java 25).
- **R10 y R19:** Redis y Packer salen del MVP y pasan, junto con Kubernetes, a **laboratorios opcionales post-MVP**. La región de AWS queda como variable de Terraform `aws_region` (por defecto `mx-central-1`).
- **R10 (Turnstile):** el perfil local y los E2E usan las **claves de prueba** oficiales de Cloudflare, detrás de una interfaz `CaptchaVerifier`.
- Decisiones adicionales del usuario:
  - Modo Mentor.
  - Idioma: documentación en español; código, SQL e identificadores en inglés.
  - Convención de Engram.
  - Identidad visual previa a cualquier vista Angular, con tokens semánticos y `--accent` configurable.

Las decisiones quedan registradas como `D-F0-xx` en `docs/02-arquitectura-y-stack.md` §10.
