# ClinicAll — Modelo de Datos

**Versión:** 1.0 (Fase 0)
**Fecha:** 1 de diciembre de 2026
**Estado:** Congelado — cualquier cambio requiere una decisión nueva registrada en `02-arquitectura-y-stack.md` §10
**Base:** PostgreSQL 18 · decisiones `D-F0-xx` de `02-arquitectura-y-stack.md` §10

> Este documento define **tablas, columnas, restricciones y relaciones**. No es la migración final: cada HU escribe su propia migración Flyway a partir de aquí, y cualquier cambio de diseño se refleja primero en este documento.

---

## 1. Vista general por módulo

```mermaid
flowchart LR
  subgraph tenant
    clinics; privacy_notices
  end
  subgraph auth
    users; user_roles; refresh_tokens; password_reset_tokens
  end
  subgraph catalog
    services; practitioner_profiles; practitioner_services; availability_rules; availability_exceptions
  end
  subgraph patients
    patients_t[patients]; legal_guardians; patient_consents
  end
  subgraph scheduling
    appointments; booking_requests; appointment_status_history
  end
  subgraph clinical
    clinical_templates; clinical_template_versions; clinical_notes; clinical_note_addenda
  end
  subgraph audit
    audit_log
  end
  subgraph notifications
    notification_deliveries; event_publication
  end
```

Las FKs **sí** cruzan módulos en la base de datos (integridad), pero en Java las referencias entre módulos son **solo por ID** (D-F0-22).

---

## 2. Convenciones generales

| Tema | Convención |
|---|---|
| Nombres | Inglés, `snake_case`, tablas en plural. |
| Clave primaria | `id uuid` **UUIDv7**, generado en la app (Hibernate `@UuidGenerator(style = VERSION_7)`; confirmar en Sprint 0). `DEFAULT uuidv7()` como respaldo para inserts SQL manuales. |
| Tenant | `clinic_id uuid NOT NULL REFERENCES clinics(id)` + `UNIQUE (clinic_id, id)` en toda tabla con tenant. |
| FKs entre tablas con tenant | Compuestas: `FOREIGN KEY (clinic_id, x_id) REFERENCES xs (clinic_id, id)`. Con `x_id` nulo, la FK no se evalúa (`MATCH SIMPLE`). |
| Fechas y horas | Instantes como `timestamptz` (UTC). Horas de agenda como `time` + `smallint` ISO (1 = lunes … 7 = domingo), interpretadas en `clinics.timezone`. Fechas civiles como `date`. |
| Enums | `varchar(32)` + `CHECK (col IN (...))`. En Java, `@Enumerated(EnumType.STRING)`. |
| Columnas estándar | `created_at timestamptz NOT NULL DEFAULT now()`, `created_by uuid NULL`, `updated_at timestamptz NOT NULL DEFAULT now()`, `updated_by uuid NULL`, `version bigint NOT NULL DEFAULT 0` (`@Version`). Las abreviamos como **«std»** en las tablas siguientes. |
| Baja lógica | `status` con `ACTIVE` / `INACTIVE` (o estados propios). Sin `DELETE` físico: la BD lo impide (D-F0-23). |
| Unicidad con baja lógica | Índices únicos parciales: `... WHERE status = 'ACTIVE'`. |
| Texto libre | `varchar(n)` con límite explícito; `text` solo en contenido largo. |
| Teléfonos | `varchar(16)` + `CHECK (phone ~ '^\+[1-9][0-9]{7,14}$')` (E.164), normalizado con libphonenumber en el backend. |
| Emails | `varchar(254)`, guardado en minúsculas + `CHECK (email = lower(email))`. |
| JSON | `jsonb` solo para estructuras definidas por plantilla (`clinical`) y metadatos de auditoría. |
| Extensiones | `btree_gist`. |

---

## 3. Módulo `tenant`

