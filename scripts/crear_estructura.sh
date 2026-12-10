#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
mkdir -p "$ROOT"/{scripts,modulos/01-fundamentos-cli,modulos/02-redes-seguridad,modulos/03-computo-contenedores,modulos/04-bases-datos-storage,modulos/05-proyecto-final}

cat > "$ROOT/README.md" <<'EOF'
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

```bash
az group delete --name rg-azure-lab --yes --no-wait
```

Comprueba después con `az group exists --name rg-azure-lab`. No borres un grupo que contenga recursos ajenos al laboratorio.

## Estructura

```text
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
```

## Progresión sugerida

No avances al proyecto final hasta poder explicar qué recurso crea cada comando, en qué suscripción/región queda, cómo se autentica la aplicación y cómo se destruye el entorno. Repite prácticas en un grupo temporal para evitar acumulación de costos.
EOF

cat > "$ROOT/.gitignore" <<'EOF'
# Secretos y configuración local
.env
.env.*
!.env.example
*.pem
*.key
*.pfx
*.p12
secrets/
.azure/
.azureconfig
azureProfile.json

# Node.js
node_modules/
dist/
coverage/
npm-debug.log*

# Python
__pycache__/
*.py[cod]
.venv/
venv/
.pytest_cache/
.mypy_cache/

# Docker/local state
.docker/
*.log

# IDE y sistema
.vscode/
.idea/
.DS_Store
Thumbs.db
EOF

cat > "$ROOT/modulos/01-fundamentos-cli/README.md" <<'EOF'
# Módulo 01 · Fundamentos y CLI

## Teoría clave

Azure organiza recursos bajo una **suscripción** asociada a facturación y límites. Un **grupo de recursos** es un contenedor lógico para recursos con ciclo de vida común; su ubicación es la de los metadatos del grupo, no necesariamente la de cada recurso. Una región es una ubicación de despliegue. Azure CLI (`az`) permite consultar y administrar estos objetos desde terminal.

Azure Free y Azure for Students tienen condiciones, créditos, cuotas y servicios elegibles que pueden cambiar. Una oferta gratuita no vuelve gratis cualquier recurso ni evita cargos al exceder límites.

## Objetivos

- Iniciar sesión y distinguir tenant, suscripción, región y grupo de recursos.
- Consultar la suscripción activa y elegir la correcta.
- Crear, inspeccionar y eliminar un grupo de laboratorio.

## Práctica

```bash
az login
az account list --output table
az account show --output table
az account set --subscription "<SUBSCRIPTION_ID>"
az group create --name rg-azure-lab --location <REGION> --tags owner=aprendizaje entorno=lab
az group show --name rg-azure-lab --output table
az configure --defaults group=rg-azure-lab location=<REGION>
az group list --output table
```

Guarda el ID de suscripción solo en tus notas privadas si es necesario. Ejecuta `az account show` antes de cualquier despliegue para confirmar el contexto.

## Control de costos

El grupo vacío no suele generar cargos, pero sus recursos sí. Al finalizar, inspecciona y elimina solo el grupo de práctica:

```bash
az resource list --resource-group rg-azure-lab --output table
az group delete --name rg-azure-lab --yes --no-wait
az group exists --name rg-azure-lab
```
EOF

cat > "$ROOT/modulos/02-redes-seguridad/README.md" <<'EOF'
# Módulo 02 · Redes y seguridad básica

## Teoría clave

Una **VNet** define una red privada direccionable en Azure. Las **subredes** dividen su espacio IP para separar cargas. Un **NSG** contiene reglas de entrada/salida aplicadas a subredes o interfaces; aplica mínimo privilegio y evita abrir puertos a Internet sin necesidad. **Key Vault** almacena secretos, claves y certificados; concede acceso mediante identidades administradas o roles adecuados, no mediante secretos pegados al código.

La conectividad privada depende de DNS, rutas y reglas. La existencia de una VNet no vuelve automáticamente privado un servicio PaaS.

