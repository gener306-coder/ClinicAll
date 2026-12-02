# ClinicAll — Identidad Visual y Sistema de Diseño

**Versión:** 1.1 (Fase 0) — adopta Liquid Glass en la capa funcional (D-F0-33)
**Fecha:** 1 de diciembre de 2026
**Estado:** Aprobada la dirección. Los tokens están verificados numéricamente (contraste y daltonismo; paleta base auditada para salud, D-F0-32); falta validarlos en la primera build (Sprint 0).
**Herramientas:** skills *Impeccable* (dirección y contrato) + *apple-design* (revisión HIG: accesibilidad, color, tipografía, modo oscuro, movimiento).
**Boceto de referencia (oficial):** `docs/design/referencia-agenda.html`. Agenda de recepción con *Liquid Glass* en la capa funcional y todos los estados, en claro y oscuro; datos ficticios; no es código de producción.
**Histórico:** `docs/design/archivo/referencia-agenda-clasica.html` (versión con barra superior opaca, sustituida por D-F0-33).
**Relacionados:** `PRODUCT.md` (verdad de producto), `.impeccable/surfaces/frontend-src-app-scheduling-agenda.md` (contrato de dirección), `CLAUDE.md` § Identidad visual.

> Este documento manda sobre cualquier vista Angular. El `DESIGN.md` que genera Impeccable se escribirá **al terminar la primera build real** (Sprint 0), a partir de lo construido, con el *documenter* de Impeccable. Si difiere de este documento, se reconcilian mediante una decisión registrada.

---

## 1. Dirección: «Tablero de salidas»

**Tesis.** La recepción de una clínica funciona como un tablero de salidas:
- Las citas se leen en **filas ordenadas por hora**, en columnas fijas.
- Cada **cambio** (una llegada, una reprogramación, una solicitud verificada) se reacomoda en su sitio y **queda encendido hasta que alguien lo reconoce**.
- La cita seleccionada se lee como un **pase segmentado**: hora, profesional, servicio y llegada en celdas etiquetadas.

**Por qué esta dirección** (elegida en el tablero de decisión de Impeccable, frente a «Lámina anatómica», «Membrete», «Señalética de decisiones» y el estándar de la categoría):
- Resuelve el principio de producto **«calma bajo interrupción»**: recepción levanta la vista y sabe qué cambió sin buscarlo.
- Es pura tipografía, filas y estado: deja **todo el protagonismo de marca a la clínica** (logo + `--accent`).
- Rechaza el calendario de bloques de colores en tarjetas que publica toda la categoría.

**Qué presta el mundo (y solo esto, por ser una superficie *Operate*):**

| Aporta | Cómo |
|---|---|
| Tipografía | Horas y cifras monoespaciadas tabulares; etiquetas de columna en versales mono espaciadas. |
| Paleta | Panel gris frío, tinta casi negra, acero, **un único amarillo de alerta**; el color de la clínica como bruma en el fondo, reflejada por el cristal (§3.4). |
| Densidad | Filas de 64 px en una lista agrupada de esquinas redondeadas (opaca), separadas por líneas de 1 px y sin sombras en el contenido. |
| Firma | **«Cambio encendido»** (§9) y el **pase segmentado** (§8.6). |

**Qué NO entra (sería disfraz):**
- Aviones, códigos de barras o QR decorativos.
- Animación de paletas tipo *split-flap*.
- Quiosco oscuro por defecto.
- Jerga de aeropuerto («puerta», «embarque»).

La navegación y los controles son los estándar de la web.

---

## 2. Principios visuales

1. **La clínica primero.** El color de la clínica aparece en pocos lugares y muy visibles. ClinicAll solo firma «con ClinicAll» en el pie.
2. **Un color, un significado.** El amarillo significa siempre «cambió o requiere atención», y nada más. El color de la clínica nunca expresa un estado.
3. **Nunca solo color.** Todo estado lleva **texto** y, cuando aplica, una forma distinta (contorno, relleno, línea discontinua). Además, los colores de estado se distinguen entre sí con daltonismo (ΔE ≥ 10 en el peor caso, §3.3).
4. **Legible para personas mayores.** Texto principal ≥ 7:1, cuerpo de 16 px (18 px en la reserva pública) y sin pesos ligeros.
5. **Nada parpadea.** Los cambios se encienden y se quedan; nunca pulsan.
6. **El rojo no se gasta.** Solo para errores, acciones destructivas y riesgo clínico, nunca para sucesos cotidianos: evita la fatiga de alarmas.
7. **Sin cruz roja.** El emblema está protegido por ley en México (Ley para el Uso y Protección de la Denominación y del Emblema de la Cruz Roja, 2014). La iconografía es neutra: calendario, persona, expediente.

