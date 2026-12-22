# Sprint 0 — Cimientos

**Estado:** Aprobado el 1 de diciembre de 2026 (D1–D10 sin cambios, con dos notas operativas incorporadas en HU-S0-03 CA-11 y HU-S0-07)
**Fecha de redacción:** 1 de diciembre de 2026
**Duración estimada:** 2–3 semanas al ritmo de aprendizaje (sin fecha comprometida)
**Fuentes:** `docs/01` §8, `docs/02` (D-F0-01 a D-F0-33), `docs/03` §2 y §10, `docs/design/identidad-visual.md`, `CLAUDE.md`

---

## 1. Objetivo

Dejar listo un **monorepo que arranca, se prueba y se valida solo**:
- PostgreSQL 18 y Mailpit en Docker.
- Backend Spring Boot 4 / Java 25 con Modulith, Flyway y los dos roles de base de datos.
- Frontend Angular 21 con el sistema de diseño (tokens, cristal, pruebas de contraste y daltonismo) y el **armazón visual de la agenda** con datos ficticios.
- CI en GitHub Actions que bloquea cualquier PR en rojo.

Al terminar, el Sprint 1 puede empezar a escribir lógica de negocio sin tocar infraestructura.

**Sin lógica de negocio:** este sprint no tiene usuarios, clínicas, citas reales ni autenticación (ver §4).

---

## 2. Decisiones del sprint

| ID | Decisión | Por qué |
|---|---|---|
| D1 | **Monorepo** con `backend/`, `frontend/`, `infra/` (vacío hasta el Sprint 6) y `docs/` | Un solo PR puede cambiar contrato y vista; una sola CI. |
| D2 | **Maven** con *wrapper* (`./mvnw`) para el backend | Su `pom.xml` declarativo es más fácil de leer para un principiante y es la opción más documentada en Spring. |
| D3 | **Node 24 LTS + npm**, Angular CLI 21 | Versión LTS vigente; npm evita otra herramienta que aprender. |
| D4 | **Java 25 (Eclipse Temurin)**, instalado con SDKMAN; Docker Engine + Compose v2 | Mismas versiones en local y CI. |
| D5 | **Formato automático:** Spotless (Palantir Java Format) en backend; Prettier + ESLint (`angular-eslint`) en frontend | Las revisiones discuten diseño, no espacios. |
| D6 | **Puertos locales:** backend 8080 · frontend 4200 · PostgreSQL 5432 · Mailpit SMTP 1025 / web 8025 | Convención fija para la documentación y los scripts. |
| D7 | **Git:** `main` protegida; ramas `feat/hu-s0-NN-<slug>`; *squash merge*; plantilla de PR con la lista de revisión de `CLAUDE.md` | Historial limpio y revisión obligatoria. |
| D8 | **Roles de BD (D-F0-23):** en local, un script de inicialización de Docker crea `clinicall_owner` y `clinicall_app`. Flyway migra como *owner*; `ALTER DEFAULT PRIVILEGES` da `SELECT, INSERT, UPDATE` a *app* y nunca `DELETE` por defecto | La regla de baja lógica queda garantizada desde la primera tabla. |
| D9 | **Fuentes autoalojadas:** WOFF2 de Atkinson Hyperlegible Next y Mono en `frontend/src/assets/fonts/`, con su licencia SIL OFL | Sin dependencia de Google Fonts en producción (`identidad-visual.md` §5). |
| D10 | **El armazón de la agenda usa datos ficticios** desde un archivo de *fixtures* en el frontend, sin llamadas al backend (salvo `health`) | Permite construir y revisar la vista de referencia sin adelantar los Sprints 1–4. |

---

## 3. Alcance

- Repositorio, convenciones y documentación de arranque.
- Docker Compose local y de pruebas.
- Esqueleto backend: módulos vacíos, Flyway, *health*, errores `ProblemDetail`, OpenAPI local, pruebas base.
- Esqueleto frontend: Angular 21 *zoneless*, Tailwind v4 con los tokens y el material de cristal, fuentes, *lint* de colores.
- Pruebas automáticas de contraste y de daltonismo.
- Armazón visual de la agenda (barra lateral, barra de herramientas, lista e inspector) con datos ficticios, revisado con Impeccable y apple-design, y generación de `DESIGN.md`.
- CI en GitHub Actions y Dependabot.

