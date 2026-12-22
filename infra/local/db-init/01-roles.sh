#!/usr/bin/env bash
# Crea los dos roles de base de datos de ClinicAll (D-F0-23, HU-S0-02).
#
# Lo ejecuta automáticamente la imagen oficial de PostgreSQL desde
# /docker-entrypoint-initdb.d/ SOLO la primera vez que arranca con el volumen vacío.
# Para repetirlo: `docker compose down -v` (borra también los datos de desarrollo).
#
# Es un script de shell, no un .sql, porque necesita leer las contraseñas del entorno
# (que Compose toma de .env). Así ninguna contraseña queda escrita en el repositorio.
#
#   clinicall_owner → dueño de la base y del esquema `public`. Con él migra Flyway.
#   clinicall_app   → la aplicación. SELECT/INSERT/UPDATE sobre lo que cree el owner;
#                     sin DELETE (baja lógica garantizada por la BD) y sin crear objetos.

set -euo pipefail

# Falla con un mensaje claro si falta alguna variable.
: "${POSTGRES_USER:?Falta POSTGRES_USER}"
: "${POSTGRES_DB:?Falta POSTGRES_DB}"
: "${CLINICALL_OWNER_USER:?Falta CLINICALL_OWNER_USER}"
: "${CLINICALL_OWNER_PASSWORD:?Falta CLINICALL_OWNER_PASSWORD}"
: "${CLINICALL_APP_USER:?Falta CLINICALL_APP_USER}"
: "${CLINICALL_APP_PASSWORD:?Falta CLINICALL_APP_PASSWORD}"

# Los valores se pasan como variables de psql (-v) y se insertan con :"nombre" (identificador)
# y :'valor' (texto). psql los escapa correctamente: nada de concatenar SQL a mano.
# El heredoc va entre comillas ('SQL') para que bash NO sustituya nada dentro.
psql --no-psqlrc -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  -v db="$POSTGRES_DB" \
  -v owner_user="$CLINICALL_OWNER_USER" -v owner_pass="$CLINICALL_OWNER_PASSWORD" \
  -v app_user="$CLINICALL_APP_USER" -v app_pass="$CLINICALL_APP_PASSWORD" <<'SQL'

-- 1. Roles. LOGIN permite conectarse; por omisión NO son superusuarios
--    ni pueden crear bases ni otros roles.
CREATE ROLE :"owner_user" LOGIN PASSWORD :'owner_pass';
CREATE ROLE :"app_user"   LOGIN PASSWORD :'app_pass';

-- 2. Base de datos: su dueño es el owner. Nadie más se conecta salvo quien lo tenga permitido.
ALTER DATABASE :"db" OWNER TO :"owner_user";
REVOKE ALL ON DATABASE :"db" FROM PUBLIC;
GRANT CONNECT ON DATABASE :"db" TO :"app_user";

-- 3. Esquema `public`: el owner es su dueño (puede crear tablas).
--    La app solo puede "verlo" (USAGE); sin CREATE no puede crear tablas (HU-S0-02 CA-03).
ALTER SCHEMA public OWNER TO :"owner_user";
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO :"app_user";

-- 4. Privilegios por defecto: toda tabla o secuencia que el owner cree en el futuro
--    (las migraciones de Flyway) nace con estos permisos para la app.
--    DELETE no se concede: cada migración lo otorga explícitamente solo en tablas técnicas
--    (refresh_tokens, password_reset_tokens, event_publication; docs/03 §10).
ALTER DEFAULT PRIVILEGES FOR ROLE :"owner_user" IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE ON TABLES TO :"app_user";
ALTER DEFAULT PRIVILEGES FOR ROLE :"owner_user" IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO :"app_user";

SQL

echo "ClinicAll: roles '${CLINICALL_OWNER_USER}' y '${CLINICALL_APP_USER}' creados en '${POSTGRES_DB}'."
