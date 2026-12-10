# Azure práctico para backend

Ruta de aprendizaje práctica desde cero para backend con Node.js/NestJS o Python, Docker y PostgreSQL. Cada módulo contiene conceptos, objetivos, una práctica incremental y una sección de control de costos. Completa los módulos en orden; usa nombres únicos y etiquetas para identificar los recursos.

## Ruta paso a paso

| Etapa | Resultado |
|---|---|
| 01 · Fundamentos y CLI | Cuenta/suscripción identificada, grupo de recursos y manejo básico de `az`. |
| 02 · Redes y seguridad | VNet, subredes, NSG y secretos en Key Vault con acceso mínimo. |
| 03 · Cómputo y contenedores | VM Linux de laboratorio, App Service y contenedor en ACR + Container Apps. |
| 04 · Datos y almacenamiento | PostgreSQL Flexible Server y Blob Storage con acceso seguro. |
| 05 · Proyecto final | API REST en NestJS o Python, Docker, PostgreSQL Azure y CI/CD de GitHub Actions. |

## Antes de empezar

- Crea una cuenta de [Azure Free](https://azure.microsoft.com/free/) o verifica la elegibilidad de [Azure for Students](https://azure.microsoft.com/free/students/). Beneficios, límites y disponibilidad cambian; confirma las condiciones vigentes en el portal.
- Instala Azure CLI, Git, Docker y el runtime elegido. Inicia sesión con `az login` y selecciona explícitamente la suscripción de laboratorio.
- Define una región disponible, un prefijo de recursos y una etiqueta, por ejemplo `owner=aprendizaje`. Usa recursos pequeños y revisa precios antes de crear servicios.
- Nunca subas claves, contraseñas, tokens, archivos `.env` reales ni credenciales de service principal. Para GitHub Actions usa federación de identidad (OIDC) cuando esté configurada.

## Flujo recomendado

1. Lee teoría y objetivos del módulo.
2. Ejecuta cada comando de forma consciente; sustituye los valores entre `<...>`.
3. Guarda comandos/notas sin secretos en el módulo correspondiente.
4. Comprueba el resultado en Azure Portal y con CLI.
5. Completa el control de costos: elimina recursos al terminar y confirma que no quede nada facturable.

## Regla de costos

Los créditos y ofertas gratuitas no garantizan que todos los recursos sean gratis. Revisa precios, cuotas, región, almacenamiento, IPs públicas y cargos de red. Al final de cada práctica elimina el grupo completo si ya no necesitas conservar sus recursos:

~~~bash
az group delete --name rg-azure-lab --yes --no-wait
~~~

Comprueba después con `az group exists --name rg-azure-lab`. No borres un grupo que contenga recursos ajenos al laboratorio.

## Estructura

~~~text
azure-learning/
├── README.md
├── .gitignore
├── scripts/
│   ├── crear_estructura.sh
│   └── Crear-Estructura.ps1
└── modulos/
    ├── 01-fundamentos-cli/README.md
    ├── 02-redes-seguridad/README.md
    ├── 03-computo-contenedores/README.md
    ├── 04-bases-datos-storage/README.md
    └── 05-proyecto-final/README.md
~~~

## Progresión sugerida

No avances al proyecto final hasta poder explicar qué recurso crea cada comando, en qué suscripción/región queda, cómo se autentica la aplicación y cómo se destruye el entorno. Repite prácticas en un grupo temporal para evitar acumulación de costos.

## Ruta práctica de APIs

También puedes seguir las ramas de ejercicios en orden: [consumir una API](https://github.com/rodriguezvjhona-droid/Azure-pr-cticas/tree/azure/01-consumir-api), [crear una API en Azure Functions](https://github.com/rodriguezvjhona-droid/Azure-pr-cticas/tree/azure/02-crear-api), [PostgreSQL y consultas](https://github.com/rodriguezvjhona-droid/Azure-pr-cticas/tree/azure/03-postgresql-consultas) y [proyecto integrador](https://github.com/rodriguezvjhona-droid/Azure-pr-cticas/tree/azure/04-proyecto-api-postgres). Cada rama hereda las anteriores.
