# ClinicAll — Auditoría de colores base para el sector salud

**Fecha:** 1 de diciembre de 2026
**Rol:** revisión de un especialista en UI/UX para software clínico
**Alcance:** los colores **no personalizables** de `identidad-visual.md` §3.1: neutros, estados y acento por defecto. El color de cada clínica (`--accent` configurado) queda fuera; se trata en D-F0-31.
**Estado:** **C1–C8 aprobadas** el 1 de diciembre de 2026 (D-F0-32). Aplicadas en `identidad-visual.md` y en los dos bocetos de referencia. Los valores «actuales» de este documento son el registro histórico.

---

## 1. Método

1. **Contraste WCAG 2.x** calculado sobre los hexadecimales, en claro y oscuro.
2. **Distinción con daltonismo:** simulación de protanopia, deuteranopia y tritanopia (matrices de Machado et al., 2009, severidad máxima) y distancia perceptual **ΔE en OKLab ×100** entre pares de colores.
   - ≥ 10: se distinguen bien.
   - 5–10: se distinguen con dificultad.
   - < 5: riesgo de confusión.

   En salud, confundir «Llegó» con «No asistió» o un éxito con un error es un fallo operativo, no estético.
3. **Convenciones del sector:**
   - ISO 3864: rojo = peligro, amarillo = precaución, verde = seguro.
   - Fatiga de alarmas en software clínico.
   - Connotaciones culturales en México.
   - Marco legal de emblemas.

---

## 2. Resultados de la situación actual

| Par | Visión normal | Protanopia | Deuteranopia | Tritanopia |
|---|---|---|---|---|
| Éxito `#1E6A44` / Error `#B0233A` (claro) | 25.7 | **9.0** | **5.7** | 29.0 |
| Éxito `#74D39E` / Error `#FF8FA0` (oscuro) | — | — | — | **peor caso 1.2** |
| Éxito / Amarillo | 44.4 | 38.6 | 44.9 | 42.4 |
| Error / Amarillo | 44.1 | 47.5 | 39.7 | 37.6 |
| Acento por defecto `#4E3D8F` / Error | 22.9 | 15.4 | 21.8 | 25.5 |

Los neutros (fondos, texto, bordes) cumplen y son adecuados (ver C8).

---

## 3. Hallazgos y propuestas

### C1 · Crítico — Éxito y error se confunden con daltonismo

- **Qué:** con deuteranopia (≈ 5 % de los hombres) el verde de éxito y el rojo de error tienen ΔE 5.7 en claro, y en oscuro **ΔE 1.2** (prácticamente el mismo color). El texto y la forma de los chips compensan en parte, pero en una lista rápida de recepción el color es lo primero que se lee.
- **Propuesta:** mover éxito hacia **verde azulado** (*teal*) y error hacia **rojo anaranjado**. El eje azul–naranja es el que mejor se conserva en los tres tipos de daltonismo.

| Token | Claro (actual → propuesto) | Oscuro (actual → propuesto) |
|---|---|---|
| `--success` | `#1E6A44` → **`#00696E`** (6.5:1 en blanco · 5.6:1 en su fondo) | `#74D39E` → **`#6BCFD6`** (9.8:1 · 8.3:1) |
| `--success-surface` | `#E3F3EA` → **`#E0F2F2`** | `#10291C` → **`#0E2A2D`** |
| `--danger` | `#B0233A` → **`#B42318`** (6.6:1 · 5.8:1 en su fondo) | `#FF8FA0` → **`#FF9B85`** (8.7:1 · 7.8:1) |
| `--danger-surface` | `#FBE7EA` → **`#FDECEA`** | `#3A1219` → **`#3A1712`** |

- **Resultado:** distinción en el peor caso de **13.3** en claro (antes 5.7) y **11.9** en oscuro (antes 1.2). Todos los contrastes siguen ≥ 4.5:1.
- El verde azulado sigue leyéndose como «bien» o «listo» en salud (la asociación con el uniforme clínico lo refuerza), y el rojo anaranjado sigue siendo inequívocamente «error» (ISO 3864).

### C2 · Alto — «No asistió» en rojo: fatiga de alarmas y estigma

- **Qué:** en software clínico el rojo se reserva para riesgo o urgencia (alergias, valores críticos, errores). Usarlo para algo cotidiano como una inasistencia (varias al día):
  1. Entrena al personal a ignorar el rojo, lo que se conoce como fatiga de alarmas.
  2. Marca al paciente como «problema».
- **Propuesta:** «No asistió» pasa a chip **neutro** (contorno `--muted`) con un icono ⊘ y el texto. El rojo (`--danger`) queda solo para:
  - errores del sistema;
  - acciones destructivas (cancelar cita, firmar como acción irreversible);
  - riesgo clínico (C4).

### C3 · Alto — Acento por defecto: violeta → índigo