```mermaid
erDiagram
  CLINICS ||--o{ PRIVACY_NOTICES : publica
  CLINICS {
    uuid id PK
    varchar slug UK "^[a-z0-9](-?[a-z0-9])*$, 3-63"
    varchar name
    varchar timezone "IANA, def America/Mexico_City"
    varchar status "ACTIVE | INACTIVE"
    varchar logo_object_key "nullable"
    char primary_color "^#[0-9a-f]{6}$"
    varchar practitioner_label "ej. Fisioterapeuta"
    varchar patient_label "ej. Paciente"
    boolean public_booking_enabled
    smallint slot_granularity_minutes "5..60"
    int min_notice_minutes
    smallint max_advance_days
    smallint public_hold_minutes "def 15"
    timestamptz std
  }
  PRIVACY_NOTICES {
    uuid id PK
    uuid clinic_id FK
    int version_number "UK con clinic_id"
    text content_md
    varchar content_sha256
    timestamptz published_at "nullable: borrador"
    timestamptz std
  }
```

**Reglas**
- `slug`: minúsculas, se puede cambiar solo como `PLATFORM_ADMIN`. Hay una lista de palabras reservadas en código (`api`, `admin`, `app`, `www`, `static`, `login`…).
- `timezone`: se valida con `ZoneId.of(...)` en el backend.
- `privacy_notices`: un aviso publicado es **inmutable**; los cambios crean una nueva versión. Los consentimientos apuntan a la versión exacta. La reserva pública exige que exista un aviso publicado.
- `clinics` es una tabla **global** (sin `@TenantId`). `privacy_notices` tiene tenant.

---

## 4. Módulo `auth`

```mermaid
erDiagram
  CLINICS ||--o{ USERS : emplea
  USERS ||--|{ USER_ROLES : tiene
  USERS ||--o{ REFRESH_TOKENS : sesiona
  USERS ||--o{ PASSWORD_RESET_TOKENS : solicita
  USERS {
    uuid id PK
    uuid clinic_id FK "NULL solo si PLATFORM_ADMIN"
    varchar email UK "global, minúsculas"
    varchar password_hash "{argon2}..."
    varchar full_name
    varchar status "ACTIVE | INACTIVE"
    int token_version "claim tv"
    smallint failed_login_count
    timestamptz locked_until
    timestamptz last_login_at
    timestamptz password_changed_at
    timestamptz std
  }
  USER_ROLES {
    uuid user_id PK
    varchar role PK "PLATFORM_ADMIN | CLINIC_ADMIN | PRACTITIONER | RECEPTIONIST"
  }
  REFRESH_TOKENS {
    uuid id PK
    uuid user_id FK
    uuid family_id
    bytea token_hash UK "SHA-256"
    timestamptz issued_at
    timestamptz expires_at
    timestamptz rotated_at
    uuid replaced_by_id FK
    timestamptz revoked_at
    varchar revoke_reason "LOGOUT | REUSE | USER_DISABLED | ROLE_CHANGED | EXPIRED"
    varchar user_agent
    inet ip
  }
  PASSWORD_RESET_TOKENS {
    uuid id PK
    uuid user_id FK
    bytea token_hash UK
    timestamptz expires_at "issued + 30 min"
    timestamptz used_at
    inet requested_ip
    timestamptz created_at
  }
```

**Reglas**
- `users` es **global** (el login busca por email sin conocer la clínica) y tiene `UNIQUE (clinic_id, id)` para que otras tablas puedan referenciarla con FK compuesta.
- `CHECK ((clinic_id IS NULL) = es_platform_admin)`: no se puede expresar en SQL sobre `user_roles`, así que lo garantiza el servicio de `auth` con una prueba de integración. `PLATFORM_ADMIN` es un rol exclusivo.
- Cambiar roles o `status` → `token_version = token_version + 1` + revocación de familias.
- Refresh: un token presentado con `rotated_at` en los últimos 30 s devuelve su sucesor; si es más antiguo → `REUSE` y se revoca toda la `family_id`.
- Limpieza: un job borra (`DELETE` permitido en esta tabla técnica) los refresh tokens vencidos hace más de 30 días y los tokens de recuperación usados o vencidos.

---

## 5. Módulo `catalog`