## 4. Fuera de alcance

- Autenticación, JWT, usuarios, roles, `TenantContext` y `@TenantId` (Sprint 1).
- Cualquier tabla de negocio: solo existe la migración base de extensiones y permisos.
- Personalización del color de clínica, `deriveAccent` y sugerencias desde el logo (Sprint 2).
- Reserva pública, agenda real y «cambio encendido» funcional (Sprint 4). En este sprint solo es visual.
- Infraestructura AWS y Terraform (Sprint 6).

---

## 5. Historias de usuario

> Formato: *Como … quiero … para …*. Cada criterio de aceptación (CA) es verificable.
>
> **Flujo directo (desde el 21 de diciembre de 2026, `CLAUDE.md` › Modo Mentor):** Claude Code escribe el código y las pruebas de todas las tareas, ejecuta los comandos y verifica; al final hay un repaso corto en el chat. El desarrollador revisa, decide y pide el *commit*, el PR y el *merge*. Sustituye al flujo de doble agente con Antigravity (2–21 de diciembre). Las etiquetas **[Dev]** / **[Claude]** de las tareas quedan como referencia histórica: hoy **[Dev]** solo marca lo que requiere una acción del desarrollador en GitHub o una decisión suya.

### HU-S0-01 · Repositorio y convenciones ✅ Completada

> Cerrada el 2 de diciembre de 2026 con `VEREDICTO: APROBADO` (Antigravity). Detalle: [`docs/HU-S0-01.md`](HU-S0-01.md).

*Como desarrollador quiero un repositorio con estructura y reglas claras para trabajar siempre de la misma forma.*

**Conceptos nuevos:** Git (ramas, *commits*, PR), *Conventional Commits*, monorepo.

| CA | Criterio |
|---|---|
| CA-01 | Existen `backend/`, `frontend/`, `infra/` (con `README.md` de marcador) y `docs/` en la raíz. |
| CA-02 | `README.md` explica requisitos (Java 25, Node 24, Docker), cómo levantar todo en ≤ 5 comandos y dónde están los documentos. |
| CA-03 | `.gitignore` excluye `target/`, `node_modules/`, `dist/`, `.env`, `.impeccable/mocks/`, `.impeccable/review/` y archivos del IDE. `.env.example` lista las variables sin valores secretos. |
| CA-04 | `.editorconfig` fija UTF-8, LF y la indentación por tipo de archivo. |
| CA-05 | `.github/pull_request_template.md` incluye la lista de revisión de `CLAUDE.md` (seguridad, datos, calidad, frontend). |
| CA-06 | El repositorio existe en GitHub con `main` protegida: PR obligatorio, CI en verde obligatoria y sin *push* directo. El *check* de CI obligatorio se activa en HU-S0-07 (CA-05), cuando exista el primer *workflow*. |

**Tareas:**
- T-S0-01 [Dev] `git init`, primer *commit* y repositorio remoto **público** (decisión del 2 de diciembre de 2026: la protección de ramas no está disponible en repositorios privados de cuentas gratuitas; el repositorio no contiene secretos ni datos reales). Los commits usan el correo *noreply* de GitHub.
- T-S0-02 [Claude] `.gitignore`, `.editorconfig`, `.env.example` y plantilla de PR.
- T-S0-03 [Dev] `README.md` de arranque (Claude revisa).
- T-S0-04 [Dev] Protección de `main` en GitHub (Claude guía).

### HU-S0-02 · Entorno local con Docker Compose ✅ Completada

> Verificada el 21 de diciembre de 2026 (CA-01 a CA-06 en verde; `verify-db.sh` 9/9 en desarrollo y pruebas). Detalle: [`docs/HU-S0-02.md`](HU-S0-02.md).

*Como desarrollador quiero levantar la base de datos y el correo de pruebas con un comando para no instalar nada más en mi máquina.*

**Conceptos nuevos:** contenedores, imágenes, volúmenes, `docker compose`, roles y privilegios de PostgreSQL.

