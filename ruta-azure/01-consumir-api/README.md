# Azure paso a paso 01 · Consumir una API

**Meta:** entender una API HTTP y llamar un endpoint desde tu computador antes de desplegar en Azure. En las ramas siguientes construiremos una API propia y la conectaremos a PostgreSQL.

## 1. Conceptos mínimos

- Una API expone recursos mediante URLs y recibe solicitudes HTTP.
- Un método expresa la operación: `GET` lee, `POST` crea, `PATCH` modifica parcialmente y `DELETE` elimina.
- La respuesta incluye un código de estado, encabezados y, a menudo, un cuerpo JSON.
- Query params filtran o paginan (`?limit=5`); path params identifican un recurso (`/posts/3`).
- Una clave de API identifica una aplicación, pero no sustituye autorización ni debe publicarse en Git.

## 2. Prueba primero con curl

Usaremos una API pública de demostración; no envíes datos personales.

```bash
curl -i https://jsonplaceholder.typicode.com/posts/1
curl -i 'https://jsonplaceholder.typicode.com/posts?userId=1'
```

Observa `200`, `Content-Type` y el JSON. Prueba una URL inexistente y compara el código. Para enviar JSON:

```bash
curl -i -X POST https://jsonplaceholder.typicode.com/posts \
  -H 'Content-Type: application/json' \
  -d '{"title":"practica","body":"hola API","userId":1}'
```

El servicio de demostración puede simular escrituras; no asumas que persiste los datos.

## 3. Llama la API desde Node.js

Requiere Node.js moderno con `fetch` integrado.

```js
const url = new URL("https://jsonplaceholder.typicode.com/posts");
url.searchParams.set("userId", "1");

const response = await fetch(url, {
  headers: { accept: "application/json" },
});

if (!response.ok) {
  throw new Error(`API respondió ${response.status}`);
}

const posts = await response.json();
console.log(posts.slice(0, 3));
```

Guárdalo como `api-demo.mjs` y ejecuta `node api-demo.mjs`. Añade un `AbortSignal.timeout(5000)` para poner un límite a la espera y captura errores de red.

## 4. Alternativa en Python

```python
import requests

response = requests.get(
    "https://jsonplaceholder.typicode.com/posts",
    params={"userId": 1},
    timeout=5,
)
response.raise_for_status()
posts = response.json()
print(posts[:3])
```

Instala el cliente si hace falta con `python -m pip install requests`. No omitas timeout ni la comprobación de estado.

## 5. Ejercicio guiado

1. Obtén la lista de posts del usuario 2.
2. Imprime solo `id`, `title` y `userId`.
3. Si la respuesta no es 2xx, muestra el estado sin imprimir tokens ni encabezados secretos.
4. Crea una función que reciba una URL base y un `userId`; valida que el ID sea positivo.
5. Prueba timeout, DNS inválido y una respuesta 404.
6. Escribe un README con método, URL, parámetros, estado esperado y ejemplo de respuesta.

### Reto

Consume otra API pública que documente su autenticación. Guarda la clave solo en una variable de entorno local (por ejemplo `API_TOKEN`), crea `.env.example` sin valor real y confirma que `.env` está excluido por `.gitignore`.

## Qué aprendiste

Puedes describir el viaje request → servidor → response, construir URLs con parámetros, leer JSON y distinguir error HTTP de error de conexión. En la rama 02, tu backend será quien reciba las solicitudes.

## Control de costos

Este módulo consume una API pública y ejecuta código local: no crea recursos Azure. Para evitar cargos accidentales, confirma la suscripción antes de seguir y usa el grupo de laboratorio en los módulos que sí despliegan:

```bash
az account show --output table
az group delete --name rg-azure-lab --yes --no-wait
``

Elimina solo el grupo de laboratorio que hayas creado; no ejecutes el borrado si contiene recursos ajenos.

## Referencias

- [Azure REST API guidelines](https://learn.microsoft.com/azure/architecture/best-practices/api-design)
- [Azure Functions Node.js developer reference](https://learn.microsoft.com/azure/azure-functions/functions-reference-node)
