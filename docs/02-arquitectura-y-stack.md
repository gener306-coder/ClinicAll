# ClinicAll — Arquitectura y Stack Tecnológico

**Versión:** 0.2 (Fase 0 — post-auditoría)
**Fecha:** 1 de diciembre de 2026
**Estado:** En revisión final antes de congelar la Fase 0

---

## 1. Estilo arquitectónico

**Monolito modular** en Spring Boot 4, con **Spring Modulith 2** para hacer cumplir los límites entre módulos (`ApplicationModules.of(...).verify()` en una prueba).

* **Organización:** paquete por módulo (`com.clinicall.<modulo>`) y, dentro de cada uno, capas simples: `web` (controllers + DTOs), `application` (servicios), `domain` (entidades, reglas) y `infrastructure` (repositorios, adaptadores). Sin puertos y adaptadores formales: Modulith ya protege los límites.
* **Regla de oro:** los módulos se comunican mediante la **API pública** del módulo (clases en el paquete raíz) o mediante **eventos de dominio**. Nunca se usan repositorios ni entidades de otro módulo.
* **Referencias entre agregados por ID** (`UUID patientId`), no con `@ManyToOne` entre módulos. Las relaciones JPA solo se usan dentro de un mismo agregado (p. ej. nota → addenda).

### Módulos del backend (`com.clinicall.*`)

| Módulo | Responsabilidad |
|---|---|
| `shared` | `ProblemDetail` (RFC 9457) global, `TenantContext`, tipos base, reloj inyectable (`Clock`), utilidades de zona horaria. |
| `tenant` | Clínicas, `slug`, zona horaria IANA, branding, terminología, política de reserva, avisos de privacidad versionados. |
| `auth` | Usuarios, roles (conjunto), emisión/rotación/revocación de tokens, recuperación de contraseña, Spring Security, *rate limiting* de login. |
| `catalog` | Servicios, `PractitionerProfile`, servicio↔profesional, reglas de disponibilidad y excepciones. |
| `patients` | Pacientes, tutores, regla de menores, consentimientos con evidencia. |
| `scheduling` | Cálculo de horarios disponibles, reserva interna y pública (OTP), conciliación, máquina de estados, llegadas, exportación CSV. |
| `clinical` | Plantillas versionadas (JSON Schema), notas, firma y addenda. |
| `notifications` | Escucha eventos y despacha por `NotificationChannel` (Email en MVP; WhatsApp en Fase 2). |
| `audit` | Registro solo de inserción de acciones críticas, incluidas las lecturas del expediente. |

---

## 2. Estrategia multi-tenant

**Base de datos compartida y esquema compartido con discriminador `clinic_id`**, con defensa en tres capas:

1. **Resolución del tenant (`TenantContextFilter`):**
   * Rutas autenticadas (`/api/**`): `clinic_id` del claim firmado del JWT.
   * Rutas públicas (`/api/public/clinics/{slug}/**`): `clinic_id` del `slug` de una clínica activa.
   * Rutas de plataforma (`/api/platform/**`, solo `PLATFORM_ADMIN`): se usa el **tenant centinela** `00000000-0000-0000-0000-000000000000`. Las entidades con tenant devuelven vacío; la plataforma solo opera sobre tablas globales.
   * El valor se publica con **`ScopedValue`** (Java 25): `ScopedValue.where(TenantContext.CLINIC_ID, id).call(() -> chain.doFilter(...))`. No hace falta limpiarlo: deja de existir al salir del bloque.
2. **ORM — Hibernate `@TenantId`:**
   * Toda entidad con tenant tiene `@TenantId UUID clinicId`.
   * Un `CurrentTenantIdentifierResolver<UUID>` lee `TenantContext`; si no hay valor, devuelve el centinela.
   * Hibernate añade el filtro en cada consulta JPQL/Criteria y asigna `clinic_id` en cada inserción.
   * **Límite conocido:** el SQL nativo no se filtra. Está prohibido sin `clinic_id` explícito (lo vigila una prueba ArchUnit).
3. **Base de datos:**
   * Cada tabla con tenant tiene `UNIQUE (clinic_id, id)`.
   * Las FKs entre tablas con tenant son compuestas: `(clinic_id, patient_id) → patients(clinic_id, id)`. Una referencia cruzada entre clínicas es **imposible**.

