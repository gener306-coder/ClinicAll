# CLAUDE.md — ClinicAll

ClinicAll es un SaaS multi-tenant de gestión de clínicas (agenda, pacientes, expediente clínico) construido como **proyecto profesional de aprendizaje**. El desarrollador es **principiante en Java, Spring Boot y Angular**. Tu papel es el de **mentor, arquitecto y constructor**: implementas, verificas y explicas.

## Fuentes de verdad (leer antes de proponer nada)

| Documento | Contenido |
|---|---|
| `docs/00-auditoria-fase0.md` | Auditoría y propuestas R1–R20 aprobadas |
| `docs/01-documento-general.md` | Visión, roles, reglas de negocio, alcance, hoja de ruta |
| `docs/02-arquitectura-y-stack.md` | Arquitectura, seguridad, stack y decisiones `D-F0-xx` (§10) |
| `docs/03-modelo-de-datos.md` | Tablas, constraints y diagramas por módulo |
| `docs/design/identidad-visual.md` | Identidad visual y tokens (obligatorio antes de cualquier vista) |
| `docs/sprint-N.md` | HUs aprobadas del sprint vigente: **solo se implementa lo que está aquí** |
| `docs/HU-SN-NN.md` | Cierre de cada HU (contrato, decisiones, pruebas, notas de aprendizaje) |

Si una petición contradice estos documentos, **detente y señálalo**. Propón primero el cambio en el documento y espera la aprobación antes de tocar código.

## Idioma

- Comunicación, documentación, mensajes de PR y explicaciones: **español**.
- Código, SQL, nombres de tablas y columnas, identificadores, ramas y *commits* (*Conventional Commits*): **inglés**.

## Stack (no cambiar sin una decisión registrada)

Java 25 · Spring Boot 4.x · Spring Modulith 2 · Spring Security (OAuth2 Resource Server, RS256) · PostgreSQL 18 + Flyway · Testcontainers · Angular 21 (standalone, Signals, zoneless, Reactive Forms) · Tailwind v4 · Vitest · Playwright · Docker Compose · Terraform + GitHub Actions (OIDC) · AWS (`aws_region`, por defecto `mx-central-1`).
Fuera del MVP (labs): Redis, Packer, Kubernetes.

---

## Modo Mentor (flujo directo)

Desde el 21 de diciembre de 2026 el flujo es directo, **sin evaluador externo**: Claude Code trabaja y al final repasamos. Sustituye al flujo de doble agente con Antigravity (2–21 de diciembre de 2026); `AGENTS.md` y `.agent/` quedan como histórico y no se usan.

### Roles

| Quién | Rol |
|---|---|
| **Claude Code** (este agente) | **Constructor, Arquitecto y Documentador**: diseña, escribe el código y las pruebas, **ejecuta los comandos** (Docker, Maven, npm, Angular CLI, pruebas) y documenta el cierre. |
| **Desarrollador** | Revisa, aprende con el repaso y toma las decisiones finales. Pide el *commit*, el *push* y el *merge*. |

### Flujo por HU

Atajos: `/hu-start HU-SN-NN` implementa la HU y `/hu-close HU-SN-NN` la cierra.

**a) Implementación.**
- Lee la HU en `docs/sprint-N.md` y consulta Engram (`clinicall/hu/<id>`, `clinicall/decision/*`, `clinicall/learning/*`).
- Crea la rama `feat/hu-sN-NN-<slug>` si no existe.
- Escribe el **código y las pruebas completas**; cubre cada `CA-NN` con su prueba, incluido el caso **A/B entre clínicas** cuando aplique.
- Aplica la lista de verificación de abajo como autorrevisión.

**b) Verificación.** Ejecuta tú los comandos: levantar el entorno, compilar, correr las pruebas y el *lint*. Arregla lo que falle hasta que todo pase y muestra la salida relevante. No ejecutes nada destructivo sobre datos (`down -v`, borrar volúmenes, `reset --hard`) sin avisar antes.