| CA | Criterio |
|---|---|
| CA-01 | `docker compose up -d` levanta `postgres:18` y Mailpit con *healthchecks* en verde. |
| CA-02 | El script de inicialización crea la base `clinicall` y los roles `clinicall_owner` (dueño del esquema) y `clinicall_app` (sin privilegios de DDL). |
| CA-03 | Conectado como `clinicall_app`, `CREATE TABLE` falla con permiso denegado. |
| CA-04 | La interfaz de Mailpit responde en `http://localhost:8025`. |
| CA-05 | `compose.testing.yaml` existe para E2E (base efímera, sin volumen persistente). |
| CA-06 | Las credenciales salen de `.env` (ignorado); `.env.example` documenta cada una. |

**Tareas:**
- T-S0-05 [Claude] `compose.yaml` y `compose.testing.yaml`.
- T-S0-06 [Claude] Script `infra/local/db-init/01-roles.sh` (shell y no `.sql`, para leer las contraseñas del entorno sin escribirlas en el repositorio; aprobado el 8 de diciembre de 2026).
- T-S0-07 [Claude] Ejecutar la verificación automática `infra/local/verify-db.sh` (CA-02, CA-03 y privilegios por defecto de D-F0-23) y anotar el resultado en el cierre de la HU.

### HU-S0-03 · Esqueleto del backend

*Como desarrollador quiero un backend que arranque, migre la base y verifique sus límites de módulos para construir encima con seguridad.*

**Conceptos nuevos:** proyecto Maven, Spring Boot (arranque, perfiles, `application.yml`), Spring Modulith, Flyway, Actuator, `@RestControllerAdvice` y `ProblemDetail`, Testcontainers, JUnit.

| CA | Criterio |
|---|---|
| CA-01 | `./mvnw verify` compila y pasa las pruebas con Java 25 y Spring Boot 4.x. |
| CA-02 | Existen los paquetes `com.clinicall.{shared,tenant,auth,catalog,patients,scheduling,clinical,notifications,audit}` con su `package-info.java`, y una prueba con `ApplicationModules.of(...).verify()` pasa. |
| CA-03 | Flyway aplica `V1__baseline.sql` (`CREATE EXTENSION btree_gist`, permisos por defecto para `clinicall_app`) **con el rol owner**, y la aplicación se conecta en tiempo de ejecución **con el rol app**. `spring.jpa.hibernate.ddl-auto=validate`. |
| CA-04 | `GET /actuator/health` responde `200 {"status":"UP"}` e incluye la base de datos. Ningún otro endpoint de Actuator queda expuesto. |
| CA-05 | Un endpoint inexistente responde `404` con cuerpo `ProblemDetail` (RFC 9457) y `Content-Type: application/problem+json`, sin traza de pila. |
| CA-06 | Las respuestas bajo `/api/**` llevan `Cache-Control: no-store, private` (filtro global). |
| CA-07 | Swagger UI está disponible solo con el perfil `local`; con el perfil por defecto, `/swagger-ui` responde `404`. |
| CA-08 | Una prueba de integración con Testcontainers (`postgres:18`) arranca el contexto y comprueba CA-03 y CA-04. Hay una clase base reutilizable para las HUs siguientes. |
| CA-09 | **Espiga técnica documentada en el cierre:** se confirma si Hibernate 7 soporta `@UuidGenerator(style = VERSION_7)`; si no, se documenta la alternativa (generador propio o `DEFAULT uuidv7()`). También se confirman la versión de springdoc compatible con Boot 4 y el DDL de `event_publication` de Modulith 2. |
| CA-10 | `./mvnw spotless:check` pasa; los logs no imprimen cuerpos de petición. |
| CA-11 | **Las pruebas de integración usan el rol restringido.** La clase base de Testcontainers ejecuta el script de roles y conecta la aplicación como `clinicall_app`, nunca como superusuario (Flyway sigue migrando como *owner*). Una prueba crea una tabla temporal de verificación como *owner* y comprueba que `clinicall_app` puede hacer `SELECT/INSERT/UPDATE` pero que su `DELETE` falla con permiso denegado (D-F0-23). |

