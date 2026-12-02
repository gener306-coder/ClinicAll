## Qué cambia

<!-- Una o dos frases. Enlaza la historia: HU-SN-NN -->

HU: `HU-S_-__`

## Cómo se probó

- [ ] Pruebas automáticas nuevas o actualizadas (indica cuáles)
- [ ] CI en verde

## Lista de revisión (`CLAUDE.md`)

**Seguridad y aislamiento**
- [ ] Toda entidad con tenant tiene `@TenantId`; no hay SQL nativo sin `clinic_id`; FKs compuestas
- [ ] Recurso de otra clínica → `404`; rol insuficiente → `403`; existe la prueba A/B
- [ ] El `clinic_id` nunca viene del body ni de parámetros
- [ ] Eventos y jobs con `clinicId` explícito
- [ ] Los DTOs de `RECEPTIONIST` no exponen nada de `clinical`
- [ ] Ningún log con bodies, datos de salud, tokens ni contraseñas
- [ ] Las acciones críticas escriben en `audit_log`

**Datos**
- [ ] Sin `DELETE` físico en tablas de negocio; `GRANT` explícitos en tablas nuevas
- [ ] Columnas estándar, `@Version`, `timestamptz`, enums `varchar + CHECK`
- [ ] Migración nueva (nunca se edita una aplicada); `ddl-auto: validate`

**Calidad**
- [ ] Bean Validation en DTOs; mappers explícitos; `Clock` inyectado
- [ ] Pruebas: caso feliz, validación, A/B y concurrencia si aplica
- [ ] `ApplicationModules.verify()` pasa
- [ ] Frontend: solo tokens semánticos, accesibilidad (labels, foco, contraste), token solo en memoria

_Marca «no aplica» en lo que no corresponda a esta HU._

## Notas de aprendizaje

<!-- Qué aprendiste o qué te costó. Se copia a docs/HU-SN-NN.md -->
