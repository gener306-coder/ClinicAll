# Glosario de comandos · Repaso

Comandos usados hasta HU-S0-02, agrupados por momento del flujo.
Formato de cada entrada: **qué hace · ejemplo · cuidado**.

> En Claude Code, escribir `!` delante de un comando lo ejecuta en la terminal de la sesión y su salida queda en la conversación. Ejemplo: `! git status`.

---

## 1. Configuración inicial (una sola vez por máquina)

| Comando | Qué hace | Cuidado |
|---|---|---|
| `git config --global user.name "Nombre"` | Define el nombre que firma tus commits. | `--global` aplica a todos tus repositorios. |
| `git config --global user.email "correo"` | Define el correo de tus commits. | En repositorios **públicos** el correo es visible: usa el *noreply* de GitHub. |
| `gh auth status` | Dice si GitHub CLI tiene sesión iniciada. | Si no hay sesión: `gh auth login`. |
| `gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"'` | Obtiene tu correo privado *noreply* de GitHub. | Actívalo antes en *Settings › Emails › Keep my email addresses private*. |

---

## 2. Crear y revisar el repositorio

| Comando | Qué hace | Cuidado |
|---|---|---|
| `git init -b main` | Convierte la carpeta en repositorio, con `main` como rama principal. | Solo una vez, en la raíz del proyecto. |
| `git status` | Muestra la rama actual y qué archivos cambiaron, están preparados o son nuevos. | **Úsalo siempre antes de `add` y de `commit`.** |
| `git status -u` | Igual, pero lista **cada archivo** nuevo, no solo la carpeta. | Sin `-u`, una carpeta nueva aparece como una línea aunque tenga muchos archivos. |
| `git status --short` | Versión compacta: `??` nuevo, `M` modificado, `A` preparado. | — |
| `git check-ignore -v <ruta>` | Dice si Git ignora esa ruta y **qué línea del `.gitignore`** la cubre. | Si no imprime nada, la ruta **no** está ignorada. |

---

## 3. Guardar cambios: la «fotografía»

```
carpeta de trabajo ──git add──▶ área de preparación ──git commit──▶ historial
```

| Comando | Qué hace | Cuidado |
|---|---|---|
| `git add <ruta> <ruta>` | Elige qué entra en la próxima fotografía. **No guarda nada todavía.** | Añade por rutas; evita `git add .` sin revisar antes con `git status`. |
| `git commit -m "tipo(ámbito): descripción"` | Toma la fotografía y la guarda en el historial. | Un commit = un tipo de cambio (*Conventional Commits*). |
| `git commit --allow-empty -m "…"` | Crea un commit sin cambios. Lo usamos para probar la protección de `main`. | Solo para pruebas. |
| `git log --oneline` | Historial resumido: un commit por línea. | — |
| `git log --format="%h %an <%ae> %s"` | Historial con hash, autor, correo y mensaje. | Útil para verificar qué correo firmó cada commit. |

### Conventional Commits

`tipo(ámbito opcional): descripción en imperativo, en inglés, sin punto final`

| Tipo | Cuándo |
|---|---|
| `feat` | Funcionalidad nueva |
| `fix` | Corrección de un error |
| `docs` | Solo documentación |
| `chore` | Mantenimiento: configuración, `.gitignore`, dependencias |
| `test` | Solo pruebas |
| `refactor` | Cambio de código sin cambiar comportamiento |
| `ci` | Integración continua |
| `build` | Sistema de construcción (Maven, npm) |

Ejemplos reales: `docs: add phase 0 specification` · `chore(config): add initial repository configuration`.

---

## 4. Ramas

| Comando | Qué hace | Cuidado |
|---|---|---|
| `git switch -c feat/hu-sN-NN-slug` | Crea una rama y te cambia a ella. Los cambios sin commit viajan contigo. | Crea la rama **antes** de trabajar en la HU. |
| `git switch <rama>` | Te cambia a una rama existente. | — |
| `git branch --show-current` | Dice en qué rama estás. | — |
| `git branch -D <rama>` | Borra una rama local **a la fuerza**. | Tras un *squash merge* hace falta `-D`, porque Git no reconoce la rama como fusionada. |

---

## 5. GitHub: subir, PR y fusión

| Comando | Qué hace | Cuidado |
|---|---|---|
| `gh repo create <nombre> --public --source . --remote origin` | Crea el repositorio en GitHub y lo conecta como `origin`. | Público = cualquiera lo ve: sin secretos ni datos reales. |
| `git push -u origin <rama>` | Sube la rama a GitHub. `-u` la vincula para los siguientes `push` y `pull`. | `main` está protegida: un *push* directo es rechazado (es lo correcto). |
| `gh pr create --base main --title "…" --web` | Abre el navegador para crear el PR con la plantilla cargada. | El título del PR será el commit final en `main`: usa *Conventional Commits*. |
| `gh pr merge --squash --delete-branch` | Fusiona el PR juntando todos sus commits en uno y borra la rama remota. | Solo permitimos *squash* (configurado en el repositorio). |
| `git pull` | Trae a tu copia local lo nuevo de GitHub. | Hazlo en `main` después de cada fusión. |

