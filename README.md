# ClinicAll

Plataforma SaaS multi-tenant para la gestión operativa de clínicas de cualquier especialidad de salud: agenda sin empalmes, pacientes con protección a menores, reserva pública y expediente clínico configurable.

> Proyecto profesional de aprendizaje (Java 25 + Spring Boot 4 + Angular 21) desarrollado con *Spec-Driven Development*. Toda funcionalidad nace de una historia aprobada en `docs/sprint-N.md`.

---

## Requisitos

| Herramienta | Versión | Para qué |
|---|---|---|
| Git | 2.40 o superior | Control de versiones |
| Java (Eclipse Temurin) | **25** | Backend (se recomienda instalar con [SDKMAN](https://sdkman.io)) |
| Node.js | **24 LTS** (con npm) | Frontend |
| Docker Engine + Compose | Compose v2 o superior | PostgreSQL 18 y Mailpit en local; Testcontainers en las pruebas |

No hace falta instalar PostgreSQL ni Maven: la base de datos corre en Docker y el backend trae su propio Maven (`./mvnw`).

---

## Estructura del repositorio

Monorepo: cada proyecto vive en su carpeta, tiene sus propias herramientas y **se ejecuta desde su carpeta**.

```
ClinicAll/
├── backend/    Spring Boot 4 · Java 25 · Maven
├── frontend/   Angular 21 · Tailwind v4 · npm
├── infra/      Terraform (a partir del Sprint 6)
└── docs/       Especificación: visión, arquitectura, modelo de datos, diseño y sprints
```

Los proyectos solo se comunican por su contrato HTTP: el frontend nunca importa archivos del backend.

---

## Cómo arrancar

```bash
cp .env.example .env                                              # 1. tus credenciales locales (edita los valores)
docker compose up -d                                              # 2. PostgreSQL 18 + Mailpit       · disponible desde HU-S0-02
(cd backend && ./mvnw spring-boot:run -Dspring-boot.run.profiles=local)  # 3. API en :8080      · disponible desde HU-S0-03
(cd frontend && npm ci && npm start)                              # 4. app en :4200                  · disponible desde HU-S0-04
```

| Servicio | Dirección local |
|---|---|
| Aplicación (Angular) | http://localhost:4200 |
| API (Spring Boot) | http://localhost:8080 · salud en `/actuator/health` |
| Correo de pruebas (Mailpit) | http://localhost:8025 |
| PostgreSQL | `localhost:5432` |

---

## Documentación

| Documento | Contenido |
|---|---|
| [`docs/00-auditoria-fase0.md`](docs/00-auditoria-fase0.md) | Auditoría arquitectónica y propuestas aprobadas |
| [`docs/01-documento-general.md`](docs/01-documento-general.md) | Visión, roles, reglas de negocio, alcance y hoja de ruta |
| [`docs/02-arquitectura-y-stack.md`](docs/02-arquitectura-y-stack.md) | Arquitectura, seguridad, stack y registro de decisiones |
| [`docs/03-modelo-de-datos.md`](docs/03-modelo-de-datos.md) | Tablas, restricciones y diagramas por módulo |
| [`docs/design/identidad-visual.md`](docs/design/identidad-visual.md) | Identidad visual, tokens y accesibilidad |
| [`docs/sprint-0.md`](docs/sprint-0.md) | Sprint vigente: historias, criterios de aceptación y tareas |
| [`CLAUDE.md`](CLAUDE.md) · [`AGENTS.md`](AGENTS.md) | Reglas de los agentes: constructor (Claude Code) y evaluador (Antigravity) |

---

## Cómo contribuir

1. **Una rama por historia:** `feat/hu-sN-NN-<descripcion-corta>` (por ejemplo, `feat/hu-s0-02-docker-compose`).
2. **Commits con [Conventional Commits](https://www.conventionalcommits.org/es/):** `tipo(ámbito): descripción en imperativo`, en inglés. Tipos: `feat`, `fix`, `docs`, `chore`, `test`, `refactor`, `ci`, `build`.
3. **Pull Request** con la plantilla del repositorio y la CI en verde.
4. **Evaluación:** la historia se cierra solo con `VEREDICTO: APROBADO` del evaluador.
5. **Fusión con *squash*:** el título del PR, también con Conventional Commits, es el commit que queda en `main`.

**Nunca** se suben secretos (`.env`) ni datos reales de pacientes.
