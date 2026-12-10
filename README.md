# Azure paso a paso 02 · Crear tu propia API

**Meta:** recibir solicitudes HTTP en un endpoint tuyo, devolver JSON y probar métodos/estados localmente. Esta práctica usa Azure Functions con el modelo Node.js v4; luego podrás aplicar los mismos conceptos a NestJS en Container Apps.

## 1. Cómo se procesa una solicitud

Cliente → URL y método → ruta/handler → validación → lógica → respuesta HTTP.

Diseña primero estos contratos:

| Método y ruta | Uso | Estado típico |
|---|---|---|
| GET `/api/health` | Verificar que la API está viva | 200 |
| GET `/api/greetings/{name}` | Leer por identificador | 200 o 404 |
| POST `/api/greetings` | Crear a partir de JSON | 201 o 400 |

`401` indica que falta autenticación, `403` que el usuario no tiene permiso, `409` un conflicto y `500` un error inesperado. No devuelvas stack traces al cliente.

## 2. Prepara el proyecto local

Instala Node.js LTS y Azure Functions Core Tools según la guía oficial. En una terminal:

```bash
func init api-azure --worker-runtime node --model V4
cd api-azure
func new --template "HTTP trigger" --name health
```

Abre el archivo generado. El modelo v4 registra handlers desde código con `@azure/functions`; revisa la versión generada por Core Tools en vez de copiar una plantilla antigua.

## 3. Implementa un endpoint de salud

Ajusta el handler generado para que responda JSON y permita solo GET. La forma esencial en Node.js v4 es:

```js
const { app } = require("@azure/functions");

app.http("health", {
  methods: ["GET"],
  authLevel: "anonymous",
  handler: async (_request, context) => {
    context.log("health check");
    return {
      status: 200,
      jsonBody: { status: "ok" },
      headers: { "content-type": "application/json" },
    };
  },
});
```

El endpoint de salud no debe revelar variables, versiones secretas ni detalles internos. Para un endpoint real con datos privados, define autenticación adecuada; `anonymous` aquí es solo para el health check local.

## 4. Ejecuta y prueba

```bash
func start
curl -i http://localhost:7071/api/health
```

Espera HTTP 200 y `{"status":"ok"}`. Cambia el método a POST y observa qué responde. Prueba también una ruta inexistente.

## 5. Añade un recurso sencillo

Implementa `GET /api/greetings/{name}` que valide el nombre y responda:

```json
{"message":"Hola, Ana"}
```

Después agrega `POST /api/greetings` con JSON `{"name":"Ana"}`. Rechaza cuerpo vacío, tipo incorrecto o nombre mayor de 80 caracteres con 400. No confíes en que el cliente envíe datos válidos.

Prueba:

```bash
curl -i http://localhost:7071/api/greetings/Ana
curl -i -X POST http://localhost:7071/api/greetings \
  -H 'Content-Type: application/json' -d '{"name":"Ana"}'
curl -i -X POST http://localhost:7071/api/greetings \
  -H 'Content-Type: application/json' -d '{}'
```

## 6. Publica en Azure

1. Crea un grupo de recursos exclusivo para la práctica.
2. Elige un plan/región compatibles y revisa precios/quotas antes de desplegar.
3. Crea la Function App y su cuenta de almacenamiento requerida siguiendo el quickstart oficial para tu sistema operativo y versión de Node.
4. Despliega con Core Tools y prueba el hostname HTTPS publicado.
5. Configura Application Insights o logs para observar solicitudes, sin registrar secretos ni cuerpos sensibles.
6. Si la API deja de ser solo demostrativa, agrega autenticación, autorización, límites de solicitud y validación.

## Entregable

Sube el código sin `local.settings.json`, un README con endpoints/métodos/ejemplos, capturas sin tokens y una tabla de pruebas con casos válidos e inválidos. En Azure Functions, `local.settings.json` contiene configuración local y no debe versionarse.

## Control de costos

El plan de hosting, almacenamiento asociado, telemetría y tráfico tienen condiciones y cargos distintos según SKU/región/uso. Revisa el estimador de Azure y elimina el grupo de prueba al acabar:

```bash
az group delete --name rg-azure-lab --yes --no-wait
az group exists --name rg-azure-lab
``

Borra solo el grupo creado para la práctica. Desplegar esta guía no crea recursos automáticamente.

## Referencias

- [Desarrollo Azure Functions con Node.js](https://learn.microsoft.com/azure/azure-functions/functions-reference-node)
- [Quickstart: crear una función HTTP con Node.js](https://learn.microsoft.com/azure/azure-functions/create-first-function-cli-node)
- [Configuración de aplicaciones de Azure Functions](https://learn.microsoft.com/azure/azure-functions/functions-app-settings)