**Tareas:**
- T-S0-08 [Claude] Proyecto desde Spring Initializr (Web, Actuator, Validation, Data JPA, PostgreSQL, Flyway, Modulith, Testcontainers) + `pom.xml` con Spotless.
- T-S0-09 [Claude] `application.yml` por perfiles (`local`, `test`, por defecto) con las dos credenciales de BD.
- T-S0-10 [Dev] Paquetes de módulos y la prueba `verify()`.
- T-S0-11 [Dev] `V1__baseline.sql` (Claude revisa los privilegios).
- T-S0-12 [Dev] `GlobalExceptionHandler` con `ProblemDetail` y el filtro de `Cache-Control`.
- T-S0-13 [Dev] Prueba base con Testcontainers (conectada como `clinicall_app`) y pruebas de CA-04 a CA-07 y CA-11.
- T-S0-14 [Dev] Espiga de CA-09 y registro del resultado en `docs/HU-S0-03.md`.

### HU-S0-04 · Esqueleto del frontend con el sistema de diseño

*Como desarrollador quiero un frontend que ya use los tokens, las fuentes y el cristal definidos para que ninguna vista pueda salirse del sistema.*

**Conceptos nuevos:** Angular CLI, componentes *standalone*, Signals, *zoneless*, enrutador, Tailwind v4 (`@theme`), variables CSS, ESLint.

| CA | Criterio |
|---|---|
| CA-01 | `npm run build` y `npm test` (Vitest) pasan con Angular 21, *zoneless* y componentes *standalone*. |
| CA-02 | `src/styles/tokens.css` contiene **exactamente** los valores de `identidad-visual.md` §3.1 y §3.4 para claro y oscuro, más `prefers-contrast: more` y `prefers-reduced-transparency: reduce`, mapeados a Tailwind con `@theme inline`. |
| CA-03 | La apariencia sigue `prefers-color-scheme`. Existe un servicio de apariencia (Sistema / Claro / Oscuro / Reducir transparencia) que escribe `data-theme` y `data-transparency`, sin interfaz todavía. |
| CA-04 | Atkinson Hyperlegible Next y Mono se sirven desde `assets/fonts` con `font-display: swap`; la carga no hace peticiones a dominios externos. |
| CA-05 | Una regla de ESLint (o Stylelint) **falla** si un componente usa clases de la paleta por defecto de Tailwind (`bg-blue-500`, `text-gray-*`…) o colores literales (`#…`, `rgb(…)`) fuera de `tokens.css`. |
| CA-06 | `npm run lint` y `npm run format:check` pasan. |
| CA-07 | Ningún archivo usa el emblema de la cruz roja (comprobación manual en la revisión, D-F0-32 C6). |

**Tareas:**
- T-S0-15 [Claude] Proyecto Angular 21 (*zoneless*, Vitest, ESLint, Prettier) y configuración de Tailwind v4.
- T-S0-16 [Dev] `tokens.css` a partir de §3.1 y §3.4 (Claude explica variables CSS, cascada y `@media`).
- T-S0-17 [Dev] Servicio de apariencia con Signals.
- T-S0-18 [Claude] Fuentes autoalojadas y licencia.
- T-S0-19 [Claude] Regla de *lint* de colores, con una prueba que demuestre que falla ante `bg-blue-500`.

### HU-S0-05 · Pruebas automáticas del sistema de color

*Como responsable de accesibilidad quiero que el CI falle si un cambio de color rompe el contraste o la distinción con daltonismo para no depender de revisiones manuales.*

**Conceptos nuevos:** pruebas unitarias con Vitest, funciones puras en TypeScript, luminancia relativa, espacio OKLab.

| CA | Criterio |
|---|---|
| CA-01 | Una prueba lee los tokens de `tokens.css` (sin duplicarlos a mano) para los dos modos. |
| CA-02 | **Contraste:** verifica todos los pares de `identidad-visual.md` §3.1 con su mínimo (7:1 texto principal, 4.5:1 resto del texto, 3:1 bordes y foco). |
| CA-03 | **Daltonismo:** simula protanopia, deuteranopia y tritanopia (matrices de Machado 2009) y exige ΔE OKLab ×100 ≥ 10 en el peor caso entre `--success`, `--danger` y `--warning`, y ≥ 9 entre el `--accent` por defecto y esos tres (§3.3). |
| CA-04 | **Cristal:** verifica `--text`, `--muted` y `--accent-text` sobre la composición de `--glass` y `--glass-thick` encima de la bruma máxima, con ≥ 4.5:1 (§3.4). |
| CA-05 | Cambiar a propósito `--muted` a `#9AA0A6` hace fallar la prueba con un mensaje que nombra el par y el valor obtenido. |
| CA-06 | Los valores esperados coinciden con los publicados en `identidad-visual.md` (tolerancia ± 0.05). |