```mermaid
erDiagram
  SERVICES ||--o{ PRACTITIONER_SERVICES : "se ofrece por"
  PRACTITIONER_PROFILES ||--o{ PRACTITIONER_SERVICES : ofrece
  PRACTITIONER_PROFILES ||--o{ AVAILABILITY_RULES : define
  PRACTITIONER_PROFILES ||--o{ AVAILABILITY_EXCEPTIONS : registra
  USERS ||--o| PRACTITIONER_PROFILES : "perfil de"
  SERVICES {
    uuid id PK
    uuid clinic_id FK
    varchar name "UK parcial (clinic_id, lower(name)) ACTIVE"
    varchar description
    smallint duration_minutes "5..480"
    smallint buffer_after_minutes "0..120"
    boolean public_bookable
    varchar status "ACTIVE | INACTIVE"
    timestamptz std
  }
  PRACTITIONER_PROFILES {
    uuid id PK
    uuid clinic_id FK
    uuid user_id FK "UK; FK (clinic_id,user_id)"
    varchar display_name
    varchar professional_license "cédula profesional, NOM-004"
    varchar specialty
    varchar bio
    boolean public_bookable
    varchar status "ACTIVE | INACTIVE"
    timestamptz std
  }
  PRACTITIONER_SERVICES {
    uuid clinic_id FK
    uuid practitioner_id PK
    uuid service_id PK
    varchar status "ACTIVE | INACTIVE"
    timestamptz std
  }
  AVAILABILITY_RULES {
    uuid id PK
    uuid clinic_id FK
    uuid practitioner_id FK
    smallint day_of_week "1..7 ISO"
    time start_time
    time end_time "CHECK > start_time"
    date valid_from
    date valid_until "nullable"
    varchar status "ACTIVE | INACTIVE"
    timestamptz std
  }
  AVAILABILITY_EXCEPTIONS {
    uuid id PK
    uuid clinic_id FK
    uuid practitioner_id FK
    varchar kind "UNAVAILABLE | EXTRA_AVAILABILITY"
    timestamptz start_at
    timestamptz end_at "CHECK > start_at"
    varchar reason
    varchar status "ACTIVE | INACTIVE"
    timestamptz std
  }
```

**Reglas**
- Un `PRACTITIONER` necesita `practitioner_profiles` para aparecer en la agenda. La cédula profesional es obligatoria antes de firmar notas (§8).
- Sin duración por profesional en el MVP: la duración y el tiempo de amortiguamiento los define el servicio.
- El solapamiento entre `availability_rules` del mismo profesional y día se valida en el servicio (con prueba). No hace falta un constraint: las reglas solapadas no generan horarios duplicados, porque el cálculo une intervalos.
- **Ventanas de disponibilidad de una fecha D** (en la zona de la clínica): reglas activas de `day_of_week(D)` vigentes en D, **∪** excepciones `EXTRA_AVAILABILITY`, **−** excepciones `UNAVAILABLE`. Se convierten a `Instant` con `ZonedDateTime` (java.time resuelve los saltos de horario de verano).

---

## 6. Módulo `patients`

```mermaid
erDiagram
  PATIENTS ||--o{ LEGAL_GUARDIANS : "tiene"
  PATIENTS ||--o{ PATIENT_CONSENTS : otorga
  LEGAL_GUARDIANS ||--o{ PATIENT_CONSENTS : "otorga por menor"
  PRIVACY_NOTICES ||--o{ PATIENT_CONSENTS : "versión aceptada"
  PATIENTS {
    uuid id PK
    uuid clinic_id FK
    varchar first_name
    varchar last_name
    varchar second_last_name "nullable"
    date birth_date
    varchar sex "FEMALE | MALE | UNSPECIFIED"
    varchar email "nullable"
    varchar phone_e164 "nullable"
    varchar status "ACTIVE | INACTIVE | BLOCKED"
    timestamptz std
  }
  LEGAL_GUARDIANS {
    uuid id PK
    uuid clinic_id FK
    uuid patient_id FK
    varchar first_name
    varchar last_name
    varchar relationship "MOTHER | FATHER | LEGAL_GUARDIAN | OTHER"
    varchar phone_e164
    varchar email "nullable"
    boolean is_primary "UK parcial por paciente"
    varchar status "ACTIVE | INACTIVE"
    timestamptz std
  }
  PATIENT_CONSENTS {
    uuid id PK
    uuid clinic_id FK
    uuid patient_id FK
    varchar consent_type "PRIVACY_NOTICE | SENSITIVE_DATA | WHATSAPP"
    uuid privacy_notice_id FK "obligatorio salvo WHATSAPP"
    varchar granted_by "PATIENT | GUARDIAN"
    uuid guardian_id FK "obligatorio si GUARDIAN"
    varchar target_phone_e164 "obligatorio si WHATSAPP"
    varchar channel "PUBLIC_BOOKING | RECEPTION"
    timestamptz granted_at
    inet ip "nullable"
    timestamptz revoked_at
    uuid recorded_by "nullable: público"
  }
```