---

## 6. Deshacer y reescribir (con cuidado)

| Comando | Qué hace | Cuidado |
|---|---|---|
| `git reset --soft HEAD~1` | Quita el último commit y **conserva** los cambios preparados. | Seguro para deshacer un commit local. |
| `git reset --hard HEAD~1` | Quita el último commit **y descarta todo el trabajo sin commit**. | ⚠️ Peligroso: lo descartado no se recupera. |
| `git rebase --root --autostash --exec "git commit --amend --no-edit --reset-author"` | Reescribe **todos** los commits con el autor actual. Lo usamos para cambiar el correo. | Solo antes de subir. Reescribir commits ya publicados obliga a todos a rehacer su copia. |

---

## 7. `.gitignore`: patrones que hay que saber leer

| Patrón | Qué cubre |
|---|---|
| `.env` | El archivo `.env` en cualquier carpeta. |
| `.env.*` | Cualquier archivo que empiece por `.env.` y tenga **algo** después: `.env.local`, `.env.example`… |
| `!.env.example` | **Excepción:** vuelve a incluir ese archivo. Debe ir **después** de la regla que lo excluye. |
| `node_modules/` | La carpeta (la `/` final indica carpeta) en cualquier nivel. |
| `backend/target/` | Solo esa ruta concreta. |
| `infra/**/*.tfstate` | `**` significa «cualquier número de subcarpetas». |

Recuerda: Git no guarda carpetas vacías, pero **sí** guarda archivos vacíos. Por eso cada carpeta nueva lleva al menos un archivo, como un `README.md`.

---

## 8. Docker y Docker Compose (HU-S0-02)

Todos desde la raíz del repositorio, donde está `compose.yaml`.

| Comando | Qué hace | Cuidado |
|---|---|---|
| `cp .env.example .env` | Crea tu archivo de credenciales locales a partir de la plantilla. | Cambia los valores `cambia-esto`. `.env` nunca se sube a Git. |
| `docker compose config` | Muestra el `compose.yaml` ya con las variables de `.env` sustituidas. | Útil para detectar una variable que falta antes de arrancar. **Imprime contraseñas: no lo pegues en ningún sitio.** |
| `docker compose up -d` | Descarga las imágenes (la primera vez) y levanta los servicios en segundo plano (`-d`). | Si el puerto 5432 está ocupado por otro PostgreSQL, el contenedor no arranca. |
| `docker compose ps` | Lista los servicios con su estado; `(healthy)` significa que pasó el *healthcheck*. | `(health: starting)` es normal los primeros segundos. |
| `docker compose logs postgres` | Muestra la salida del servicio, incluido el mensaje del script de roles. | Añade `-f` para seguirla en vivo y Ctrl+C para salir. |
| `docker compose exec postgres psql -U postgres -d clinicall` | Abre una consola de PostgreSQL dentro del contenedor. | Sales con `\q`. |
| `docker compose down` | Detiene y elimina los contenedores. **El volumen y los datos se conservan.** | — |
| `docker compose down -v` | Igual, **y borra los volúmenes**: la base vuelve a empezar desde cero. | ⚠️ Pierdes los datos de desarrollo. Es la única forma de volver a ejecutar el script de roles. |
| `docker compose -f compose.testing.yaml up -d` | Usa otro archivo: el entorno efímero de pruebas. | Al bajarlo con `down` no queda nada (datos en memoria). |
| `chmod +x archivo.sh` | Da permiso de ejecución a un script. | La imagen de PostgreSQL ejecuta los `.sh` ejecutables en un proceso propio. |

**Imagen frente a contenedor:** la imagen es el paquete de solo lectura (`postgres:18`); el contenedor es esa imagen en ejecución. **Volumen:** almacenamiento fuera del contenedor que sobrevive a `down`.

---

## 9. Flujo de una HU (directo)

| Paso | Quién | Acción |
|---|---|---|
| 1 | Tú → Claude | `/hu-start HU-SN-NN` |
| 2 | Claude | Crea la rama, escribe código y pruebas, ejecuta los comandos y arregla hasta que todo pase. |
| 3 | Claude | Documenta `docs/HU-SN-NN.md` y hace el repaso corto (puntos clave + preguntas rápidas). |
| 4 | Tú → Claude | `/hu-close HU-SN-NN`: actualiza Engram y el sprint, hace commit, push y PR. |
| 5 | Tú | Revisas el PR y pides (o haces) el *merge* con *squash*. |
