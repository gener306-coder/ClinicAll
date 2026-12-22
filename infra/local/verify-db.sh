#!/usr/bin/env bash
# Verifica los roles y permisos de la base local (HU-S0-02 CA-02 y CA-03; D-F0-23).
#
# Uso, desde la raíz del repositorio, con el entorno levantado:
#   bash infra/local/verify-db.sh                        # entorno de desarrollo (compose.yaml)
#   bash infra/local/verify-db.sh compose.testing.yaml   # entorno de pruebas
#
# Sale con código 0 si todo pasa y 1 si algo falla.
# Usa una tabla temporal `zz_privilege_check` que crea y borra el owner.

set -uo pipefail   # sin -e: varias comprobaciones esperan a propósito un error de permisos

cd "$(dirname "$0")/../.." || exit 2
COMPOSE_FILE_ARG="${1:-compose.yaml}"

if [[ ! -f .env ]]; then
  echo "✗ No existe .env. Créalo con: cp .env.example .env" >&2
  exit 2
fi
set -a; source .env; set +a

PASS=0
FAIL=0

# Ejecuta SQL dentro del contenedor conectándose por TCP (-h 127.0.0.1), es decir,
# con usuario y contraseña de verdad, igual que lo hará la aplicación.
sql_as() {
  local user="$1" pass="$2" query="$3"
  docker compose -f "$COMPOSE_FILE_ARG" exec -T -e PGPASSWORD="$pass" postgres \
    psql -h 127.0.0.1 -U "$user" -d "$POSTGRES_DB" --no-psqlrc -v ON_ERROR_STOP=1 -tA -c "$query" 2>&1
}

# Debe funcionar y devolver exactamente `expected`.
expect_value() {
  local label="$1" expected="$2" user="$3" pass="$4" query="$5" out
  out="$(sql_as "$user" "$pass" "$query")"
  if [[ "$out" == "$expected" ]]; then
    echo "  ✓ $label"; PASS=$((PASS + 1))
  else
    echo "  ✗ $label → esperado '$expected', obtenido: $out"; FAIL=$((FAIL + 1))
  fi
}

# Debe funcionar (sin error).
expect_ok() {
  local label="$1" user="$2" pass="$3" query="$4" out
  if out="$(sql_as "$user" "$pass" "$query")"; then
    echo "  ✓ $label"; PASS=$((PASS + 1))
  else
    echo "  ✗ $label → falló: $out"; FAIL=$((FAIL + 1))
  fi
}

# Debe FALLAR con "permission denied" (y no por otro motivo).
expect_denied() {
  local label="$1" user="$2" pass="$3" query="$4" out
  if out="$(sql_as "$user" "$pass" "$query")"; then
    echo "  ✗ $label → se permitió y debía rechazarse"; FAIL=$((FAIL + 1))
  elif [[ "$out" == *"permission denied"* ]]; then
    echo "  ✓ $label (permiso denegado, como se espera)"; PASS=$((PASS + 1))
  else
    echo "  ✗ $label → falló por otro motivo: $out"; FAIL=$((FAIL + 1))
  fi
}

OWNER="$CLINICALL_OWNER_USER"; OWNER_PASS="$CLINICALL_OWNER_PASSWORD"
APP="$CLINICALL_APP_USER";     APP_PASS="$CLINICALL_APP_PASSWORD"
SUPER="$POSTGRES_USER";        SUPER_PASS="$POSTGRES_PASSWORD"

cleanup() { sql_as "$OWNER" "$OWNER_PASS" "DROP TABLE IF EXISTS zz_privilege_check;" >/dev/null; }
trap cleanup EXIT

echo "Verificando la base '$POSTGRES_DB' ($COMPOSE_FILE_ARG)…"

echo "CA-02 · Roles y propietarios"
expect_value "existen los roles '$OWNER' y '$APP'" "2" "$SUPER" "$SUPER_PASS" \
  "SELECT count(*) FROM pg_roles WHERE rolname IN ('$OWNER', '$APP');"
expect_value "la base pertenece a '$OWNER'" "$OWNER" "$SUPER" "$SUPER_PASS" \
  "SELECT pg_get_userbyid(datdba) FROM pg_database WHERE datname = '$POSTGRES_DB';"
expect_value "'$APP' no es superusuario ni crea bases o roles" "f" "$SUPER" "$SUPER_PASS" \
  "SELECT rolsuper OR rolcreatedb OR rolcreaterole FROM pg_roles WHERE rolname = '$APP';"

echo "CA-03 · La aplicación no puede crear tablas"
expect_denied "'$APP' ejecuta CREATE TABLE" "$APP" "$APP_PASS" \
  "CREATE TABLE zz_should_not_exist (id int);"

echo "D-F0-23 · Privilegios por defecto sobre tablas del owner"
expect_ok "'$OWNER' crea una tabla de verificación" "$OWNER" "$OWNER_PASS" \
  "CREATE TABLE zz_privilege_check (id int PRIMARY KEY, note text);"
expect_ok "'$APP' hace INSERT" "$APP" "$APP_PASS" \
  "INSERT INTO zz_privilege_check (id, note) VALUES (1, 'ficticio');"
expect_value "'$APP' hace SELECT" "ficticio" "$APP" "$APP_PASS" \
  "SELECT note FROM zz_privilege_check WHERE id = 1;"
expect_ok "'$APP' hace UPDATE" "$APP" "$APP_PASS" \
  "UPDATE zz_privilege_check SET note = 'actualizado' WHERE id = 1;"
expect_denied "'$APP' hace DELETE" "$APP" "$APP_PASS" \
  "DELETE FROM zz_privilege_check WHERE id = 1;"

echo
echo "Resultado: $PASS pasan, $FAIL fallan."
[[ "$FAIL" -eq 0 ]]
