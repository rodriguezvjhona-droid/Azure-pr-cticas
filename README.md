# Azure paso a paso 04 · Proyecto para ensayar

**Reto:** construye y despliega una API REST de tareas. Al terminar habrás consumido una API, creado un endpoint, conectado PostgreSQL, hecho consultas con parámetros y desplegado un contenedor en Azure.

## Arquitectura objetivo

Cliente (curl/Postman) → Azure Container Apps (API Node.js) → PostgreSQL Flexible Server. La imagen Docker se guarda en Azure Container Registry (ACR). La configuración sensible vive en Key Vault o en secretos del entorno de ejecución, nunca en el código.

## Requisitos funcionales

- `GET /health`: devuelve estado sin información sensible.
- `GET /api/tasks?completed=true&limit=10`: filtra y pagina.
- `GET /api/tasks/:id`: obtiene una tarea o 404.
- `POST /api/tasks`: crea tarea y devuelve 201.
- `PATCH /api/tasks/:id`: modifica título o estado.
- `DELETE /api/tasks/:id`: borra y devuelve 204 o 404.
- Validación de entrada, manejo consistente de errores, consultas parametrizadas y pruebas automatizadas.

Elige Node.js con Express/NestJS o Python con FastAPI. Usa `pg` para PostgreSQL en Node, o el driver psycopg en Python. Para el primer intento, implementa solo Node.js + Express para reducir piezas.

## Estructura sugerida

~~~text
api-tareas/
├── src/
│   ├── app.js
│   ├── db.js
│   ├── routes/tasks.js
│   └── validation/tasks.js
├── migrations/001_create_tasks.sql
├── test/tasks.test.js
├── Dockerfile
├── .dockerignore
├── .env.example
└── README.md
~~~

## Fase A · Construye en local

1. Crea una aplicación mínima con `GET /health`.
2. Añade un pool PostgreSQL único por proceso; configuración por entorno y TLS validado.
3. Ejecuta la migración:

~~~sql
CREATE TABLE tasks (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 160),
  completed BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX tasks_completed_created_idx ON tasks (completed, created_at DESC);
~~~

4. Implementa cada endpoint. En el POST utiliza `INSERT ... RETURNING`; en GET usa filtros opcionales parametrizados; en PATCH construye cambios con una lista permitida de columnas, nunca con SQL arbitrario del cliente.
5. Añade tests: lista vacía, creación válida, título vacío/largo, ID mal formado, ID inexistente y error temporal de DB.
6. Ejecuta las pruebas localmente y prueba a mano:

~~~bash
curl -i http://localhost:3000/health
curl -i 'http://localhost:3000/api/tasks?completed=false&limit=5'
curl -i -X POST http://localhost:3000/api/tasks \
  -H 'Content-Type: application/json' -d '{"title":"Repasar SQL"}'
curl -i http://localhost:3000/api/tasks/1
curl -i -X PATCH http://localhost:3000/api/tasks/1 \
  -H 'Content-Type: application/json' -d '{"completed":true}'
curl -i -X DELETE http://localhost:3000/api/tasks/1
~~~

Confirma códigos HTTP y revisa directamente en PostgreSQL que cada consulta produjo el resultado esperado.

## Fase B · Conteneriza

- Crea un Dockerfile multi-stage o pequeño, ejecuta como usuario sin privilegios y escucha en `0.0.0.0` usando el puerto de entorno.
- Añade health check y `.dockerignore`; no copies `.env`, certificados privados ni credenciales dentro de la imagen.
- Construye y ejecuta localmente; confirma que el contenedor conecta a tu DB de laboratorio usando variables seguras.

## Fase C · Despliega en Azure

1. Selecciona explícitamente la suscripción y crea un grupo exclusivo de práctica.
2. Crea PostgreSQL Flexible Server en región disponible. Restringe red: no uses acceso público abierto a todos; elige networking compatible con Container Apps.
3. Crea ACR, construye/etiqueta imagen por commit SHA y publícala.
4. Despliega Container Apps con un número mínimo de réplicas apropiado para práctica. Configura puerto, liveness/readiness probes y escala con límites.
5. Conecta el contenedor a PostgreSQL por TLS. Usa Key Vault/secretos del servicio y una identidad administrada siempre que sea compatible; asigna solo los roles necesarios.
6. Prueba el hostname HTTPS desde tu máquina. Revisa logs y Application Insights, evitando secretos y datos sensibles.
7. Prueba una migración de esquema y un rollback de aplicación. Documenta qué harías ante una migración fallida.

No copies la cadena de conexión al repo, al Dockerfile, al workflow ni a logs. GitHub Actions debe usar OpenID Connect (OIDC) con permisos mínimos cuando automatices el despliegue; no guardes una clave Azure permanente si puedes federar identidad.

## Fase D · CI/CD

Crea un workflow en `.github/workflows/deploy.yml`:

1. En cada pull request: instala dependencias, lint, tests y build de Docker.
2. En merge a `main`: autentica por OIDC, publica imagen inmutable en ACR y actualiza Container Apps.
3. Configura permisos mínimos, ambiente protegido y concurrencia para evitar dos despliegues simultáneos.
4. Conserva la versión anterior para rollback; nunca uses `latest` como único identificador de release.
5. Haz que la migración sea una etapa explícita y revisada.

## Reto de consultas

Usa SQL parametrizado y añade estas funcionalidades:

1. Búsqueda por fragmento de título.
2. Paginación determinista por `created_at, id`.
3. Endpoint de estadísticas con `COUNT` y agrupación por estado.
4. Relación usuario-tarea y consulta `JOIN`.
5. Prueba un índice con `EXPLAIN` y escribe por qué ayuda o no.
6. Implementa transacción para crear una tarea y una entrada de auditoría juntas.

## Criterios de éxito

- API accesible por HTTPS; endpoints producen contratos y códigos correctos.
- CRUD persiste en PostgreSQL y las consultas usan placeholders.
- TLS está validado, red restringida y secretos fuera de Git.
- Docker corre como usuario no root y no contiene credenciales.
- CI pasa en pull request y el despliegue está repetible.
- README explica arquitectura, variables de entorno, migración, pruebas, costos y rollback.

## Registro de ensayo

Antes de desplegar, anota tu predicción:

| Operación | SQL que esperas | Estado HTTP | Lo que ocurrió |
|---|---|---|---|
| Listar vacío | SELECT ... | 200 | |
| Crear tarea | INSERT ... RETURNING | 201 | |
| Buscar ID ausente | SELECT ... | 404 | |
| Marcar completada | UPDATE ... RETURNING | 200 | |
| Borrar tarea | DELETE ... RETURNING | 204 | |

## Control de costos y limpieza

Container Apps, ACR, PostgreSQL, almacenamiento, logs, IPs y transferencia pueden generar cargos. Revisa precios, región y límites antes de cada despliegue. Al acabar, borra el grupo dedicado y comprueba el resultado:

~~~bash
az group delete --name rg-azure-lab --yes --no-wait
az group exists --name rg-azure-lab
~~~

No borres grupos compartidos. Detener la app no necesariamente elimina los cargos de PostgreSQL, almacenamiento o registro.

## Ramas de esta ruta

- `azure/01-consumir-api`: consumir APIs desde Node y Python.
- `azure/02-crear-api`: crear y probar una API HTTP con Azure Functions.
- `azure/03-postgresql-consultas`: conectar PostgreSQL, TLS y consultas SQL.
- `azure/04-proyecto-api-postgres`: este reto integrador, que incluye las etapas anteriores.

