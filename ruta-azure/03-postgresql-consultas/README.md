# Azure paso a paso 03 · PostgreSQL, conexión y consultas

**Meta:** conectar una API Node.js a Azure Database for PostgreSQL Flexible Server y practicar SQL de lectura y escritura segura.

## 1. Aprende SQL localmente primero

En una base local, ejecuta:

~~~sql
CREATE TABLE tasks (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 160),
  completed BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
INSERT INTO tasks (title) VALUES ('Estudiar SELECT'), ('Conectar API');
SELECT id, title, completed FROM tasks ORDER BY id;
SELECT id, title FROM tasks WHERE completed = false ORDER BY created_at DESC LIMIT 10;
UPDATE tasks SET completed = true WHERE id = 1;
DELETE FROM tasks WHERE id = 2;
~~~

Identifica tabla, fila, columna, clave primaria, filtro, orden y límite. Practica también COUNT, JOIN, transacciones e índices.

## 2. Crea PostgreSQL de laboratorio en Azure

Confirma suscripción y región; el nombre es globalmente único. Crear PostgreSQL puede generar cargos:

~~~bash
az account show --output table
az group create --name rg-azure-lab --location <REGION>
az postgres flexible-server create \
  --resource-group rg-azure-lab \
  --name <NOMBRE_GLOBAL_UNICO> \
  --location <REGION> \
  --admin-user <ADMIN> \
  --admin-password '<CONTRASENA_SEGURA>' \
  --public-access <TU_IP_PUBLICA>
~~~

Introduce la contraseña de forma segura; no la dejes en el historial del shell. Permite solo la IP necesaria para la práctica y quita esa regla al terminar. Para cargas desplegadas, usa una arquitectura de red privada apropiada y una identidad/usuario de aplicación con permisos limitados. No habilites acceso desde todas las IPs.

Crea la base y conéctate con `psql` o Azure CLI según el quickstart oficial. El servidor requiere conexiones TLS; el cliente debe validar el certificado, no desactives TLS para resolver errores.

## 3. Conecta Node.js

~~~bash
npm install pg
~~~

Configura localmente `DATABASE_URL` y la ruta al certificado raíz aprobado por la guía vigente en variables de entorno. Mantén `.env` fuera de Git y sube solo `.env.example` sin valores reales.

~~~js
import fs from "node:fs";
import pg from "pg";

const pool = new pg.Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: {
    rejectUnauthorized: true,
    ca: fs.readFileSync(process.env.PGSSLROOTCERT, "utf8"),
  },
  max: 5,
  connectionTimeoutMillis: 5000,
});

const result = await pool.query(
  "SELECT id, title, completed FROM tasks WHERE completed = $1 ORDER BY id LIMIT $2",
  [false, 10],
);
console.log(result.rows);
await pool.end();
~~~

Adapta TLS y certificados a la versión actual del driver y la documentación Azure. No uses `rejectUnauthorized: false`. En una API de larga ejecución reutiliza un pool y ciérralo al apagar el proceso; no crees uno por solicitud.

## 4. API CRUD y consultas

| Endpoint | Consulta | Respuesta esperada |
|---|---|---|
| GET `/api/tasks?completed=false` | SELECT filtrado | 200 + lista |
| GET `/api/tasks/:id` | SELECT por id | 200 o 404 |
| POST `/api/tasks` | INSERT ... RETURNING | 201 |
| PATCH `/api/tasks/:id` | UPDATE ... RETURNING | 200 o 404 |
| DELETE `/api/tasks/:id` | DELETE ... RETURNING | 204 o 404 |

Usa siempre parámetros del driver: `pool.query("SELECT * FROM tasks WHERE id = $1", [id])`. Nunca pegues valores del usuario dentro del SQL; parametrizar evita inyección SQL. Valida tipos, límites y formato de IDs antes de consultar.

~~~js
const { rows } = await pool.query(
  "INSERT INTO tasks (title) VALUES ($1) RETURNING id, title, completed, created_at",
  [title],
);
~~~

Practica consultas de páginas con LIMIT/OFFSET, conteos con COUNT, relaciones con JOIN, cambios agrupados en una transacción e índices con EXPLAIN. Usa migraciones repetibles para cambios de esquema.

## 5. Errores que debes diagnosticar

- Timeout: revisa firewall/red, DNS y estado del servidor.
- Error TLS: verifica CA, hostname y opciones del driver.
- Fallo de contraseña: revisa credenciales y codificación de caracteres especiales.
- Demasiadas conexiones: reutiliza pool y limita instancias.
- Lentitud: estudia EXPLAIN, filtros, índices y volumen de filas.

## Entregable

API CRUD probada, migración SQL, tests 200/201/400/404, `.env.example` sin secretos y README que explique TLS y conexión. No incluyas contraseñas, `.env` ni dumps con datos personales.

## Control de costos

PostgreSQL puede cobrar cómputo, almacenamiento, backups y disponibilidad según SKU, región y duración. Revisa precios antes de desplegar. Detener el servidor puede dejar almacenamiento facturable; elimina el grupo dedicado cuando termines:

~~~bash
az group delete --name rg-azure-lab --yes --no-wait
az group exists --name rg-azure-lab
~~~

## Referencias oficiales

- [Crear PostgreSQL Flexible Server](https://learn.microsoft.com/azure/postgresql/configure-maintain/quickstart-create-server)
- [Conectar y consultar PostgreSQL](https://learn.microsoft.com/azure/postgresql/connectivity/how-to-connect-query-guide)
- [Conexión TLS segura](https://learn.microsoft.com/azure/postgresql/security/security-tls-how-to-connect)
- [Librerías cliente, incluido Node.js](https://learn.microsoft.com/azure/postgresql/flexible-server/concepts-connection-libraries)