**Reglas**
- **Menores:** si `age(birth_date, fecha_referencia) < 18` → al menos un `legal_guardians` activo con `is_primary = true`. La fecha de referencia es la fecha local de la cita o, al registrar sin cita, la fecha actual en la zona de la clínica. Se valida en el servicio con `Period.between`; no es un constraint de BD, porque depende de la fecha.
- Un menor necesita **teléfono de contacto**: el suyo o el del tutor primario.
- **Consentimientos:** registros **solo de inserción**. Revocar un consentimiento rellena `revoked_at` (la única actualización permitida). El estado vigente de WhatsApp es el último `WHATSAPP` no revocado sobre `target_phone_e164`. En menores, `granted_by = GUARDIAN` y `target_phone_e164` = teléfono del tutor.
- `BLOCKED` = bloqueo por solicitud ARCO: no aparece en búsquedas operativas, pero el expediente se conserva ≥ 5 años.
- Búsqueda: índice `(clinic_id, lower(last_name), lower(first_name))` e índice por `(clinic_id, phone_e164)`.
- **Sin CURP ni folio de expediente legible en el MVP** (D-F0-29, minimización de datos). El paciente se identifica por su UUID; la búsqueda es por nombre, teléfono o fecha de nacimiento.

---

## 7. Módulo `scheduling`

```mermaid
erDiagram
  APPOINTMENTS ||--o| BOOKING_REQUESTS : "origen público"
  APPOINTMENTS ||--o{ APPOINTMENT_STATUS_HISTORY : registra
  PATIENTS ||--o{ APPOINTMENTS : asiste
  PRACTITIONER_PROFILES ||--o{ APPOINTMENTS : atiende
  SERVICES ||--o{ APPOINTMENTS : "de tipo"
  APPOINTMENTS {
    uuid id PK
    uuid clinic_id FK
    uuid practitioner_id FK
    uuid service_id FK
    uuid patient_id FK "nullable hasta conciliar"
    timestamptz start_at
    timestamptz end_at "start + duración (copia)"
    timestamptz blocked_until "end + buffer (copia)"
    varchar status "ver máquina de estados"
    varchar source "PUBLIC | INTERNAL"
    varchar confirmation_channel "RECEPTION | EMAIL | WHATSAPP, nullable"
    timestamptz hold_expires_at "PENDING_VERIFICATION y PENDING"
    timestamptz checked_in_at
    varchar cancel_reason
    varchar idempotency_key "UK parcial (clinic_id, key)"
    timestamptz std
  }
  BOOKING_REQUESTS {
    uuid appointment_id PK "FK (clinic_id, appointment_id)"
    uuid clinic_id FK
    varchar first_name
    varchar last_name
    date birth_date
    varchar email
    varchar phone_e164
    varchar guardian_first_name "obligatorio si menor"
    varchar guardian_last_name
    varchar guardian_relationship
    varchar guardian_phone_e164
    uuid privacy_notice_id FK
    timestamptz consented_at
    inet consent_ip
    boolean whatsapp_opt_in
    bytea otp_hash
    timestamptz otp_expires_at
    smallint otp_attempts "máx 5"
    timestamptz verified_at
    timestamptz created_at
  }
  APPOINTMENT_STATUS_HISTORY {
    uuid id PK
    uuid clinic_id FK
    uuid appointment_id FK
    varchar from_status "nullable al crear"
    varchar to_status
    uuid changed_by "nullable: público/sistema"
    varchar reason
    timestamptz changed_at
  }
```

### 7.1 Máquina de estados de la cita

```mermaid
stateDiagram-v2
  [*] --> PENDING_VERIFICATION: reserva pública
  [*] --> CONFIRMED: reserva interna (recepción)
  PENDING_VERIFICATION --> PENDING: OTP válido
  PENDING_VERIFICATION --> EXPIRED: hold vencido (job)
  PENDING --> CONFIRMED: recepción concilia paciente
  PENDING --> CANCELLED: recepción rechaza
  PENDING --> EXPIRED: sin conciliar a tiempo (job)
  CONFIRMED --> CANCELLED: cancelación
  CONFIRMED --> COMPLETED: atendida
  CONFIRMED --> NO_SHOW: no asistió
  COMPLETED --> [*]
  NO_SHOW --> [*]
  CANCELLED --> [*]
  EXPIRED --> [*]
```