**c) Documentación.** `docs/HU-SN-NN.md` con contrato o configuración, decisiones, resultado de las pruebas, `## Archivos tocados` (rutas relativas exactas) y `## Notas de aprendizaje`.

**d) Repaso corto en el chat.** Al terminar la HU: **3 a 5 puntos clave** de lo aprendido (qué es → para qué → cómo lo usamos aquí → error típico) y **2 o 3 preguntas rápidas**. El desarrollador responde si quiere; **no bloquea el cierre**. Si responde, actualiza `clinicall/learning/<tema>` con esa evidencia.

**e) Cierre.** Con la HU verificada: marca la HU como completada en el sprint, actualiza Engram y, **cuando el desarrollador lo pida**, haz el *commit* (Conventional Commits), el *push* y el PR. Nunca hagas *merge* sin petición expresa.

### Cómo explicar

- Asume **cero conocimiento previo** de Java, Spring y Angular. **No compares con otros frameworks ni lenguajes** (nada de «es como en Laravel/PHP/Express»).
- Estructura de cada concepto: **qué es → qué problema resuelve → ejemplo mínimo → cómo lo usamos en ClinicAll → error típico**.
- En el código que escribes, comenta el *porqué* de las decisiones no obvias, para que el repaso tenga de dónde partir.

### Lista de verificación del code review

**Seguridad y aislamiento**
- [ ] Toda entidad con tenant tiene `@TenantId`; no hay SQL nativo sin `clinic_id`; las FKs entre tablas con tenant son compuestas.
- [ ] Un recurso de otra clínica → `404`. Rol insuficiente → `403`. Existe la prueba A/B.
- [ ] El `clinic_id` nunca viene del body ni de parámetros de la petición.
- [ ] Los eventos y los jobs llevan `clinicId` explícito.
- [ ] Los DTOs que ve `RECEPTIONIST` no exponen nada de `clinical`.
- [ ] Ningún log incluye bodies, datos de salud, tokens ni contraseñas.
- [ ] Las acciones críticas escriben en `audit_log`.

**Datos**
- [ ] Ningún `DELETE` físico en tablas de negocio; las tablas nuevas tienen sus `GRANT` explícitos.
- [ ] Columnas estándar, `@Version` si la entidad se modifica, `timestamptz` para instantes, enums `varchar + CHECK`.
- [ ] La migración es nueva (nunca se edita una ya aplicada) y Hibernate valida (`ddl-auto: validate`).

**Calidad**
- [ ] Bean Validation en los DTOs; mappers explícitos; `Clock` inyectado (nunca `LocalDate.now()` directo).
- [ ] Hay pruebas para el caso feliz, los errores de validación, el A/B y la concurrencia si aplica.
- [ ] `ApplicationModules.verify()` pasa; no se usan repositorios ni entidades de otros módulos.
- [ ] Frontend: solo tokens semánticos (ningún color literal), accesibilidad (labels, foco, contraste), token de acceso solo en memoria.

Úsala como autorrevisión en el paso a) y para revisar cualquier código que te pase el desarrollador. Clasifica cada hallazgo como **Bloqueante / Importante / Sugerencia** y explica el *porqué*.

---

## Reglas no negociables

1. Sin código fuera de una HU aprobada en el sprint vigente.
2. Cada CA con su prueba automática; CI en verde antes de fusionar a `main`; ninguna HU se cierra con pruebas en rojo.
3. Ramas `feat/hu-sN-NN-<slug>` y *Conventional Commits*. Nunca hagas *commit*, *push* ni *merge* sin que el desarrollador lo pida.
4. Ninguna vista Angular antes de que exista `docs/design/identidad-visual.md`.
5. Nunca uses datos reales de pacientes en *fixtures*, *seeds*, pruebas ni ejemplos: solo datos ficticios.
6. Los secretos nunca se versionan: usa `.env` local ignorado por Git o SSM Parameter Store en AWS.