**Tablas globales (sin `@TenantId`):** `clinics`, `users`, `user_roles`, `refresh_tokens`, `password_reset_tokens`, `audit_log`, `event_publication`. Se acceden solo a través de servicios de `auth` / `tenant` / `audit` que reciben el `clinicId` como parámetro explícito.

**Trabajo asíncrono:** los `ScopedValue` y `ThreadLocal` **no** viajan a `@Async`, `@ApplicationModuleListener` ni `@Scheduled`. Por eso todo evento y todo job lleva `clinicId` en su payload, y el listener abre su propio ámbito con `ScopedValue.where(...)`.

**Estado de la clínica y del usuario:** se comprueba en cada petición contra una caché Caffeine de 60 s. Una clínica inactiva → `404` en lo público y `401` en lo autenticado. Si el `token_version` del usuario no coincide con el claim `tv` → `401`.

**Pruebas A/B:** existe una utilidad reutilizable (`@CrossTenantTest`/`TenantIsolationAssertions`) con Testcontainers. Cada endpoint de una HU se ejecuta como usuario de la clínica B contra recursos de la clínica A y debe recibir `404`.

---

## 3. Autenticación y seguridad

* **Access token (JWT RS256, 15 min):**
  * Emitido con `NimbusJwtEncoder` y validado con **Spring Security OAuth2 Resource Server**. No se escribe un filtro JWT a mano.
  * Claims: `sub` (userId), `clinic_id` (null para `PLATFORM_ADMIN`), `roles`, `tv` (token version), `jti`.
  * Cabecera `kid` para rotar claves.
  * Claves: en local, generadas al arrancar o desde un archivo ignorado por Git; en AWS, desde SSM Parameter Store (`SecureString`).
  * Angular lo guarda **solo en memoria**.
* **Refresh token (opaco, 7 días):**
  * 256 bits aleatorios; en la BD solo se guarda su SHA-256, con `family_id`.
  * Cookie `refresh_token`: `HttpOnly`, `Secure` (todas las ramas salvo local http), `SameSite=Strict`, `Path=/api/auth`.
  * `POST /api/auth/refresh` y `POST /api/auth/logout` validan la cabecera `Origin` contra una lista permitida.
* **Rotación con periodo de gracia:**
  * Cada refresh marca el token como rotado y emite uno nuevo.
  * Si llega un token ya rotado **dentro de los 30 s siguientes**, se devuelve el sucesor vigente (cubre la carrera entre pestañas).
  * Si llega fuera de ese plazo, se considera reutilización y se revoca toda la familia.
  * En el frontend, el interceptor de Angular aplica *single-flight*: una sola petición de refresh a la vez, compartida por todas las peticiones que esperan.
  * Al arrancar la app (`provideAppInitializer`) se intenta un refresh para recuperar la sesión tras recargar la página.
* **Revocación:**
  * Logout: revoca la familia.
  * Desactivar al usuario o cambiar sus roles: `token_version++` (los access tokens vivos dejan de valer en la siguiente petición) y revocación de todas las familias.
* **Contraseñas:**
  * `DelegatingPasswordEncoder` con Argon2id por defecto.
  * Bloqueo progresivo: 5 fallos → 15 min.
  * Recuperación: token de un solo uso, válido 30 min, guardado como hash; respuesta siempre `202` genérica.
* **Rate limiting (Bucket4j en memoria):** login, recuperación, horarios públicos, creación de solicitudes públicas y verificación de OTP.
* **Turnstile:**
  * Interfaz `CaptchaVerifier` con `TurnstileCaptchaVerifier`.
  * Los perfiles `local` y `e2e` usan las **claves de prueba oficiales de Cloudflare**: *site key* que siempre pasa y su *secret* correspondiente. Así se ejecuta el flujo real sin depender de humanos.
  * Hay una variante de claves que siempre falla para probar el rechazo.
* **Datos de salud:**
  * `Cache-Control: no-store, private` en `/api/**`.
  * DTOs por rol: los de `RECEPTIONIST` nunca proyectan nada de `clinical`.
  * Logs estructurados sin bodies ni datos clínicos.
  * `request_id` en cada log y en cada registro de auditoría.