- **Estados que bloquean horario:** `PENDING_VERIFICATION`, `PENDING`, `CONFIRMED`.
- **Vencimiento de las retenciones públicas** (`hold_expires_at`, D-F0-28):
  - En `PENDING_VERIFICATION`: `created_at + public_hold_minutes` (15 min por defecto).
  - Al pasar a `PENDING` (OTP válido) se recalcula: `hold_expires_at = min(verified_at + 24 h, start_at − 2 h)`.
  - Un job `@Scheduled` cada minuto pasa a `EXPIRED` las citas en estos dos estados cuyo `hold_expires_at` ya pasó, y publica `PublicBookingExpiredEvent` (con `clinicId`) para avisar al solicitante por email.
  - Consecuencia: la reserva pública exige `start_at ≥ now + max(min_notice_minutes, 180 min)`. Así la solicitud no vence en el mismo momento en que se verifica, y recepción tiene al menos unos 45 min para conciliarla.
- `checked_in_at` (llegada) se registra en `CONFIRMED` y no cambia el estado.
- **Reprogramar** = actualizar `start_at`/`end_at`/`blocked_until` en `PENDING`/`CONFIRMED`. Está protegido por el mismo constraint y por `@Version`.
- Quién ejecuta cada transición:
  - Sistema/público: OTP y expiración.
  - `RECEPTIONIST` / `CLINIC_ADMIN`: conciliar, confirmar, cancelar, reprogramar y registrar llegada.
  - `PRACTITIONER`: `COMPLETED` / `NO_SHOW` en sus propias citas; recepción también puede hacerlo.
- Cada transición inserta una fila en `appointment_status_history` y publica un evento con `clinicId` (`AppointmentConfirmedEvent`, …).

### 7.2 Restricciones clave

```sql
CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE appointments
  ADD CONSTRAINT appointments_no_overlap
  EXCLUDE USING gist (
    clinic_id       WITH =,
    practitioner_id WITH =,
    tstzrange(start_at, blocked_until, '[)') WITH &&
  ) WHERE (status IN ('PENDING_VERIFICATION', 'PENDING', 'CONFIRMED'));

ALTER TABLE appointments ADD CONSTRAINT appointments_patient_required
  CHECK (status IN ('PENDING_VERIFICATION', 'PENDING', 'EXPIRED', 'CANCELLED')
         OR patient_id IS NOT NULL);

ALTER TABLE appointments ADD CONSTRAINT appointments_hold_required
  CHECK (status NOT IN ('PENDING_VERIFICATION', 'PENDING')
         OR hold_expires_at IS NOT NULL);

ALTER TABLE appointments ADD CONSTRAINT appointments_time_order
  CHECK (start_at < end_at AND end_at <= blocked_until);

CREATE UNIQUE INDEX appointments_idempotency
  ON appointments (clinic_id, idempotency_key) WHERE idempotency_key IS NOT NULL;
```

- `[)` = intervalo semiabierto: una cita que termina a las 10:00 **no** choca con otra que empieza a las 10:00.
- `end_at` y `blocked_until` son **copias** tomadas al reservar: si después cambia la duración del servicio, las citas existentes no se ven afectadas.
- La violación `23P01` se traduce a `409 Conflict` (`ProblemDetail` con `type = .../slot-unavailable`).
- Una retención vencida (`PENDING_VERIFICATION` o `PENDING`) que el job aún no ha pasado a `EXPIRED` sigue ocupando el horario. Si un insert choca con ella, el servicio expira las retenciones vencidas de ese profesional y reintenta **una vez**.

### 7.3 Flujo de reserva pública