## Objetivos

- Diseñar un rango CIDR sin solaparlo con redes existentes.
- Crear VNet, subred y NSG con reglas deliberadas.
- Crear un Key Vault y comprender permisos de acceso sin imprimir secretos.

## Práctica

```bash
az network vnet create -g rg-azure-lab -n vnet-lab --address-prefix 10.20.0.0/16 --subnet-name snet-app --subnet-prefix 10.20.1.0/24
az network nsg create -g rg-azure-lab -n nsg-app
az network vnet subnet update -g rg-azure-lab --vnet-name vnet-lab -n snet-app --network-security-group nsg-app
az network nsg rule list -g rg-azure-lab --nsg-name nsg-app -o table
az keyvault create -g rg-azure-lab -n <NOMBRE_GLOBAL_UNICO> -l <REGION> --enable-rbac-authorization true
```

El nombre de Key Vault debe ser globalmente único. Asigna acceso RBAC al usuario o identidad apropiada desde el portal/CLI según el rol mínimo requerido. Para una práctica, crea un secreto de prueba sin incluir su valor en el repositorio ni en capturas/logs.

## Control de costos

VNet, subredes y NSG suelen no tener costo directo, pero componentes conectados (NAT Gateway, VPN, firewall, IP pública y transferencia) sí pueden cobrar. Key Vault puede facturar operaciones y características. Elimina el entorno al terminar:

```bash
az group delete --name rg-azure-lab --yes --no-wait
```
EOF

cat > "$ROOT/modulos/03-computo-contenedores/README.md" <<'EOF'
# Módulo 03 · Cómputo y contenedores

## Teoría clave

Una **VM Linux** da control del sistema operativo y requiere mantenimiento, parches y configuración de red. **App Service** ejecuta aplicaciones web administradas y abstrae parte de la operación de servidores. **Azure Container Registry (ACR)** guarda imágenes privadas. **Azure Container Apps** ejecuta contenedores como servicio administrado, con escalado y revisiones; es distinto de administrar un clúster Kubernetes directamente.

Una imagen Docker es un artefacto reproducible; configura secretos y variables de entorno en el servicio, nunca dentro de la imagen.

## Objetivos

- Comparar VM, App Service y Container Apps según operación y escala.
- Publicar una imagen en ACR e iniciar una Container App.
- Entender autenticación del registro, puertos y configuración.

## Práctica

1. Crea una API mínima con endpoint `/health` y Dockerfile que escuche en `0.0.0.0`.
2. Prueba localmente con `docker build` y `docker run`.
3. Crea ACR con SKU apropiado para laboratorio, autentícate y publica la imagen.
4. Crea un entorno de Container Apps y despliega la imagen desde ACR usando identidad administrada cuando sea posible.
5. Prueba la URL y revisa logs; elimina la VM de laboratorio si la usaste.

Comandos orientativos (revisa los nombres y requisitos de región antes de ejecutar):

```bash
az acr create -g rg-azure-lab -n <ACR_GLOBAL_UNICO> --sku Basic
az acr login -n <ACR_GLOBAL_UNICO>
docker build -t <ACR_GLOBAL_UNICO>.azurecr.io/api:dev .
docker push <ACR_GLOBAL_UNICO>.azurecr.io/api:dev
```

## Control de costos

VMs encendidas, discos, IPs, ACR, Container Apps con réplicas mínimas y logs pueden generar cargos. Detener una VM no necesariamente elimina costos de discos/IP. Revisa consumo y elimina el grupo al concluir:

```bash
az group delete --name rg-azure-lab --yes --no-wait
```
EOF

cat > "$ROOT/modulos/04-bases-datos-storage/README.md" <<'EOF'
# Módulo 04 · Bases de datos y Storage

## Teoría clave

**Azure Database for PostgreSQL Flexible Server** es PostgreSQL administrado; Azure opera infraestructura y opciones de alta disponibilidad, mientras tú gestionas esquema, usuarios, consultas y respaldo lógico. Evalúa red pública/privada, firewall, TLS, zona, backup y capacidad. La configuración de desarrollo no debe trasladarse a producción sin revisión.