- **Qué:** el violeta `#4E3D8F` funciona técnicamente, pero:
  1. En México el morado tiene asociación con el luto (Día de Muertos, Cuaresma). En salud es un riesgo de connotación bajo-medio, aunque real.
  2. Para un sector que pide confianza, la familia azul es la más reconocida.

  El acento por defecto se ve en el alta de clínicas, en las pantallas de plataforma y en las clínicas que aún no eligen color.
- **Propuesta:** **índigo `#2D3E8C`** (claro, 9.6:1 con texto blanco) / **`#97A3EE`** (oscuro, 8.1:1 con texto tinta; enlaces en `#B0B9F3`, 9.4:1).
- **Por qué no un azul medio** como `#24508F`: con el nuevo verde azulado de éxito queda a ΔE 4.8 con daltonismo, y un botón primario podría confundirse con un estado «Llegó». El índigo se separa del éxito (9.2–9.6) y del error (≥ 16).

### C4 · Medio — Reservar una señal propia para riesgo clínico (Sprint 5)

- **Qué:** hoy el amarillo significa «cambió o requiere atención» (operativo). Cuando llegue el expediente aparecerán alertas clínicas (alergias, antecedentes de riesgo) que **no** deben compartir el color de una reprogramación.
- **Propuesta:** reservar desde ya el nombre del token `--critical`: relleno sólido de la familia del error, con icono y texto, y solo para datos clínicos. Se define en la HU del Sprint 5; ahora solo se aparta el significado.

### C5 · Medio — Colores de clínica que imitan un estado

- **Qué:** si una clínica elige un acento cercano a éxito, error o amarillo (ΔE < 10 en el peor caso), su botón principal o la cabecera del pase pueden leerse como un estado. Ejemplos: un consultorio dental con rojo, una nutrióloga con verde.
- **Propuesta (para D-F0-31):** al elegir el color, `deriveAccent` calcula esa distancia. Si es baja, muestra un aviso con 2–3 alternativas cercanas, sin bloquear la elección. El acento nunca se usa en estados, así que el riesgo es de claridad, no de seguridad.

### C6 · Bajo — No usar la cruz roja

- **Qué:** el emblema de la cruz roja está protegido por ley en México (Ley para el Uso y Protección de la Denominación y del Emblema de la Cruz Roja, DOF 2014). Su uso decorativo es un error frecuente en software de salud.
- **Propuesta:** prohibir la cruz roja (y la cruz griega en rojo sobre blanco) en iconos, logos por defecto y favicons. Usar iconografía neutra: calendario, persona, expediente.

### C7 · Bajo — Amarillo: mantener, con disciplina

- **Qué:** el amarillo `#FFD400` coincide con la convención ISO de «precaución», y la distinción con daltonismo es excelente (≥ 36). Solo pierde fuerza si se usa para lo que no es atención.
- **Propuesta:** sin cambios de valor. La regla se mantiene: solo cambios sin ver, solicitudes por confirmar y sus contadores.

### C8 · Informativo — Los neutros son adecuados para salud

- Los grises fríos (`#F4F5F7`, `#0F1419`, `#4D5560`) evitan dos errores típicos del sector:
  - el «verde hospital» que se percibe estéril y frío;
  - el blanco puro a pantalla completa que deslumbra en recepciones con mucha luz.
- El texto principal supera 7:1, lo que favorece a usuarios mayores.
- El modo oscuro tiene valor real en salud: cabinas de fisioterapia y consultorios de psicología con luz tenue.
- **Sin cambios.**

---

## 4. Paleta resultante si se aprueba todo

| Token | Claro | Oscuro |
|---|---|---|
| `--accent` (por defecto) | `#2D3E8C` · texto `#FFFFFF` | `#97A3EE` · texto `#0B0D10` · enlaces `#B0B9F3` |
| `--success` / `--success-surface` | `#00696E` / `#E0F2F2` | `#6BCFD6` / `#0E2A2D` |
| `--danger` / `--danger-surface` | `#B42318` / `#FDECEA` | `#FF9B85` / `#3A1712` |
| `--warning`, neutros, `--focus` | sin cambios | sin cambios |
| `--critical` | reservado (Sprint 5) | reservado (Sprint 5) |

Cambios de uso: «No asistió» pasa a neutro con icono (C2). Prohibida la cruz roja (C6). Aviso de colisión al elegir el color de la clínica (C5, se integra en D-F0-31).

---

## 5. Si se aprueba, se actualiza

- `identidad-visual.md` §3.1, §3.2, §4 y §14.
- Los bocetos de referencia (hoy `referencia-agenda.html`, oficial con cristal, y `archivo/referencia-agenda-clasica.html`).
- La prueba Vitest de contraste: añadir la matriz de distinción con daltonismo (ΔE ≥ 10 en el peor caso entre éxito, error, amarillo y acento por defecto).
- Registro de decisiones en `docs/02` §10.