**Tareas:**
- T-S0-20 [Dev] Funciones puras `contrastRatio`, `simulateCvd` y `deltaEOklab` (Claude explica las fórmulas y da un ejemplo análogo fuera del dominio).
- T-S0-21 [Dev] Lector de tokens desde `tokens.css`.
- T-S0-22 [Dev] Suites de CA-02 a CA-05.

### HU-S0-06 · Armazón visual de la agenda (datos ficticios)

*Como recepcionista quiero ver la agenda del día en la estructura definitiva para validar la identidad visual antes de conectar datos reales.*

**Conceptos nuevos:** componentes y *templates*, `input()`/`output()`, control de flujo (`@for`, `@if`), CSS de componente, accesibilidad en Angular (roles, `aria-*`, foco), pruebas de componente.

| CA | Criterio |
|---|---|
| CA-01 | La ruta `/agenda` muestra los tres paneles de `identidad-visual.md` §7: barra lateral de cristal, barra de herramientas de cristal, lista agrupada opaca e inspector de cristal. Coincide con `docs/design/referencia-agenda.html` a 1440 × 900. |
| CA-02 | Los datos salen de `agenda.fixtures.ts`: pacientes ficticios, con al menos un ejemplo de **cada** estado de §3.2, dos filas con «cambio encendido» y una seleccionada. |
| CA-03 | Cada chip de estado combina texto, forma y color según §3.2 («No asistió» neutro con ⊘). Ningún estado depende solo del color. |
| CA-04 | **Teclado:** las filas se recorren con ↑/↓, Enter abre la cita en el inspector y Esc cierra el inspector cuando flota. El foco es visible (3 px) y no salta solo. La fila seleccionada lleva `aria-selected="true"`. |
| CA-05 | «Marcar visto» y «Marcar todos como vistos» apagan el resaltado en la vista (estado local con Signals) y lo anuncian en una región `aria-live="polite"`. |
| CA-06 | **Disposición:** por debajo de 1360 px el inspector flota como hoja; por debajo de 1024 px la barra lateral se pliega a iconos con etiqueta accesible. No hay desbordamiento horizontal a 1024 px ni a 1440 px. |
| CA-07 | **Material:** con reducir transparencia o aumentar contraste, el cristal se vuelve opaco. Ningún contenido usa cristal y no hay cristal sobre cristal. |
| CA-08 | **Movimiento:** con `prefers-reduced-motion: reduce` no hay transiciones de desplazamiento. |
| CA-09 | Pruebas de componente para CA-03, CA-04 y CA-05. |
| CA-10 | **Revisión de diseño cerrada:** detector de Impeccable sin hallazgos abiertos; *finish reviewer* de Impeccable con veredicto `ship`; revisión apple-design sin hallazgos críticos ni altos; `DESIGN.md` y `.impeccable/design.json` generados por el *documenter*. |
| CA-11 | **Rendimiento del cristal:** al desplazar la lista en un equipo modesto de referencia (o con la CPU limitada ×4 en DevTools) se mantienen ≥ 50 fps. Si no, el modo opaco queda por defecto y se registra la decisión. |

**Tareas:**
- T-S0-23 [Dev] Componentes `AppShell`, `Sidebar`, `Toolbar`, `AgendaList`, `StatusChip`, `AppointmentPass` e `Inspector`.
- T-S0-24 [Dev] *Fixtures* tipadas (interfaz `AppointmentView` alineada con los estados de `docs/03` §7.1).
- T-S0-25 [Dev] Navegación por teclado y región `aria-live`.
- T-S0-26 [Dev] Puntos de quiebre de CA-06.
- T-S0-27 [Dev] Pruebas de componente.
- T-S0-28 [Claude] Revisión de Impeccable (capturas, *finish reviewer*, *documenter*) y de apple-design; el desarrollador corrige los hallazgos.
- T-S0-29 [Dev] Medición de rendimiento de CA-11 y nota en el cierre.

### HU-S0-07 · Integración continua