**Azure Blob Storage** guarda objetos no estructurados en cuentas y contenedores. Usa identidad administrada y roles de datos cuando sea posible; configura acceso privado, ciclo de vida y redundancia conscientemente.

## Objetivos

- Desplegar un servidor PostgreSQL de tamaño de laboratorio y conectarse con TLS.
- Guardar credenciales fuera de Git y limitar el acceso de red.
- Crear un contenedor Blob privado y cargar/leer un archivo de muestra.

## Práctica

1. Crea PostgreSQL Flexible Server en una región compatible y el SKU mínimo apropiado.
2. Define acceso solo desde el cliente necesario; evita `0.0.0.0/0` salvo prueba temporal controlada.
3. Conecta con `psql`/cliente usando TLS y una contraseña local no versionada; crea una tabla sencilla.
4. Crea una cuenta de Storage, contenedor privado y carga un archivo de muestra con autenticación de Azure.
5. Prueba borrar el objeto y verifica que el contenedor no permita acceso anónimo.

## Control de costos

PostgreSQL puede cobrar por cómputo, almacenamiento, backups y alta disponibilidad. Storage puede cobrar por capacidad, operaciones, redundancia y salida de datos. Detener un servidor puede conservar almacenamiento facturable; elimina recursos de prueba:

```bash
az group delete --name rg-azure-lab --yes --no-wait
```
EOF

cat > "$ROOT/modulos/05-proyecto-final/README.md" <<'EOF'
# Módulo 05 · Proyecto final integrador

## Teoría clave

La arquitectura conecta un cliente con una API REST contenerizada, una base PostgreSQL administrada y, opcionalmente, Blob Storage. **GitHub Actions** compila, valida y publica artefactos; separa CI (validar/construir) de CD (desplegar). Usa identidad federada OIDC para que el workflow obtenga credenciales de corta duración, asigna permisos mínimos y protege ramas/entornos.

No incluyas contraseñas ni credenciales en YAML, logs, argumentos de comandos o imágenes. Para PostgreSQL usa TLS y una ruta de red restringida; para secretos de aplicación considera Key Vault y una identidad administrada.

## Objetivos

- Implementar API en NestJS o Python con `/health` y operaciones CRUD.
- Contenerizar y ejecutar localmente con configuración externa.
- Desplegar en Azure Container Apps, conectar PostgreSQL Flexible Server y probar persistencia.
- Automatizar validación, build/publicación y despliegue controlado con GitHub Actions.

## Hitos

1. API, pruebas locales y Dockerfile multi-stage.
2. PostgreSQL con esquema/migraciones y usuario de aplicación con privilegios mínimos.
3. ACR y Container App; configura puerto, variables y health probe.
4. Workflow de CI para lint/tests/build y publicación versionada de imagen.
5. Configura OIDC entre GitHub y Microsoft Entra ID; workflow de CD con ambiente protegido y aprobación si corresponde.
6. Documenta diagrama, decisiones, URL, procedimiento de rollback y limpieza.

## Criterios de terminado

- Endpoint `/health` responde correctamente y la API persiste datos en PostgreSQL.
- La imagen se identifica por tag inmutable (idealmente commit SHA).
- Los secretos no aparecen en Git ni en logs.
- El workflow tiene permisos mínimos y el despliegue se puede repetir.
- Existe un procedimiento escrito para volver a una revisión anterior y eliminar recursos.

## Control de costos

Container Apps, ACR, PostgreSQL, almacenamiento, logs y transferencia pueden generar cargos. Establece escalado mínimo apropiado para prácticas, vigila métricas/costos y elimina todos los recursos cuando termines:

```bash
az group delete --name rg-azure-lab --yes --no-wait
az group exists --name rg-azure-lab
```
EOF

printf 'Estructura y documentación creadas en %s\n' "$ROOT"