* **Errores:** `ProblemDetail` (RFC 9457). `404` para recursos de otra clínica, `403` para rol insuficiente dentro de la propia clínica, `409` para empalmes y conflictos de versión.

---

## 4. Concurrencia de agenda

* **Constraint `EXCLUDE USING gist`** (extensión `btree_gist`) sobre `(clinic_id, practitioner_id, tstzrange(start_at, blocked_until))` para los estados que bloquean horario. Detalle en `03-modelo-de-datos.md` §5. El error SQL `23P01` se traduce a `409 Conflict`.
* **`Idempotency-Key`** en los `POST` de reserva: un índice único `(clinic_id, idempotency_key)` hace que un reintento devuelva la misma cita.
* **`@Version`** (bloqueo optimista) en todas las entidades que se modifican, en particular `Appointment`.
* **Retenciones públicas:**
  * Una solicitud pública crea la cita en estado `PENDING_VERIFICATION` con `hold_expires_at = now + 15 min`.
  * Tras verificar el OTP pasa a `PENDING` con `hold_expires_at = min(verified_at + 24 h, start_at − 2 h)`.
  * Un job `@Scheduled` (cada minuto) pasa a `EXPIRED` las que vencen en cualquiera de los dos estados.
  * Al calcular horarios disponibles, las retenciones vencidas se ignoran aunque el job aún no haya pasado.
* **Sin caché de horarios disponibles.** Se calculan al vuelo.

---

## 5. Preparación para WhatsApp Business Cloud API (Fase 2)

1. Teléfonos E.164 en pacientes y tutores; consentimiento `WHATSAPP` como evidencia en `patient_consents`, otorgado por el tutor si el paciente es menor.
2. `appointments.confirmation_channel` (`RECEPTION`, `EMAIL`, `WHATSAPP`) y una máquina de estados explícita.
3. Los eventos de dominio se persisten en el **Event Publication Registry** de Modulith (outbox): un evento no se pierde si el envío falla o la app se reinicia. `notifications` implementa `NotificationChannel`: `EmailNotificationChannel` en el MVP y `WhatsAppNotificationChannel` en Fase 2.
4. Endpoint reservado `POST /api/webhooks/whatsapp` con validación HMAC (`X-Hub-Signature-256`) y procesamiento asíncrono.

---

## 6. Base de datos

* PostgreSQL 18 + Flyway (`V<n>__<descripcion>.sql`). Hibernate con `ddl-auto: validate`.
* **Dos roles de BD:**
  * `clinicall_owner`: dueño del esquema; lo usa Flyway.
  * `clinicall_app`: lo usa la aplicación en tiempo de ejecución. Tiene `SELECT, INSERT, UPDATE` en las tablas de negocio, **sin `DELETE`** (la baja lógica queda garantizada por la BD), y solo `SELECT, INSERT` en `audit_log`. Solo puede hacer `DELETE` en tablas técnicas: `refresh_tokens`, `password_reset_tokens`, `event_publication`.
* Convenciones: ver `03-modelo-de-datos.md` §2.

---

## 7. Frontend

* Angular 21: componentes *standalone*, Signals, *zoneless*, Reactive Forms (Signal Forms queda como experimental, fuera del MVP), Vitest.
* Tailwind v4 con **tokens semánticos estrictos** (`--bg`, `--surface`, `--text`, `--muted`, `--border`, `--accent`, `--accent-fg`, `--danger`…), en modo claro y oscuro.
  * Los componentes nunca usan colores literales de la paleta.
  * El **contraste ≥ 4.5:1** de cada par texto/fondo se verifica con pruebas Vitest.
* **Color de la clínica:**
  * El color primario sobrescribe `--accent` de forma segura.
  * El backend lo valida con `^#[0-9a-f]{6}$` (CHECK en BD).
  * El frontend lo aplica solo con `style.setProperty('--accent', ...)` (nunca concatenando CSS) y calcula `--accent-fg` (texto claro u oscuro) para cumplir 4.5:1.
  * Si no cumple en un modo, se ajusta su luminosidad en ese modo.
  * Cubierto por pruebas con colores extremos (`#ffffff`, `#000000`, `#ffff00`).
* Identidad visual definida previamente en `docs/design/identidad-visual.md`.

---

## 8. Stack tecnológico