*Como equipo queremos que cada PR se compile y pruebe automáticamente para que `main` esté siempre en verde.*

**Conceptos nuevos:** GitHub Actions (*workflows*, *jobs*, caché), *checks* obligatorios, Dependabot, pruebas E2E con Playwright.

| CA | Criterio |
|---|---|
| CA-01 | El *workflow* `ci.yml` se ejecuta en cada PR y en `main`, con dos *jobs* en paralelo: **backend** (`./mvnw verify` + Spotless) y **frontend** (`lint`, `format:check`, `test`, `build`). |
| CA-02 | Las pruebas con Testcontainers corren en el *runner* de GitHub. |
| CA-03 | Un *job* **e2e** levanta el frontend y ejecuta una prueba *smoke* de Playwright sobre `/agenda`: la vista carga, se ve la fila seleccionada y Enter sobre una fila actualiza el inspector. |
| CA-04 | Hay caché de dependencias de Maven y npm; con caché, la CI completa tarda ≤ 10 min. |
| CA-05 | Los tres *jobs* son *checks* obligatorios para fusionar a `main`. |
| CA-06 | Dependabot propone actualizaciones semanales de Maven, npm y GitHub Actions. |
| CA-07 | Ningún secreto en el repositorio ni en los logs de CI. Este sprint no usa secretos de AWS. |

**Tareas:**
- T-S0-30 [Claude] `ci.yml` con caché y los *jobs* `backend` y `frontend` (explicando cada paso), en cuanto existan las primeras pruebas.
- T-S0-30b [Claude] Añadir el *job* `e2e` a `ci.yml` al terminar HU-S0-06.
- T-S0-31 [Dev] Prueba *smoke* de Playwright.
- T-S0-32 [Claude] `dependabot.yml`.
- T-S0-33 [Dev] Marcar los *checks* como obligatorios en la protección de `main`.

---

## 6. Orden sugerido

```
HU-S0-01 ──▶ HU-S0-02 ──▶ HU-S0-03 ──┐
        └──▶ HU-S0-04 ──▶ HU-S0-05 ──┼──▶ HU-S0-07
                         └──▶ HU-S0-06 ┘
```

HU-S0-01 va primero. HU-S0-02/03 (backend) y HU-S0-04/05 (frontend) pueden avanzar en paralelo. HU-S0-06 necesita los tokens de HU-S0-04.

**HU-S0-07 se construye en dos etapas:**
1. **CI base:** los *jobs* `backend` y `frontend` (CA-01, CA-02, CA-04, CA-06, CA-07) entran **en cuanto existan las primeras pruebas**, al terminar HU-S0-03 y HU-S0-04 respectivamente, y se marcan como *checks* obligatorios (CA-05).
2. **E2E:** el *job* de Playwright (CA-03) se añade **al terminar HU-S0-06**, y entonces se suma a los *checks* obligatorios.

---

## 7. Definición de terminado (aplica a cada HU)

- [ ] Todos los CA verificados y con su prueba automática, salvo los marcados como manuales.
- [ ] CI en verde y PR revisado con la lista de `CLAUDE.md` (sin hallazgos bloqueantes).
- [ ] `docs/HU-S0-NN.md` con contrato o configuración, decisiones, pruebas ejecutadas y **notas de aprendizaje**.
- [ ] Engram actualizado: `clinicall/hu/hu-s0-NN` y los `clinicall/learning/<tema>` que correspondan.
- [ ] Ningún dato real de pacientes y ningún secreto en el repositorio.

## 8. Riesgos

| Riesgo | Mitigación |
|---|---|
| Compatibilidades recientes (Boot 4 con springdoc o Modulith 2; Angular 21 con Vitest) | Espiga de HU-S0-03 CA-09; fijar versiones exactas en `pom.xml` y `package.json`. |
| Curva de aprendizaje de varias herramientas a la vez | Orden de §6 y un concepto a la vez (Modo Mentor). La duración es estimada, no comprometida. |
| Rendimiento del desenfoque en equipos de recepción | HU-S0-06 CA-11 con alternativa opaca ya diseñada. |
| Docker no disponible en la máquina del desarrollador | Verificarlo antes de HU-S0-02; Testcontainers lo necesita también para las pruebas. |