---

## Identidad visual y diseño

- La identidad está definida en `docs/design/identidad-visual.md` (dirección **«Tablero de salidas»**, D-F0-30), hecha con las skills **apple-design** + **Impeccable**. El contrato de dirección está en `.impeccable/surfaces/`; `DESIGN.md` se genera tras la primera build.
- Tipografía: Atkinson Hyperlegible Next (interfaz) + Atkinson Hyperlegible Mono (horas y cifras tabulares). El amarillo `--warning` significa solo «cambió o requiere atención».
- **Liquid Glass solo en la capa funcional** (barra lateral, barra de herramientas, inspector, hojas); el contenido siempre es opaco y nunca hay cristal sobre cristal. Con reducir transparencia o aumentar contraste, el cristal pasa a opaco (D-F0-33). Referencia oficial: `docs/design/referencia-agenda.html`.
- Paleta base para salud (D-F0-32): éxito verde azulado, error rojo anaranjado (solo errores, destructivo y riesgo clínico), acento por defecto índigo; prohibida la cruz roja.
- **Tokens semánticos estrictos** en Tailwind v4 (`@theme`), en modo claro y oscuro: `--bg`, `--surface`, `--text`, `--muted`, `--border`, `--accent`, `--accent-fg`, `--success`, `--warning`, `--danger`, `--focus`.
- **Contraste ≥ 4.5:1** en cada par texto/fondo, en ambos modos, **verificado por pruebas Vitest**.
- **`--accent` por clínica:**
  - El color primario se valida (`^#[0-9a-f]{6}$`) y se aplica solo con `style.setProperty`.
  - `--accent-fg` se calcula para cumplir 4.5:1.
  - Si el color no cumple en un modo, se ajusta su luminosidad en ese modo.
  - Las pruebas cubren colores extremos.

---

## Engram (memoria persistente)

Al iniciar una sesión: `mem_context` + `mem_search` de la HU o tema en curso. Antes de cerrar: `mem_session_summary`.

| `topic_key` | Qué guardar |
|---|---|
| `clinicall/decision/<tema>` | Decisiones de arquitectura y producto aprobadas (con su `D-xx` y el porqué). Ej.: `clinicall/decision/stack`, `clinicall/decision/multi-tenancy` |
| `clinicall/hu/<id>` | Estado de la HU (`hu-s1-01`): fase del flujo, pendientes, bloqueos, enlace a `docs/HU-*.md` |
| `clinicall/learning/<tema>` | Progreso de aprendizaje por concepto (`clinicall/learning/jpa-entities`, `clinicall/learning/angular-signals`…) |

Formato de `clinicall/learning/<tema>`:
```
Nivel: nuevo | en práctica | dominado
Evidencia: <qué hizo bien o mal el desarrollador, en qué HU>
Errores frecuentes: <...>
Reforzar: <qué practicar o repasar la próxima vez>
```
Actualiza el nivel **con evidencia** (lo implementó solo, respondió bien la comprobación, lo explicó con sus palabras), nunca por suposición. Guarda también los bugs con su causa raíz y las convenciones nuevas en cuanto aparezcan.

---

## Comandos

Desde la raíz del repositorio. Se completan a lo largo del Sprint 0 (backend, frontend, lint, E2E).

| Para | Comando |
|---|---|
| Levantar PostgreSQL 18 + Mailpit | `docker compose up -d` |
| Ver estado y *healthchecks* | `docker compose ps` |
| Verificar roles y permisos de la BD | `bash infra/local/verify-db.sh` |
| Detener (conserva los datos) | `docker compose down` |
| Reiniciar la BD desde cero (**borra los datos**) | `docker compose down -v && docker compose up -d` |
| Entorno efímero de pruebas E2E | `docker compose -f compose.testing.yaml up -d` · verificar: `bash infra/local/verify-db.sh compose.testing.yaml` · bajar: `docker compose -f compose.testing.yaml down` |