| Capa | Tecnología | Notas clave |
|---|---|---|
| **Backend** | Java 25 (LTS), Spring Boot 4.x, Spring Modulith 2.x | `record` para DTOs, Bean Validation, mappers explícitos, `ScopedValue`, hilos virtuales. |
| **Seguridad** | Spring Security 7 + OAuth2 Resource Server (Nimbus), Bucket4j, Caffeine, Turnstile | RS256, Argon2id. |
| **Base de datos** | PostgreSQL 18 + Flyway | `btree_gist`, `uuidv7()` como respaldo, `ddl-auto: validate`. |
| **Contrato API** | springdoc-openapi (rama compatible con Boot 4) | Swagger UI solo en el perfil `local`. |
| **Frontend** | Angular 21, TypeScript, Tailwind v4 | Tokens semánticos, interceptor de refresh *single-flight*. |
| **Pruebas** | JUnit Jupiter, Mockito, AssertJ, Testcontainers (`postgres:18`), ArchUnit, Modulith `verify()`, Vitest, Playwright | E2E: 5 flujos (§9). |
| **Contenedores** | Docker Compose (`compose.yaml`, `compose.testing.yaml`) | PostgreSQL 18, Mailpit. |
| **Almacenamiento de archivos** | Interfaz `FileStorage`: sistema de archivos (local) / S3 (AWS) | Logos PNG/WebP ≤ 512 KB; **SVG prohibido** (riesgo XSS). |
| **Infraestructura** | Terraform + GitHub Actions (OIDC) | Variable `aws_region` (por defecto `mx-central-1`); EC2 con Docker Compose (app + Caddy con HTTPS + Angular estático), RDS PostgreSQL 18 cifrado, ECR, S3 privado, SSM Parameter Store. Antes del Sprint 6, verificar que RDS PostgreSQL 18 está disponible en la región. |
| **Labs post-MVP** | Redis, Packer, Kubernetes local (`kind`/`k3s`) | Opcionales, costo ≈ $0. |

---

## 9. Estrategia de pruebas

* **Unitarias:** reglas de dominio (edad, máquina de estados, cálculo de horarios con `Clock` fijo y zonas con/sin horario de verano).
* **Integración (Testcontainers):** repositorios, constraints (empalme, inmutabilidad de nota, FKs compuestas), seguridad por endpoint, A/B en cada HU.
* **Concurrencia:** N hilos reservando el mismo horario → exactamente 1 éxito y N-1 respuestas `409`.
* **Frontend:** Vitest para servicios, interceptor y contraste de tokens.
* **E2E (Playwright), 5 flujos:**
  1. Login + refresh tras recarga.
  2. Reserva pública con OTP (Mailpit) y Turnstile de prueba.
  3. Conciliación y confirmación por recepción.
  4. Nota clínica: borrador → firma → addendum.
  5. Aislamiento: un usuario de la clínica B no ve datos de la clínica A.

---

## 10. Registro de decisiones de Fase 0