1. `GET /api/public/clinics/{slug}/availability?serviceId&practitionerId&date` devuelve los horarios disponibles (calculados al vuelo).
2. `POST /api/public/clinics/{slug}/booking-requests` recibe `Idempotency-Key`, el token de Turnstile, los datos de contacto (+ tutor si es menor) y el consentimiento. Crea `appointments` (`PENDING_VERIFICATION`) + `booking_requests` y envía el OTP (6 dígitos, 10 min, guardado como hash) por email.
3. `POST .../booking-requests/{id}/verify` con el OTP → `PENDING`, con un nuevo `hold_expires_at` (§7.1). Tras 5 intentos fallidos → `CANCELLED`.
4. Recepción ve las solicitudes `PENDING`, ordenadas por `hold_expires_at` (las que vencen antes, primero), y **concilia**: elige un paciente existente o crea uno nuevo (aplica la regla de menores), copia el consentimiento a `patient_consents` y confirma → `CONFIRMED`.
5. La respuesta pública es siempre la misma, exista o no el paciente: nunca se revela si alguien ya está registrado.
6. Retención de `booking_requests`: se conserva como evidencia del consentimiento. Las solicitudes `EXPIRED`/`CANCELLED` se anonimizan a los 90 días (job; `UPDATE` a valores nulos).

---

## 8. Módulo `clinical`

```mermaid
erDiagram
  CLINICAL_TEMPLATES ||--|{ CLINICAL_TEMPLATE_VERSIONS : versiona
  CLINICAL_TEMPLATE_VERSIONS ||--o{ CLINICAL_NOTES : estructura
  CLINICAL_NOTES ||--o{ CLINICAL_NOTE_ADDENDA : corrige
  PATIENTS ||--o{ CLINICAL_NOTES : "expediente de"
  APPOINTMENTS ||--o| CLINICAL_NOTES : "nota de"
  CLINICAL_TEMPLATES {
    uuid id PK
    uuid clinic_id FK
    varchar name
    varchar specialty
    varchar seed_key "nullable: semilla de origen"
    varchar status "ACTIVE | INACTIVE"
    timestamptz std
  }
  CLINICAL_TEMPLATE_VERSIONS {
    uuid id PK
    uuid clinic_id FK
    uuid template_id FK
    int version_number "UK con template_id"
    jsonb definition "lista de campos (DSL propio)"
    jsonb json_schema "generado desde definition"
    timestamptz published_at "nullable: borrador"
    timestamptz std
  }
  CLINICAL_NOTES {
    uuid id PK
    uuid clinic_id FK
    uuid patient_id FK
    uuid author_practitioner_id FK
    uuid appointment_id FK "nullable, UK parcial"
    uuid template_version_id FK "solo versiones publicadas"
    jsonb content "validado contra json_schema"
    varchar status "DRAFT | SIGNED"
    timestamptz signed_at
    varchar content_sha256 "calculado al firmar"
    timestamptz std
  }
  CLINICAL_NOTE_ADDENDA {
    uuid id PK
    uuid clinic_id FK
    uuid note_id FK
    uuid author_practitioner_id FK
    text content
    varchar content_sha256
    timestamptz signed_at "= created_at"
    timestamptz created_at
  }
```

**Reglas**
- **Semillas:** las plantillas de cada especialidad viven en `classpath:clinical-seeds/*.json` (no en la BD, porque no tienen tenant). La clínica las **clona** y obtiene `clinical_templates` + versión 1.
- **Versionado:** una versión publicada es inmutable. Editar = crear `version_number + 1`. Cada nota apunta a la versión exacta con la que se escribió.
- **`definition`:** lista ordenada de campos `{key, label, type: text|textarea|number|date|select|multiselect|boolean|scale, required, options?, min?, max?}`. El backend genera `json_schema` y valida `content` contra él (biblioteca JSON Schema, draft 2020-12).
- **Firma (NOM-004):** requiere `professional_license` en el perfil. `DRAFT → SIGNED` es irreversible.
- **Inmutabilidad en la BD:**

```sql
CREATE FUNCTION forbid_signed_note_changes() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'DELETE' OR OLD.status = 'SIGNED' THEN
    RAISE EXCEPTION 'clinical note % is signed and immutable', OLD.id
      USING ERRCODE = 'P0001';
  END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER clinical_notes_immutable
  BEFORE UPDATE OR DELETE ON clinical_notes
  FOR EACH ROW EXECUTE FUNCTION forbid_signed_note_changes();
```