---

## 3. Color

### 3.1 Tokens semánticos (verificados)

Contraste WCAG 2.x calculado sobre los valores hexadecimales. Objetivo: **7:1 para texto principal** (recomendación de Apple para texto pequeño, `dark-mode.md › Dark Mode colors`), **4.5:1 para el resto del texto** y **3:1 para bordes de controles y foco**.

| Token | Uso | Claro | Oscuro |
|---|---|---|---|
| `--bg` | Fondo de la aplicación (panel) | `#F4F5F7` | `#0B0D10` |
| `--surface` | Tableros, paneles, campos | `#FFFFFF` | `#14181D` |
| `--surface-2` | Cabeceras de tabla, fila seleccionada | `#E9ECEF` | `#1C2127` |
| `--text` | Texto principal | `#0F1419` — 18.5:1 en surface | `#F1F3F5` — 16.0:1 |
| `--muted` | Texto secundario | `#4D5560` — 7.5:1 surface · 6.4:1 surface-2 | `#AEB6C0` — 8.7:1 · 7.9:1 |
| `--border` | Separadores decorativos (filas) | `#D7DBE0` | `#2A3038` |
| `--border-strong` | Borde de campos y controles | `#7D8590` — 3.7:1 | `#78818C` — 4.5:1 |
| `--accent` | Color de la clínica (por defecto: **índigo**) | `#2D3E8C` — 9.6:1 en surface | `#97A3EE` — 7.5:1 |
| `--accent-fg` | Texto sobre `--accent` | `#FFFFFF` — 9.6:1 | `#0B0D10` — 8.1:1 |
| `--accent-text` | Enlaces y acento usado como texto | `#2D3E8C` — 9.6:1 | `#B0B9F3` — 9.4:1 |
| `--warning` (alerta) | Relleno de alerta: barra de cambio, chip «Por confirmar» | `#FFD400` + texto `#0F1419` — 12.9:1 | `#FFD400` + texto `#0B0D10` — 13.6:1 |
| `--warning-surface` | Fondo de fila con cambio sin reconocer | `#FFF4CC` (texto principal 16.8:1) | `#3A2F00` (11.9:1) |
| `--warning-text` | Texto de alerta sobre su fondo | `#5C4300` — 8.4:1 | `#FFE066` — 10.2:1 |
| `--success` | «Llegó», confirmaciones de acción (verde azulado) | `#00696E` — 6.5:1 · 5.6:1 en su fondo | `#6BCFD6` — 9.8:1 · 8.3:1 |
| `--success-surface` | Fondo de éxito | `#E0F2F2` | `#0E2A2D` |
| `--danger` | Errores, acciones destructivas (rojo anaranjado). **No** para «No asistió» | `#B42318` — 6.6:1 · 5.8:1 en su fondo | `#FF9B85` — 8.7:1 · 7.8:1 |
| `--danger-surface` | Fondo de error | `#FDECEA` | `#3A1712` |
| `--critical` | **Reservado (Sprint 5)**: alertas clínicas (alergias, riesgo). Relleno sólido de la familia del error, con icono y texto, solo en datos clínicos | — | — |
| `--focus` | Anillo de foco (con separación) | `#0F1419` — 18.5:1 | `#F1F3F5` — 16.0:1 |

- **Modo oscuro:** sigue `prefers-color-scheme` por defecto. El usuario puede fijarlo en **Configuración › Apariencia (Sistema / Claro / Oscuro)**, guardado como `data-theme`. **Nunca** hay un interruptor de apariencia en la barra lateral ni en la barra de herramientas (apple-design: la apariencia es del sistema, no de la app). El blanco del texto está suavizado (`#F1F3F5`, no `#FFF`).
- **Contraste aumentado** (`prefers-contrast: more`): `--muted` pasa a `--text`, `--border` pasa a `--border-strong` y los chips de estado llevan borde de 2 px (`color.md › Best practices`: variantes para contraste aumentado).

### 3.2 Vocabulario de estados de cita

Cada estado = **texto** + forma + color. Los chips son **cápsulas** de 26 px de alto con texto de 13 px en negrita.

| Estado (`status`) | Etiqueta | Forma del chip | Color |
|---|---|---|---|
| `PENDING_VERIFICATION` | «Esperando verificación» | Contorno **discontinuo** | `--muted` |
| `PENDING` | «Por confirmar» + «vence 14:00» | **Relleno** amarillo | `--warning` / texto tinta |
| `CONFIRMED` | «Confirmada» | Contorno sólido | `--text` |
| `CONFIRMED` + `checked_in_at` | «Llegó 11:14» | Contorno + punto relleno | `--success` |
| En consulta | «En consulta» | **Relleno** tinta | `--text` / texto `--surface` |
| `COMPLETED` | «Atendida» | Solo texto, fila atenuada | `--muted` |
| `NO_SHOW` | «No asistió» | Contorno sólido + icono ⊘ | `--muted` (neutro, sin rojo; D-F0-32 C2) |
| `CANCELLED` | «Cancelada» | Solo texto, fila atenuada | `--muted` |
| `EXPIRED` | «Venció» | Solo texto, fila atenuada | `--muted` |