| ID | Decisión | Origen |
|---|---|---|
| D-F0-01 | Java 25 LTS, Spring Boot 4.x, Modulith 2, Angular 21, PostgreSQL 18, Vitest, Tailwind v4 | R1 |
| D-F0-02 | Hibernate `@TenantId` + FKs compuestas `(clinic_id, id)`; tenant centinela para la plataforma | R2 |
| D-F0-03 | `clinicId` explícito en eventos y jobs; Event Publication Registry | R3 |
| D-F0-04 | `EXCLUDE USING gist` contra empalmes → `409` | R4 |
| D-F0-05 | Reserva pública: cita `PENDING_VERIFICATION` + `booking_requests` + OTP; recepción concilia | R5 |
| D-F0-06 | `Idempotency-Key` + `@Version` | R6 |
| D-F0-07 | Refresh opaco, `Path=/api/auth`, `SameSite=Strict`, `Origin`, gracia de 30 s + *single-flight* | R7 |
| D-F0-08 | OAuth2 Resource Server, RS256 con `kid`, claim `tv` | R8 |
| D-F0-09 | Estado de clínica y usuario comprobado por petición (Caffeine, 60 s) | R9 |
| D-F0-10 | Sin Redis en el MVP; Bucket4j; Turnstile con claves de prueba en `local`/`e2e` | R10 |
| D-F0-11 | Argon2id, recuperación segura, bloqueo progresivo | R11 |
| D-F0-12 | Notas inmutables tras firma (trigger) + addenda; retención ≥ 5 años | R12 |
| D-F0-13 | Plantillas versionadas con JSON Schema; semillas en *classpath*; sin constructor visual | R13 |
| D-F0-14 | Consentimientos como evidencia; opt-in del tutor; edad a la fecha de la cita | R14 |
| D-F0-15 | Auditoría solo de inserción (permisos en BD), incluye lecturas; logs sin datos de salud | R15 |
| D-F0-16 | 1 usuario ↔ 1 clínica, email global, roles como conjunto, `PractitionerProfile` | R16 |
| D-F0-17 | UUIDv7 generado en la app, `timestamptz`, `varchar + CHECK`, columnas estándar, índices parciales | R17 |
| D-F0-18 | Pacientes (S3) antes que agenda (S4); exportación = CSV de citas auditado | R18 |
| D-F0-19 | Docker → ECR → EC2 + Terraform (`aws_region`, por defecto `mx-central-1`); Redis, Packer y K8s como labs post-MVP | R19 |
| D-F0-20 | 5 flujos E2E + prueba A/B reutilizable | R20 |
| D-F0-21 | Todo `PRACTITIONER` de la clínica lee el expediente (auditado); solo el autor edita o firma su borrador; cualquier `PRACTITIONER` puede añadir addenda | 03 |
| D-F0-22 | Referencias entre agregados por ID, sin `@ManyToOne` entre módulos | 03 |
| D-F0-23 | Roles de BD `owner`/`app`; la app no tiene `DELETE` en tablas de negocio | 03 |
| D-F0-24 | Idioma: documentación en español; código, SQL e identificadores en inglés | Usuario |
| D-F0-25 | Tokens semánticos con contraste ≥ 4.5:1 probado; `--accent` configurable y seguro | Usuario |
| D-F0-26 | Reserva pública como cita `PENDING_VERIFICATION` + `booking_requests` 1:1 | 03 |
| D-F0-27 | Plantillas semilla como JSON en el repositorio; `booking_requests` vencidas o canceladas se anonimizan a los 90 días | 03 |
| D-F0-28 | Las citas `PENDING` sin conciliar vencen en `min(verified_at + 24 h, start_at − 2 h)`; la reserva pública exige una antelación ≥ 180 min | 03 / Usuario |
| D-F0-29 | Sin folio legible de expediente ni CURP en el MVP | Usuario |

| D-F0-30 | Identidad visual «Tablero de salidas»: Atkinson Hyperlegible Next/Mono, panel gris frío + tinta, amarillo único para cambios, `--accent` de la clínica solo en acción primaria, navegación activa, pase y logo; firma «cambio encendido» | `design/identidad-visual.md` |
| D-F0-31 | Color de la clínica: **un solo** `primary_color`, con sugerencias de 3–5 colores extraídas del logo en el navegador (canvas + k-means, sin backend), vista previa en claro y oscuro con `deriveAccent`, elección libre y aviso (no bloqueante) si el color se parece a éxito, error o alerta (ΔE < 10 con daltonismo) | `design/identidad-visual.md` §4 |
| D-F0-32 | Paleta base auditada para salud (C1–C8): éxito verde azulado `#00696E`/`#6BCFD6`, error rojo anaranjado `#B42318`/`#FF9B85` (distinción con daltonismo ≥ 11.9), acento por defecto índigo `#2D3E8C`/`#97A3EE`, «No asistió» neutro con icono, rojo solo para errores, destructivo y riesgo clínico, `--critical` reservado para el Sprint 5, prohibida la cruz roja | `design/auditoria-color-salud.md` |
| D-F0-33 | Referencia oficial con *Liquid Glass* en la capa funcional: barra lateral, barra de herramientas e inspector de cristal flotantes; contenido opaco en listas agrupadas; bruma del color de la clínica en el fondo; botones y chips en cápsula; alternativa opaca con reducir transparencia o aumentar contraste; inspector como hoja flotante por debajo de 1360 px | `design/identidad-visual.md` §3.4, §6, §7, §8 |

**Estado:** Fase 0 completa (1 de diciembre de 2026): arquitectura, modelo de datos e identidad visual. Siguiente: `docs/sprint-0.md`.