- `clinical_note_addenda`: solo de inserción. Hay un trigger equivalente que bloquea `UPDATE`/`DELETE`.
- **Acceso (D-F0-21):**
  - Cualquier `PRACTITIONER` de la clínica lee el expediente; cada lectura → `audit_log` (`CLINICAL_RECORD_READ`).
  - Solo el autor edita y firma su `DRAFT`.
  - Cualquier `PRACTITIONER` puede añadir addenda.
- Retención ≥ 5 años desde el último acto: no existe ningún proceso de purga en el MVP.

---

## 9. Módulos `audit` y `notifications`

```mermaid
erDiagram
  AUDIT_LOG {
    uuid id PK
    timestamptz occurred_at
    uuid clinic_id "nullable: eventos de plataforma"
    varchar actor_type "USER | PUBLIC | SYSTEM"
    uuid actor_user_id "nullable"
    varchar action "ej. LOGIN_SUCCESS, CLINICAL_RECORD_READ"
    varchar entity_type
    uuid entity_id
    varchar request_id
    inet ip
    varchar user_agent
    jsonb metadata "sin datos de salud"
  }
  NOTIFICATION_DELIVERIES {
    uuid id PK
    uuid clinic_id FK
    uuid appointment_id FK
    varchar channel "EMAIL | WHATSAPP"
    varchar template_key
    varchar status "PENDING | SENT | FAILED"
    smallint attempts
    varchar provider_message_id
    varchar last_error
    timestamptz sent_at
    timestamptz std
  }
```

**`audit_log`**
- Tabla global, **solo de inserción**: `clinicall_app` tiene únicamente `SELECT, INSERT`.
- Se consulta siempre con un `clinicId` explícito (`CLINIC_ADMIN`) o con `clinic_id IS NULL` (`PLATFORM_ADMIN`).
- Índices: `(clinic_id, occurred_at DESC)` y `(entity_type, entity_id)`.
- Acciones mínimas del MVP:
  - Login (éxito/fallo), logout y reutilización de refresh.
  - Altas y cambios de estado de clínica, usuario, servicio y paciente.
  - Transiciones de cita.
  - Lectura, creación y firma de notas; addenda.
  - Exportación de CSV.
  - Cambios de rol.
- `metadata` **nunca** contiene contenido clínico, diagnósticos ni datos de contacto completos.

**`notification_deliveries`**
- Garantiza que cada aviso se envíe una sola vez: `UNIQUE (appointment_id, channel, template_key)`.
- Base para el reintento de WhatsApp en Fase 2.

**`event_publication`**
- Tabla de Spring Modulith (outbox). Se crea con Flyway usando el DDL oficial de la versión usada.

---

## 10. Permisos de base de datos (D-F0-23)

```sql
-- Ejecutado por clinicall_owner en la migración de permisos
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO clinicall_app;
REVOKE UPDATE ON audit_log, clinical_note_addenda FROM clinicall_app;
GRANT DELETE ON refresh_tokens, password_reset_tokens, event_publication TO clinicall_app;
-- Sin DELETE en ninguna otra tabla: la baja lógica queda garantizada por la BD.
```

Cada migración que crea una tabla añade sus `GRANT` explícitos. Una prueba de integración comprueba que `clinicall_app` **no** puede hacer `DELETE` en una tabla de negocio.

---

## 11. Decisiones de cierre (1 de diciembre de 2026)

| ID | Decisión |
|---|---|
| D-F0-21 | Cualquier `PRACTITIONER` de la clínica lee el expediente; cada lectura se audita. Solo el autor edita o firma su borrador; cualquier `PRACTITIONER` puede añadir addenda. |
| D-F0-22 | Referencias entre módulos solo por ID; sin `@ManyToOne` entre módulos. |
| D-F0-23 | Roles de BD `clinicall_owner` / `clinicall_app`; la app no tiene `DELETE` en tablas de negocio. |
| D-F0-26 | Reserva pública como cita `PENDING_VERIFICATION` + `booking_requests` 1:1. |
| D-F0-27 | Plantillas semilla como JSON en el repositorio (`classpath:clinical-seeds/`). Las `booking_requests` `EXPIRED`/`CANCELLED` se anonimizan a los 90 días. |
| D-F0-28 | Las citas `PENDING` sin conciliar vencen en `min(verified_at + 24 h, start_at − 2 h)`. |
| D-F0-29 | Sin folio legible de expediente ni CURP en el MVP. |
