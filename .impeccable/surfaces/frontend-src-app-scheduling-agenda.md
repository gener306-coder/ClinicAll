---
version: 1
slug: "frontend-src-app-scheduling-agenda"
primary_target: "frontend/src/app/scheduling/agenda"
related_targets: ["docs/design/identidad-visual.md"]
---

# Agenda de recepción (superficie fundacional)

**Modo:** Operate. **Público:** recepción de un consultorio pequeño, en escritorio, con interrupciones constantes. **Tarea:** ver el día, registrar llegadas, conciliar solicitudes públicas, reprogramar. **Restricciones:** WCAG 2.2 AA (texto ≥7:1), color de cada clínica en `--accent`, ClinicAll discreto, sin vistas Angular hasta Sprint 0.

## Direction contract

THESIS: La recepción es un tablero de salidas: las citas se leen en filas por hora en columnas fijas, y cada cambio se reacomoda en su lugar y queda encendido hasta que alguien lo reconoce. Rechaza el calendario de bloques de colores en tarjetas que publica toda la categoría.

OWN-WORLD: Fondo de panel gris frío #F4F5F7 con bruma suave del color de la clínica; capa funcional en Liquid Glass (barra lateral, barra de herramientas e inspector flotantes, desenfoque 28 px, más opacos los paneles grandes); contenido opaco en listas agrupadas de esquinas redondeadas; tinta #0F1419, acero #4D5560; un único amarillo #FFD400 reservado para «cambió / requiere atención»; color de la clínica solo en el botón primario, la navegación activa, la cabecera del pase y el logo. Atkinson Hyperlegible Next para la interfaz, Atkinson Hyperlegible Mono tabular para horas y cifras, etiquetas de columna en versales mono espaciadas. Botones y chips en cápsula.

STORY: Recepción entiende de un vistazo qué pasa ahora, qué cambió desde la última vez que miró y qué solicitud vence primero; registra una llegada o concilia sin perder su lugar.

FIRST VIEWPORT: Barra lateral de cristal a la izquierda (monograma y nombre de la clínica, navegación con iconos y etiquetas, usuario abajo). En el centro, barra de herramientas de cristal flotante con «Citas de hoy», fecha y hora en mono, control Día/Semana, búsqueda, menú de profesional y el botón primario «Nueva cita»; debajo, la línea de estado con «Marcar todos como vistos» y la lista agrupada opaca con columnas Hora (mono 22 px bold) · Paciente y servicio · Profesional · Estado. A la derecha, el inspector de cristal con el pase segmentado de la cita seleccionada («Pasar a consulta»), «Solicitudes por confirmar» ordenadas por vencimiento y los avisos.

FORM: Tablero de salidas + pase segmentado, con capa funcional Liquid Glass (D-F0-33) (challenger elegido, vernacular-ephemera-boarding-pass-and-gate-board), ronda 1 de la tirada; seed:64035abeecbb6664. Firma: «cambio encendido» (fila reacomodada con barra amarilla de 6 px y fondo de alerta hasta pulsar «Visto»). Movimiento: reacomodo FLIP ≤ 240 ms; con movimiento reducido, sin animación y el resaltado se mantiene.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