Notas clínicas: `DRAFT` = «Borrador» (contorno discontinuo); `SIGNED` = **«Firmada»** con sello (§8.7).

### 3.3 Distinción con daltonismo (verificada, D-F0-32)

Peor caso entre protanopia, deuteranopia y tritanopia, ΔE OKLab ×100 (≥ 10 se distingue bien):

| Par | Claro | Oscuro |
|---|---|---|
| Éxito / Error | 13.3 | 11.9 |
| Éxito / Alerta | 40.4 | 20.1 |
| Error / Alerta | 36.9 | 12.1 |
| Acento por defecto / Éxito | 9.2 | 9.6 |
| Acento por defecto / Error | 19.8 | 16.1 |

El acento por defecto nunca expresa un estado; su cercanía al éxito (≈ 9) se acepta porque siempre aparece en otra forma (botón o cabecera, no chip). Detalle del método: `auditoria-color-salud.md`.

### 3.4 Material de cristal (*Liquid Glass*, D-F0-33)

**Dónde (solo capa funcional):** barra lateral, barra de herramientas, inspector y hojas o menús flotantes. **Nunca** en el contenido: lista de citas, pase, tarjetas, avisos y formularios son opacos (`liquid-glass.md`: *«Don't use Liquid Glass in the content layer»*). Tampoco hay cristal sobre cristal.

| Token | Claro | Oscuro | Uso |
|---|---|---|---|
| `--glass` | `rgb(255 255 255 / .58)` | `rgb(30 35 42 / .62)` | Barra de herramientas (cristal fino) |
| `--glass-thick` | `rgb(255 255 255 / .70)` | `rgb(30 35 42 / .76)` | Barra lateral e inspector (más opacos, como pide la guía para elementos grandes) |
| `--glass-edge` | `rgb(255 255 255 / .85)` | `rgb(255 255 255 / .10)` | Borde de 1 px del cristal |
| `--fill` / `--fill-hover` | `rgb(15 20 25 / .06 · .10)` | `rgb(255 255 255 / .07 · .12)` | Rellenos neutros de controles sobre cristal |
| `--wash` / `--wash-2` | acento al 34 % / 18 % | acento al 22 % / 10 % | Bruma del color de la clínica en el fondo de contenido |

- **Efecto:** `backdrop-filter: blur(28px) saturate(1.4)` (con prefijo `-webkit-`), relleno translúcido, borde de 1 px y la sombra de §6.
- **Bruma de marca:** degradados radiales suaves del `--accent` en el fondo, que el cristal recoge (`branding.md`: llevar el color de marca al contenido). Se derivan del acento con `color-mix`, así que cambian solos con cada clínica.
- **Legibilidad:** el texto sobre el cristal usa `--text` y `--muted`. Con la bruma más intensa debajo, el peor caso de `--muted` sigue ≥ 4.5:1 porque el cristal grueso aporta al menos un 70 % de superficie.
- **Accesibilidad del material:**
  - Con `prefers-reduced-transparency: reduce` o `prefers-contrast: more`, el cristal pasa a `--surface` opaco y se quita el desenfoque.
  - `prefers-reduced-transparency` solo existe en Chromium. En Safari y Firefox, «Aumentar contraste» y la opción **Configuración › Apariencia › Reducir transparencia** de la propia app cubren el caso.
- **Rendimiento:** solo tres regiones de cristal y ninguna anima su desenfoque (`liquid-glass.md`: *«Keep glass regions few and small»*).

---

## 4. Color de la clínica (`--accent`)

**Dónde aparece (y solo ahí)** (`branding.md › Best practices`: *«Minimize its use on controls and instead use it intentionally for primary actions or status indicators»*):
1. Botón primario (uno por vista).
2. Indicador de la sección activa en la navegación.
3. Cabecera del pase de cita.
4. Monograma o zona del logo.
5. Enlaces (`--accent-text`).

**Nunca:** en estados, en fondos de filas ni en gráficas.

**Cómo lo elige la clínica (D-F0-31):**
1. **Sugerencias desde el logo.** Al subir el logo (PNG/WebP), el navegador analiza sus píxeles en un `<canvas>` reducido (máx. 64×64): ignora transparencia, casi blancos, casi negros y grises (croma OKLCH < 0.04), agrupa por tono (k-means, k = 5) y propone **3 a 5 colores** ordenados por presencia. Sin backend ni servicios externos.
2. **Vista previa.** Cada sugerencia se muestra ya pasada por `deriveAccent`: botón primario y cabecera del pase, en claro y oscuro.
3. **Libre elección.** El administrador elige una sugerencia **o** escribe su propio hexadecimal o usa un selector de color.
4. **Aviso de colisión.** Si el color queda a ΔE < 10 (peor caso de daltonismo) de `--success`, `--danger` o `--warning`, se muestra «Este color se parece al de *[éxito, error o alerta]*; puede confundirse con un estado» con 2–3 alternativas cercanas que sí se distinguen. **No bloquea.**
5. **Un solo color.** Se guarda únicamente `clinics.primary_color`: el modelo de datos no cambia y no hay paletas múltiples por clínica.

**Algoritmo de derivación** (función pura del frontend, `deriveAccent(hex, mode)`; la implementa el desarrollador en la HU de branding):

```
entrada: hex validado ^#[0-9a-f]{6}$  (el backend ya lo valida con CHECK)
para cada modo (claro, oscuro):
  1. fill = hex convertido a OKLCH
  2. fg = el que alcance ≥ 4.5:1 sobre fill entre --surface-claro(#FFF) y la tinta del modo; si ambos, el de mayor contraste
  3. si ninguno alcanza 4.5:1 → mover L de fill (claro: oscurecer; oscuro: aclarar) en pasos de 0.02 hasta lograrlo
  4. si fill vs --surface del modo < 3:1 (borde/indicador) → seguir moviendo L hasta 3:1
  5. accent-text = fill ajustado en L hasta ≥ 4.5:1 sobre --surface y --bg del modo
salida: { accent, accentFg, accentText } por modo
aplicación: document.documentElement.style.setProperty('--accent', ...)  (nunca concatenar CSS)
```

**Pruebas Vitest obligatorias:**
- Para `#ffffff`, `#000000`, `#ffff00`, `#00ff00`, `#ff0000`, `#777777`, `#4e3d8f` y una muestra aleatoria con semilla fija (200 colores): las tres salidas cumplen sus mínimos en **ambos modos**.
- Un hex inválido lanza error y conserva el acento por defecto.
- Extracción desde el logo: con imágenes de prueba (logo monocromo, logo con fondo blanco, logo multicolor, PNG transparente), devuelve entre 0 y 5 sugerencias, sin grises ni casi blancos. Con un logo monocromo negro, devuelve 0 sugerencias y la interfaz ofrece el selector libre.
- Aviso de colisión: `#00a86b` (verde) y `#d62828` (rojo) disparan el aviso; `#2d3e8c` no.

---

## 5. Tipografía

**Familias:**
- **Atkinson Hyperlegible Next** para la interfaz. La diseñó el Braille Institute para personas con baja visión: diferencia formas ambiguas como `I l 1` y `0 O`. Es una elección por accesibilidad, no por moda.
- **Atkinson Hyperlegible Mono** para horas, cifras, códigos y etiquetas de columna, siempre con `font-variant-numeric: tabular-nums`.
- Se autoalojan las dos (WOFF2 en el build de Angular), sin depender de Google Fonts en producción.

| Estilo | Familia | Tamaño / interlineado | Peso | Uso |
|---|---|---|---|---|
| `display-time` | Mono | 22 / 28 px | 700 | Hora en filas del tablero |
| `h1` | Next | 28 / 34 px | 700 | Título de vista |
| `h2` | Next | 22 / 28 px | 700 | Sección, nombre en el pase |
| `h3` | Next | 18 / 24 px | 700 | Subsección, nombre de paciente en fila |
| `body` | Next | 16 / 24 px | 400 | Texto general (18 / 28 en la reserva pública) |
| `body-strong` | Next | 16 / 24 px | 700 | Énfasis |
| `secondary` | Next | 14 / 20 px | 400 | Metadatos (mínimo absoluto para texto corrido) |
| `label` | Mono | 13 / 16 px, mayúsculas, +0.08em | 600 | Etiquetas de columna y de segmento del pase |
| `data` | Mono | 16 / 24 px | 500 | Teléfonos, fechas, duraciones |

**Reglas:**
- Nada por debajo de 13 px.
- Sin pesos menores a 400 (`typography.md › Ensuring legibility`: *«avoid light font weights»*).
- Las mayúsculas solo para etiquetas `label`, nunca en frases ni botones.
- Los tamaños se definen en `rem`: la interfaz debe aguantar zoom del navegador al 200 % sin perder funciones (WCAG 1.4.4 / 1.4.10).

---

## 6. Espaciado, forma y elevación

| Concepto | Valores |
|---|---|
| Escala de espacio (px) | 4 · 8 · 12 · 16 · 24 · 32 · 48 (más espacio arriba de un título que abajo) |
| Radio | Botones, chips y campos de búsqueda en **cápsula** (999 px) · controles segmentados y de menú 12 · tarjetas y listas de contenido 18 · paneles de cristal 22–24 |
| Separación | Líneas de 1 px `--border`. **Sin sombras** en contenido (solo una sombra de 1 px que despega la lista del fondo) |
| Elevación | Solo en la capa funcional (cristal) y capas flotantes (menús, diálogos): `0 10px 30px rgb(15 20 25 / .10)` en claro y `rgb(0 0 0 / .45)` en oscuro, más un brillo interior de 1 px |
| Fila de tablero | 56 px (densa) / 64 px (por defecto) |
| Objetivos táctiles | Controles ≥ 40 px de alto en la app y ≥ 48 px en la reserva pública. El mínimo WCAG 2.5.8 (24 px) nunca es la meta |

---

## 7. Disposición

- **App interna (escritorio primero), tres paneles con márgenes de 14 px sobre el fondo con bruma:**
  - **Barra lateral de cristal** (232 px): monograma y nombre de la clínica; navegación con iconos de línea + etiqueta (Agenda, Pacientes, Solicitudes; sección «Clínica»: Servicios, Configuración); usuario abajo; «con ClinicAll» al pie.
  - **Barra de herramientas de cristal** flotante y fija arriba del área central: título y fecha con **hora en mono**, control segmentado Día/Semana, botón de búsqueda, menú de profesional y el único botón primario («Nueva cita»).
  - **Contenido opaco** en el centro: línea de estado («11 citas · 2 en sala de espera · … · Marcar todos como vistos») y la lista agrupada de citas.
  - **Inspector de cristal** (352 px): «Cita seleccionada» con el pase, «Solicitudes por confirmar» y avisos; contenido opaco dentro.
  - **< 1360 px:** el inspector sale de la rejilla y flota como hoja sobre el contenido (se abre al seleccionar una cita y se cierra con ✕ o Esc). **< 1024 px:** la barra lateral se pliega a iconos. **< 768 px:** la navegación pasa a menú.
- **Tablet del profesional:** misma estructura. En **modo consulta**, el expediente del paciente presente ocupa la vista y la agenda queda a un toque.
- **Reserva pública (móvil primero):** una decisión por pantalla (servicio → profesional → fecha → hora → datos → código), cabecera con el logo y el color de la clínica, y **pase de cita** como confirmación final.

```
Escritorio (≥1280)                                  Móvil, reserva pública
┌───────────────────────────────────────────────┐  ┌──────────────────┐
│╭──────╮ ╭─ Citas de hoy  [Día|Sem] 🔍 [Todos▾] (Nueva cita) ─╮ ╭────────╮│  │ ▣ Fisio Arrayán  │
││▣ Fisio│ ╰────────────────────────────────────────────────╯ │Cita sel.││  ├──────────────────┤
││Agenda │  11 citas · 2 en espera · 2 cambios   (Marcar todos)│╭──────╮││  │ ¿Qué servicio?   │
││Pacient│ ╭ HORA  PACIENTE Y SERVICIO  PROF.   ESTADO ───────╮ ││ PASE │││  │ [Valoración    ›]│
││Solicit│ │ 11:00 Valeria Cruz         M.Ochoa (En consulta)│ │╰──────╯││  │ [Rodilla       ›]│
││       │ │▌11:30 Elena Rosas          D.Rent. (Llegó 11:14)│ │POR CONF.││  │ [Hombro        ›]│
│╰──────╯ ╰───────────────────────────────────────────────╯ ╰────────╯│  │                  │
└──────────────────────────────┴────────────────┘  └──────────────────┘
```

---

## 8. Componentes base

Todos son componentes web estándar (`button`, `input`, `select`, `table`, `dialog`) restilizados. Se conservan su tamaño, su posición y su comportamiento habituales (`branding.md › Best practices`: *«Express your brand with familiar components»*).

1. **Botones:**
   - **Primario**: relleno `--accent`, texto `--accent-fg`; **uno por vista** (en la agenda: «Nueva cita»).
   - **Fuerte**: relleno `--text`, texto `--surface`; para la acción principal de un panel contextual («Pasar a consulta» en el pase), sin competir con el color de la clínica.
   - **Secundario**: contorno `--border-strong`.
   - **Terciario**: solo texto `--accent-text`.
   - Etiquetas que dicen lo que pasa: «Registrar llegada», no «Aceptar».
2. **Acciones irreversibles** (firmar nota, cancelar cita):
   - Botón de contorno `--danger`, separado al menos 24 px del resto y nunca como acción por defecto.
   - Confirmación en diálogo con «Cancelar» como salida (`alerts.md`).
   - Firmar nota pide escribir la cédula o confirmar explícitamente.
3. **Campos:**
   - Etiqueta visible arriba (nunca solo *placeholder*), borde `--border-strong` y error con texto + icono en `--danger`.
   - Teléfono con máscara E.164 y prefijo +52 por defecto.
   - El campo OTP acepta pegar el código (WCAG 3.3.8) y usa `autocomplete="one-time-code"`.
4. **Tablero (tabla):**
   - `<table>` semántica con encabezados ordenables, filas de 64 px y columna de hora en `display-time`.
   - La fila seleccionada lleva fondo `--surface-2` y un **contorno completo de 2 px `--text`**. Así sigue visible aunque la fila esté encendida. La barra lateral queda reservada para el «cambio encendido» (apple-design `lists-and-tables.md`: resaltar de forma persistente la fila seleccionada).
   - Teclado: cada fila es enfocable (`tabindex="0"`). ↑/↓ mueven la selección y Enter abre el pase. El foco se dibuja con un contorno interior de 3 px `--focus`, y la fila seleccionada lleva `aria-selected="true"`. El foco nunca se mueve solo cuando llega un cambio (`focus-and-selection.md`).
5. **Chips de estado:** §3.2.
6. **Pase de cita:**
   - Cabecera en `--accent` con el nombre del paciente.
   - Cuerpo en celdas separadas por líneas discontinuas de 1 px, cada una con etiqueta `label` y valor `h2`/`data`: Hora · Duración · Profesional · Llegada · Servicio.
   - Se usa en el panel de recepción, en el expediente y como confirmación pública.
7. **Sello de nota firmada:**
   - Recuadro de contorno `--text` con «Firmada · nombre · Céd. Prof. · fecha y hora» en `data`.
   - Es el único elemento que «prueba que una persona firmó». No lleva rotación ni textura.
8. **Navegación (barra lateral):** filas de 40 px con icono de línea de 20 px + etiqueta (nunca solo icono). El activo lleva una cápsula de fondo con el acento al 16 % y el texto en `--accent-text` (≥ 4.5:1 sobre el cristal opaco). Las cuentas de pendientes van en una cápsula amarilla con número.
10. **Barra de herramientas:** controles estándar sobre el cristal: control segmentado (`aria-pressed`), botón de búsqueda con `aria-label`, menú desplegable y un único botón primario relleno. El resto de los controles son monocromos (rellenos neutros al 6 %), sin color (`toolbars.md`: reducir fondos y controles teñidos).
9. **Avisos (toasts):** dentro del inspector o abajo a la derecha, opacos (nunca cristal sobre cristal), `role="status"`, sin cerrarse solos si contienen una acción. Los errores de concurrencia (409) explican qué pasó y qué hacer.

---

## 9. Firma: «Cambio encendido»

**Qué es:**
- Cuando una cita del día cambia por una acción de **otra persona o del sistema** mientras recepción tiene el tablero abierto, la fila se reacomoda a su nueva posición conservando su identidad.
- La fila queda **encendida**: barra izquierda de 6 px `--warning`, fondo `--warning-surface` y una línea «Cambió: antes 13:00» en `--warning-text`.
- Sigue encendida hasta que alguien pulsa **«Marcar visto»** (botón de 40 px en la fila) o abre la cita. El resumen del tablero muestra «N cambios sin ver» junto a **«Marcar todos como vistos»**.
- Cambios que la activan: llegada, reprogramación, cancelación, solicitud pública verificada y solicitud vencida.

**Reglas:**
- Los cambios hechos por el propio usuario no se encienden; reciben un aviso normal.
- Nunca parpadea ni pulsa (`accessibility.md › Cognitive`: *«Be cautious with fast-moving and blinking animations»*).
- El texto «Cambió» hace que el estado no dependa del color.
- Cada cambio se anuncia en una región `aria-live="polite"` («Elena Rosas llegó a las 11:14»).
- El número de cambios sin ver aparece en el título de la pestaña: `(2) Agenda · Fisioterapia Arrayán`.
- Movimiento: reacomodo FLIP ≤ 240 ms con `ease-out`. Con `prefers-reduced-motion: reduce` no hay animación: la fila aparece en su sitio ya encendida.
- **Dependencia técnica:** requiere que el tablero se entere de los cambios (*polling* cada 30 s en el MVP, o SSE si se aprueba). Es una decisión de la HU de agenda (Sprint 4), no de este documento.

---

## 10. Movimiento

- Solo tres movimientos en todo el producto:
  1. El reacomodo del «cambio encendido».
  2. La aparición de hojas y diálogos (≤ 200 ms, opacidad + 8 px).
  3. El indicador de carga.
- Sin animaciones decorativas, *parallax* ni transiciones en interacciones frecuentes (`motion.md › Best practices`).
- `prefers-reduced-motion`: se eliminan los desplazamientos y se conservan los cambios de opacidad ≤ 100 ms.

---

## 11. Accesibilidad (WCAG 2.2 AA, piso no negociable)

- [ ] Texto principal ≥ 7:1; resto del texto ≥ 4.5:1; controles y foco ≥ 3:1. Probado en ambos modos (§12).
- [ ] Foco visible: anillo de 3 px `--focus` con separación de 2 px, nunca tapado por barras fijas (2.4.11).
- [ ] Objetivos ≥ 40 px (app) y ≥ 48 px (público); mínimo legal 24 px (2.5.8).
- [ ] Toda operación por teclado, con orden lógico. Atajos solo con modificador y documentados.
- [ ] Estados nunca solo por color (§3.2). Iconos siempre con texto o `aria-label`.
- [ ] Zoom al 200 % y ancho de 320 px sin pérdida de funciones (1.4.4 / 1.4.10).
- [ ] No pedir dos veces un dato ya dado en el mismo flujo (3.3.7). El OTP se puede pegar (3.3.8).
- [ ] Movimiento reducido respetado (§10).
- [ ] Lenguaje simple: frases cortas, sin jerga técnica ni de aeropuerto.

---

## 12. Implementación en Tailwind v4 (referencia para Sprint 0)

```css
/* styles/tokens.css — esqueleto; los valores completos están en §3.1 */
@import "tailwindcss";

:root {
  --bg: #F4F5F7; --surface: #FFFFFF; --surface-2: #E9ECEF;
  --text: #0F1419; --muted: #4D5560; --border: #D7DBE0; --border-strong: #7D8590;
  --accent: #2D3E8C; --accent-fg: #FFFFFF; --accent-text: #2D3E8C;
  --warning: #FFD400; --warning-surface: #FFF4CC; --warning-text: #5C4300;
  --success: #00696E; --success-surface: #E0F2F2;
  --danger: #B42318; --danger-surface: #FDECEA; --focus: #0F1419;
}
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) { /* valores oscuros §3.1 */ } }
:root[data-theme="dark"] { /* valores oscuros §3.1 */ }
@media (prefers-contrast: more) { :root { --muted: var(--text); --border: var(--border-strong); } }

@theme inline {
  --color-bg: var(--bg); --color-surface: var(--surface); --color-surface-2: var(--surface-2);
  --color-text: var(--text); --color-muted: var(--muted); --color-border: var(--border);
  --color-border-strong: var(--border-strong); --color-accent: var(--accent);
  --color-accent-fg: var(--accent-fg); --color-accent-text: var(--accent-text);
  --color-warning: var(--warning); --color-warning-surface: var(--warning-surface);
  --color-warning-text: var(--warning-text); --color-success: var(--success);
  --color-success-surface: var(--success-surface); --color-danger: var(--danger);
  --color-danger-surface: var(--danger-surface); --color-focus: var(--focus);
  --font-sans: "Atkinson Hyperlegible Next", system-ui, sans-serif;
  --font-mono: "Atkinson Hyperlegible Mono", ui-monospace, monospace;
}
```

- **Regla de lint:** prohibidas las clases de la paleta por defecto (`bg-blue-500`, `text-gray-*`…) y los colores literales en componentes. Solo `bg-surface`, `text-muted`, etc.
- **Prueba de contraste (Vitest):** lee los tokens de ambos modos y comprueba la matriz de pares de §3.1 con sus mínimos. Falla el CI si un cambio de token rompe un par.
- **Prueba de daltonismo (Vitest):** simula protanopia, deuteranopia y tritanopia (matrices de Machado 2009) y exige ΔE OKLab ≥ 10 en el peor caso entre `--success`, `--danger`, `--warning` y el `--accent` por defecto, en ambos modos (§3.3).

---

## 13. Voz y escritura

- Español de México, tuteo cordial en la reserva pública y trato neutro en la app interna.
- Tipo oración en títulos y botones («Nueva cita», no «Nueva Cita»).
- Una acción conserva su nombre en todo el flujo: «Registrar llegada» → «Llegada registrada».
- Errores que explican y resuelven: «Ese horario ya está ocupado. Diego Rentería atiende a Elena Rosas de 11:30 a 12:20. Elige otra hora.»
- Las vistas vacías invitan a la siguiente acción: «Aún no hay citas hoy. Crea la primera.»
- Nunca se revela si alguien ya es paciente en la reserva pública (regla de producto).
- **Los nombres salen de lo que el usuario reconoce, no de cómo está hecho el sistema:** en la interfaz se dice «Solicitudes por confirmar» y «Revisar y confirmar», nunca «conciliar» (término interno de `docs/03`). La acción conserva su nombre: «Confirmar» → «Confirmada».
- Los botones empiezan con verbo: «Marcar visto», «Pasar a consulta», «Registrar llegada».

---

## 14. Pendiente

- [ ] Sprint 0: construir la primera vista (agenda de recepción) siguiendo el contrato, ejecutar la revisión final de Impeccable (*finish reviewer*) y generar `DESIGN.md` + `.impeccable/design.json` con el *documenter*.
- [ ] Autoalojar las fuentes y verificar sus licencias (SIL OFL) en el build.
- [ ] Sprint 2 (HU de branding): sugerencias desde el logo, vista previa y aviso de colisión (D-F0-31).
- [ ] Sprint 5: definir `--critical` para alertas clínicas (D-F0-32 C4).
- [ ] Sprint 0: comprobar el rendimiento del desenfoque en equipos modestos de recepción (si baja de 60 fps al desplazar, usar el modo opaco por defecto en ese equipo).
- [ ] Monograma discreto de ClinicAll para el pie y el favicon de la plataforma (sin color propio que compita con `--accent`).
- [x] Revisión con *apple-design* sobre el boceto de referencia (§15).
- [ ] Repetirla sobre la build real (capturas en claro, en oscuro y con contraste aumentado).

---

## 15. Revisión con apple-design (1 de diciembre de 2026)

Revisión de las cinco lentes sobre la versión clásica (hoy `archivo/referencia-agenda-clasica.html`), con capturas en claro y oscuro a 1440 px. Todas sus correcciones se mantienen en la referencia oficial de cristal.

**Calificación: Bien.** Sin hallazgos críticos, y los tres altos ya están corregidos.
- **Tesis:** la agenda de recepción como tablero de salidas.
- **Por qué se recuerda:** el «cambio encendido».

| # | Lente | Severidad | Hallazgo | Corrección aplicada |
|---|---|---|---|---|
| 1 | Interacción | Alta | La fila seleccionada y encendida a la vez no se distinguía: el fondo amarillo tapaba la selección (`lists-and-tables.md › Best practices`: *«persistently highlights the selected row»*). | Contorno completo de 2 px `--text` en la fila seleccionada (§8.4). |
| 2 | Redacción | Alta | «Conciliar» es un término del sistema, no de recepción (`writing.md`: nombres de lo que la gente reconoce). | «Solicitudes por confirmar» / «Revisar y confirmar» / chip «Por confirmar» (§3.2, §13). |
| 3 | Craft | Alta | Dos botones rellenos con el color de la clínica en la misma vista («Nueva cita» y «Pasar a consulta») contradecían «uno por vista» (`branding.md`: *«Apply your app’s accent color judiciously»*). | Nuevo estilo **Fuerte** (tinta) para el principal de un panel (§8.1). |
| 4 | Accesibilidad | Media | El botón «Visto» medía 32 px, por debajo del mínimo propio de 40 px, aunque sobre el mínimo de la plataforma (`accessibility.md › Mobility`). | 40 px. |
| 5 | Redacción | Media | «Visto» no es un verbo (`writing.md`: *«Be action oriented»*). | «Marcar visto». |
| 6 | Convenciones | Media | Interruptor de apariencia en la barra superior: la apariencia es una preferencia del sistema. | Sigue al sistema; se cambia solo en Configuración › Apariencia (§3.1). |
| 7 | Accesibilidad | Media | Las filas no se podían enfocar con el teclado (`focus-and-selection.md`: resaltar la fila completa en listas). | Filas enfocables, navegación ↑/↓/Enter, `aria-selected` (§8.4). |
| 8 | Interacción | Media | Con muchos cambios, marcarlos uno por uno es tedioso (`feedback.md`: integrar el estado en la interfaz). | «Marcar todos como vistos» junto al conteo (§9). |

**Lo que funciona y debe conservarse:**
- Contraste ≥ 7:1 en texto principal en ambos modos.
- Estados con texto + forma.
- Color de la clínica restringido.
- Una sola firma visual y todo lo demás quieto.
- Componentes web estándar restilizados.
- El aviso de error que explica qué pasó y qué hacer.

**Notas de plataforma:**
- Es una app web: aplican los principios y los fundamentos (accesibilidad, color, tipografía, disposición, redacción), no las convenciones nativas de macOS o iOS (barra de menús, Dynamic Type).
- El equivalente web de Dynamic Type es respetar el zoom del navegador al 200 % (§5).
